import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'tables.dart';
import 'seed_data.dart';

part 'app_database.g.dart'; // generated file (doesn't exist yet as of writing)

@DriftDatabase(
  tables: [
    Components,
    ComponentSpecs,
    Builds,
    BuildComponents,
    CompatibilityRules,
  ],
)
class AppDatabase extends _$AppDatabase {
  // optional parameter lets tests pass an in-memory database later
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'keyventory'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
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
}) async {
  return transaction(() async {
    int id;
    if (componentId == null) {
      // Creating a new component
      id = await into(components).insert(
        ComponentsCompanion.insert(
          name: name,
          manufacturer: manufacturer,
          category: category,
        ),
      );
    } else {
      // Editing an existing component
      id = componentId;
      await (update(components)..where((c) => c.id.equals(id))).write(
        ComponentsCompanion(
          name: Value(name),
          manufacturer: Value(manufacturer),
          category: Value(category),
        ),
      );
      // Clear old specs before re-inserting the current set
      await (delete(componentSpecs)..where((s) => s.componentId.equals(id)))
          .go();
    }

    for (final entry in specs.entries) {
      await into(componentSpecs).insert(
        ComponentSpecsCompanion.insert(
          componentId: id,
          specKey: entry.key,
          specValue: entry.value,
        ),
      );
    }

    return id;
  });
}

Future<void> deleteComponent(int componentId) async {
  await (delete(components)..where((c) => c.id.equals(componentId))).go();
}

Future<List<ComponentSpec>> fetchSpecsFor(int componentId) {
  return (select(componentSpecs)
        ..where((s) => s.componentId.equals(componentId)))
      .get();
}

Stream<List<Build>> watchAllBuilds() => select(builds).watch();

Stream<Build?> watchBuildById(int buildId) =>
    (select(builds)..where((b) => b.id.equals(buildId)))
        .watchSingleOrNull();

Future<int> createBuild({required String name, String status = 'planned'}) {
  return into(builds).insert(
    BuildsCompanion.insert(name: name, status: Value(status)),
  );
}

Future<void> updateBuildStatus(int buildId, String status) {
  return (update(builds)..where((b) => b.id.equals(buildId))).write(
    BuildsCompanion(status: Value(status)),
  );
}

Stream<List<Component>> watchComponentsForBuild(int buildId) {
  final query = select(buildComponents).join([
    innerJoin(components,
        components.id.equalsExp(buildComponents.componentId)),
  ])
    ..where(buildComponents.buildId.equals(buildId));

  return query.watch().map(
        (rows) => rows.map((row) => row.readTable(components)).toList(),
      );
}

Future<void> assignComponentToBuild(int buildId, int componentId) {
  return into(buildComponents).insert(
    BuildComponentsCompanion.insert(buildId: buildId, componentId: componentId),
  );
}

Future<void> unassignComponentFromBuild(int buildId, int componentId) {
  return (delete(buildComponents)
        ..where((bc) =>
            bc.buildId.equals(buildId) & bc.componentId.equals(componentId)))
      .go();
}

Future<void> deleteBuild(int buildId) async {
  await (delete(builds)..where((b) => b.id.equals(buildId))).go();
}

}

