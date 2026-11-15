import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'tables.dart';
import 'seed_data.dart';
import '../domain/inventory_item.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Components,
    ComponentSpecs,
    Builds,
    BuildComponents,
    CompatibilityRules,
    SpecOptions,
  ],
)
class AppDatabase extends _$AppDatabase {
  // optional parameter lets tests pass an in-memory database later
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'keyventory'));

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(components, components.quantity);
        await m.addColumn(buildComponents, buildComponents.quantity);
      }
      if (from < 3) {
        await m.createTable(specOptions);
        await m.addColumn(compatibilityRules, compatibilityRules.skipIfPresent);
      }
            if (from < 4) {
        await m.addColumn(compatibilityRules, compatibilityRules.onlyWhenValueA);
        await m.addColumn(compatibilityRules, compatibilityRules.requiredValueB);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      if (details.wasCreated) {
        await seedDatabase(this);
      }
    },
  );

  // reactive query (emits a new list every time the table changes)
  Stream<List<Component>> watchOwnedComponents() => (select(
    components,
  )..where((c) => c.ownershipStatus.equals('user-owned'))).watch();

  Future<int> upsertComponent({
    int? componentId,
    required String name,
    required String manufacturer,
    required String category,
    required Map<String, String> specs,
    required int quantity,
  }) async {
    return transaction(() async {
      int id;
      if (componentId == null) {
        // creating a new component
        id = await into(components).insert(
          ComponentsCompanion.insert(
            name: name,
            manufacturer: manufacturer,
            category: category,
            quantity: Value(quantity),
          ),
        );
      } else {
        // editing an existing component
        id = componentId;
        final used = await unitsUsed(id);
        if (quantity < used) {
          throw StateError(
            '$used units are already assigned to builds, so quantity can\'t go below that.',
          );
        }
        await (update(components)..where((c) => c.id.equals(id))).write(
          ComponentsCompanion(
            name: Value(name),
            manufacturer: Value(manufacturer),
            category: Value(category),
            quantity: Value(quantity),
          ),
        );
      }

      for (final entry in specs.entries) {
        final existing =
            await (select(componentSpecs)..where(
                  (s) => s.componentId.equals(id) & s.specKey.equals(entry.key),
                ))
                .getSingleOrNull();

        if (entry.value.isEmpty) {
          // a blank field means "no value": remove that one spec only
          if (existing != null) {
            await (delete(
              componentSpecs,
            )..where((s) => s.id.equals(existing.id))).go();
          }
        } else if (existing == null) {
          await into(componentSpecs).insert(
            ComponentSpecsCompanion.insert(
              componentId: id,
              specKey: entry.key,
              specValue: entry.value,
            ),
          );
        } else {
          await (update(componentSpecs)..where((s) => s.id.equals(existing.id)))
              .write(ComponentSpecsCompanion(specValue: Value(entry.value)));
        }
      }

      return id;
    });
  }

  Future<void> deleteComponent(int componentId) async {
    await (delete(components)..where((c) => c.id.equals(componentId))).go();
  }

  Future<List<ComponentSpec>> fetchSpecsFor(int componentId) {
    return (select(
      componentSpecs,
    )..where((s) => s.componentId.equals(componentId))).get();
  }

  Stream<List<Build>> watchAllBuilds() => select(builds).watch();

  Stream<Build?> watchBuildById(int buildId) =>
      (select(builds)..where((b) => b.id.equals(buildId))).watchSingleOrNull();

  Stream<List<SpecOption>> watchSpecOptions() => select(specOptions).watch();

  Future<void> addSpecOption(String fieldId, String value) async {
    await into(specOptions).insert(
      SpecOptionsCompanion.insert(fieldId: fieldId, value: value),
      mode: InsertMode.insertOrIgnore,
    );
  }

  Future<void> deleteSpecOption(int id) async {
    await (delete(specOptions)..where((o) => o.id.equals(id))).go();
  }

  Future<int> createBuild({required String name, String status = 'planned'}) {
    return into(
      builds,
    ).insert(BuildsCompanion.insert(name: name, status: Value(status)));
  }

  Future<void> updateBuildStatus(int buildId, String status) {
    return (update(builds)..where((b) => b.id.equals(buildId))).write(
      BuildsCompanion(status: Value(status)),
    );
  }

  Stream<List<Component>> watchComponentsForBuild(int buildId) {
    final query = select(buildComponents).join([
      innerJoin(
        components,
        components.id.equalsExp(buildComponents.componentId),
      ),
    ])..where(buildComponents.buildId.equals(buildId));

    return query.watch().map(
      (rows) => rows.map((row) => row.readTable(components)).toList(),
    );
  }

  Future<void> unassignComponentFromBuild(int buildId, int componentId) {
    return (delete(buildComponents)..where(
          (bc) =>
              bc.buildId.equals(buildId) & bc.componentId.equals(componentId),
        ))
        .go();
  }

  Future<void> deleteBuild(int buildId) async {
    await (delete(builds)..where((b) => b.id.equals(buildId))).go();
  }

  Future<List<ComponentSpec>> fetchSpecsForComponents(List<int> componentIds) {
    if (componentIds.isEmpty) return Future.value([]);
    return (select(
      componentSpecs,
    )..where((s) => s.componentId.isIn(componentIds))).get();
  }

  Future<List<CompatibilityRule>> fetchAllRules() {
    return select(compatibilityRules).get();
  }

  Future<int> unitsUsed(int componentId) async {
    final total = buildComponents.quantity.sum();
    final row =
        await (selectOnly(buildComponents)
              ..addColumns([total])
              ..where(buildComponents.componentId.equals(componentId)))
            .getSingle();
    return row.read(total) ?? 0;
  }

  Stream<List<InventoryItem>> watchInventory() {
    final used = buildComponents.quantity.sum();
    final query =
        select(components).join([
            leftOuterJoin(
              buildComponents,
              buildComponents.componentId.equalsExp(components.id),
            ),
          ])
          ..where(components.ownershipStatus.equals('user-owned'))
          ..addColumns([used])
          ..groupBy([components.id]);

    return query.watch().map(
      (rows) => rows
          .map(
            (row) =>
                InventoryItem(row.readTable(components), row.read(used) ?? 0),
          )
          .toList(),
    );
  }

  Stream<Map<int, int>> watchAssignmentQuantities(int buildId) {
    return (select(buildComponents)..where((bc) => bc.buildId.equals(buildId)))
        .watch()
        .map((rows) => {for (final r in rows) r.componentId: r.quantity});
  }

  /// returns null on success, or a message explaining why it was refused
  Future<String?> assignComponentToBuild(
    int buildId,
    int componentId, {
    int quantity = 1,
  }) {
    return transaction(() async {
      final component = await (select(
        components,
      )..where((c) => c.id.equals(componentId))).getSingleOrNull();
      if (component == null) return 'That component no longer exists.';
      if (quantity < 1) return 'Quantity must be at least 1.';

      final already =
          await (select(buildComponents)..where(
                (bc) =>
                    bc.buildId.equals(buildId) &
                    bc.componentId.equals(componentId),
              ))
              .get();
      if (already.isNotEmpty) {
        return '${component.name} is already in this build.';
      }

      if (component.quantity == 0) {
        return 'You haven\'t set a quantity for ${component.name} yet.';
      }

      final remaining = component.quantity - await unitsUsed(componentId);
      if (remaining <= 0) return 'No ${component.name} left to assign.';
      if (quantity > remaining) {
        return 'Only $remaining of ${component.name} left.';
      }

      await into(buildComponents).insert(
        BuildComponentsCompanion.insert(
          buildId: buildId,
          componentId: componentId,
          quantity: Value(quantity),
        ),
      );
      return null;
    });
  }

  Stream<List<ComponentSpec>> watchAllSpecs() => select(componentSpecs).watch();

  Future<void> renameBuild(int buildId, String name) async {
    await (update(builds)..where((b) => b.id.equals(buildId))).write(
      BuildsCompanion(name: Value(name)),
    );
  }

  // adds the new part first so a refused swap never loses the old one
  Future<String?> replaceAssignment(
    int buildId,
    int oldComponentId,
    int newComponentId, {
    int quantity = 1,
  }) async {
    final error = await assignComponentToBuild(
      buildId,
      newComponentId,
      quantity: quantity,
    );
    if (error != null) return error;
    await unassignComponentFromBuild(buildId, oldComponentId);
    return null;
  }
}
