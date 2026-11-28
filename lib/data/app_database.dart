import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'tables.dart';
import 'seed_data.dart';
import '../domain/inventory_item.dart';
import '../domain/validation_result.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Components,
    ComponentSpecs,
    Builds,
    BuildComponents,
    CompatibilityRules,
    SpecOptions,
    CustomCategories,
    ManualConfirmations,
  ],
)
class AppDatabase extends _$AppDatabase {
  // optional parameter lets tests pass an in-memory database later
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'keyventory'));

    @override
  int get schemaVersion => 6;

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
        await m.addColumn(
          compatibilityRules,
          compatibilityRules.onlyWhenValueA,
        );
        await m.addColumn(
          compatibilityRules,
          compatibilityRules.requiredValueB,
        );
      }
            if (from < 5) {
        await m.createTable(customCategories);
      }
            if (from < 6) {
        await m.createTable(manualConfirmations);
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
      Map<String, String>? specsBefore;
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
        specsBefore = await _specMap(id);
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

      // a confirmation only holds for the specs it was made with
      if (specsBefore != null) {
        final specsAfter = await _specMap(id);
        final changed = specsBefore.length != specsAfter.length ||
            specsBefore.entries.any((e) => specsAfter[e.key] != e.value);
        if (changed) await clearConfirmationsFor(id);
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

  Future<int> createBuild({required String name, String status = 'Planned'}) {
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

  // returns null on success or a message saying why it was refused
  Future<String?> updateAssignmentQuantity(
    int buildId,
    int componentId,
    int newQuantity,
  ) {
    return transaction(() async {
      if (newQuantity < 1) return 'Quantity must be at least 1.';

      final component = await (select(
        components,
      )..where((c) => c.id.equals(componentId))).getSingleOrNull();
      if (component == null) return 'That component no longer exists.';

      final rows =
          await (select(buildComponents)..where(
                (bc) =>
                    bc.buildId.equals(buildId) &
                    bc.componentId.equals(componentId),
              ))
              .get();
      if (rows.isEmpty) return 'That part is not in this build.';

      // this build can hold what is still free plus what it already has
      final current = rows.first.quantity;
      final remaining = component.quantity - await unitsUsed(componentId);
      final maxForThisBuild = remaining + current;

      if (newQuantity > maxForThisBuild) {
        return 'Only $maxForThisBuild of ${component.name} can go in this build.';
      }

      await (update(buildComponents)..where(
            (bc) =>
                bc.buildId.equals(buildId) & bc.componentId.equals(componentId),
          ))
          .write(BuildComponentsCompanion(quantity: Value(newQuantity)));
      return null;
    });
  }

  // makes a kit, the name becomes a kit option on the case and on each category it includes
  Future<void> createKit(String name, List<String> includedCategories) async {
    await transaction(() async {
      for (final category in {'Case', ...includedCategories}) {
        await addSpecOption('$category.kit', name);
      }
    });
  }

    Stream<List<CustomCategory>> watchCustomCategories() => (select(customCategories)
        ..orderBy([(c) => OrderingTerm.asc(c.name)]))
      .watch();

  Future<void> addCustomCategory(String name) async {
    await into(customCategories).insert(
      CustomCategoriesCompanion.insert(name: name),
      mode: InsertMode.insertOrIgnore,
    );
  }

  // returns null on success, or why it was refused
  Future<String?> deleteCustomCategory(int id, String name) async {
    final inUse = await (select(components)
          ..where((c) => c.category.equals(name)))
        .get();
    if (inUse.isNotEmpty) {
      return 'Some parts still use "$name", delete or move them first';
    }
    await (delete(customCategories)..where((c) => c.id.equals(id))).go();
    return null;
  }

    // builds a part is assigned to and how many units each build uses
  Stream<List<({Build build, int quantity})>> watchBuildsForComponent(
    int componentId,
  ) {
    final query = select(buildComponents).join([
      innerJoin(builds, builds.id.equalsExp(buildComponents.buildId)),
    ])
      ..where(buildComponents.componentId.equals(componentId))
      ..orderBy([OrderingTerm.asc(builds.name)]);

    return query.watch().map(
          (rows) => rows
              .map((row) => (
                    build: row.readTable(builds),
                    quantity: row.readTable(buildComponents).quantity,
                  ))
              .toList(),
        );
  }

    // pairs of parts in a build whose manual check was confirmed, as "low-high" ids
  Stream<Set<String>> watchConfirmedPairs(int buildId) {
    final a = alias(buildComponents, 'a');
    final b = alias(buildComponents, 'b');

    final query = select(manualConfirmations).join([
      innerJoin(a, a.id.equalsExp(manualConfirmations.assignmentA)),
      innerJoin(b, b.id.equalsExp(manualConfirmations.assignmentB)),
    ])
      ..where(a.buildId.equals(buildId));

    return query.watch().map(
          (rows) => <String>{
            for (final row in rows)
              pairKey(row.readTable(a).componentId, row.readTable(b).componentId),
          },
        );
  }

  Future<int?> _assignmentId(int buildId, int componentId) async {
    final rows = await (select(buildComponents)
          ..where((bc) =>
              bc.buildId.equals(buildId) & bc.componentId.equals(componentId)))
        .get();
    return rows.isEmpty ? null : rows.first.id;
  }

  // confirms the manual checks between a part and each of the given parts
  Future<void> confirmPairs(
    int buildId,
    int componentId,
    List<int> otherIds,
  ) async {
    await transaction(() async {
      final mine = await _assignmentId(buildId, componentId);
      if (mine == null) return;

      for (final other in otherIds) {
        final theirs = await _assignmentId(buildId, other);
        if (theirs == null) continue;
        await into(manualConfirmations).insert(
          ManualConfirmationsCompanion.insert(
            assignmentA: mine < theirs ? mine : theirs,
            assignmentB: mine < theirs ? theirs : mine,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  Future<void> undoConfirmation(
    int buildId,
    int componentId,
    List<int> otherIds,
  ) async {
    final mine = await _assignmentId(buildId, componentId);
    if (mine == null) return;

    for (final other in otherIds) {
      final theirs = await _assignmentId(buildId, other);
      if (theirs == null) continue;
      final low = mine < theirs ? mine : theirs;
      final high = mine < theirs ? theirs : mine;
      await (delete(manualConfirmations)
            ..where((m) =>
                m.assignmentA.equals(low) & m.assignmentB.equals(high)))
          .go();
    }
  }

  // wipes the confirmations of every assignment of this part
  Future<void> clearConfirmationsFor(int componentId) async {
    final mine = await (select(buildComponents)
          ..where((bc) => bc.componentId.equals(componentId)))
        .get();
    final ids = mine.map((bc) => bc.id).toList();
    if (ids.isEmpty) return;

    await (delete(manualConfirmations)
          ..where((m) => m.assignmentA.isIn(ids) | m.assignmentB.isIn(ids)))
        .go();
  }

    // notes are left out because they have no effect on compatibility
  Future<Map<String, String>> _specMap(int componentId) async {
    final rows = await fetchSpecsFor(componentId);
    return {
      for (final r in rows)
        if (r.specKey != 'notes') r.specKey: r.specValue,
    };
  }
}
