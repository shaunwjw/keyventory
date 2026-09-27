import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'tables.dart';

part 'app_database.g.dart'; // generated file (doesn't exist yet as of writing)

@DriftDatabase(tables: [
  Components, ComponentSpecs, Builds, BuildComponents, CompatibilityRules,
])
class AppDatabase extends _$AppDatabase {
  // optional parameter lets tests pass an in-memory database later
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'keyventory'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        beforeOpen: (details) async {
          // SQLite ignores foreign keys unless you turn this on (refer NFR-03 in capstone 1 proposal)
          await customStatement('PRAGMA foreign_keys = ON');
          if (details.wasCreated) {
            // seed the preloaded catalogue here later (refer FR-11 in capstone 1 proposal)
          }
        },
      );

  // reactive query (emits a new list every time the table changes)
  Stream<List<Component>> watchOwnedComponents() =>
      (select(components)
            ..where((c) => c.ownershipStatus.equals('user-owned')))
          .watch();
}