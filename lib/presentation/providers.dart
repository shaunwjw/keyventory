import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../data/app_database.dart';
import '../domain/validation_engine.dart';
import '../domain/validation_result.dart';
import '../domain/build_report.dart';
import '../domain/inventory_item.dart';

final buildValidationProvider =
    FutureProvider<List<ValidationResult>>((ref) async {
  final buildId = ref.watch(selectedBuildIdProvider);
  if (buildId == null) return [];

  final components = await ref.watch(selectedBuildComponentsProvider.future);
  if (components.isEmpty) return [];
  final confirmed = await ref.watch(confirmedPairsProvider(buildId).future);

  final db = ref.read(databaseProvider);
  final specs = await db.fetchSpecsForComponents(
    components.map((c) => c.id).toList(),
  );
  final rules = await db.fetchAllRules();

  return validateBuild(
    components: components,
    allSpecs: specs,
    rules: rules,
    confirmedPairs: confirmed,
  );
});

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final ownedComponentsProvider = StreamProvider<List<Component>>(
  (ref) => ref.watch(databaseProvider).watchOwnedComponents(),
);

final currentTabProvider = StateProvider<int>((ref) => 0);
final selectedBuildIdProvider = StateProvider<int?>((ref) => null);

final buildsProvider = StreamProvider<List<Build>>(
  (ref) => ref.watch(databaseProvider).watchAllBuilds(),
);

final selectedBuildProvider = StreamProvider<Build?>((ref) {
  final buildId = ref.watch(selectedBuildIdProvider);
  if (buildId == null) return Stream.value(null);
  return ref.watch(databaseProvider).watchBuildById(buildId);
});

final selectedBuildComponentsProvider = StreamProvider<List<Component>>((ref) {
  final buildId = ref.watch(selectedBuildIdProvider);
  if (buildId == null) return Stream.value([]);
  return ref.watch(databaseProvider).watchComponentsForBuild(buildId);
});

final buildComponentsProvider = StreamProvider.family<List<Component>, int>(
  (ref, buildId) =>
      ref.watch(databaseProvider).watchComponentsForBuild(buildId),
);

final buildReportProvider =
    FutureProvider.family<BuildReport, int>((ref, buildId) async {
  final components = await ref.watch(buildComponentsProvider(buildId).future);
  if (components.isEmpty) {
    return const BuildReport(components: [], results: []);
  }

  final confirmed = await ref.watch(confirmedPairsProvider(buildId).future);
  final db = ref.read(databaseProvider);
  final specs = await db.fetchSpecsForComponents(
    components.map((c) => c.id).toList(),
  );
  final rules = await db.fetchAllRules();

  return BuildReport(
    components: components,
    results: validateBuild(
      components: components,
      allSpecs: specs,
      rules: rules,
      confirmedPairs: confirmed,
    ),
  );
});

final inventoryProvider = StreamProvider<List<InventoryItem>>(
  (ref) => ref.watch(databaseProvider).watchInventory(),
);

final selectedBuildQuantitiesProvider = StreamProvider<Map<int, int>>((ref) {
  final buildId = ref.watch(selectedBuildIdProvider);
  if (buildId == null) return Stream.value({});
  return ref.watch(databaseProvider).watchAssignmentQuantities(buildId);
});

final specOptionsProvider = StreamProvider<List<SpecOption>>(
  (ref) => ref.watch(databaseProvider).watchSpecOptions(),
);

final allSpecsProvider = StreamProvider<List<ComponentSpec>>(
  (ref) => ref.watch(databaseProvider).watchAllSpecs(),
);

final customCategoriesProvider = StreamProvider<List<CustomCategory>>(
  (ref) => ref.watch(databaseProvider).watchCustomCategories(),
);

final assignedBuildsProvider = StreamProvider.family<
    List<({Build build, int quantity})>, int>(
  (ref, componentId) =>
      ref.watch(databaseProvider).watchBuildsForComponent(componentId),
);

final confirmedPairsProvider = StreamProvider.family<Set<String>, int>(
  (ref, buildId) => ref.watch(databaseProvider).watchConfirmedPairs(buildId),
);