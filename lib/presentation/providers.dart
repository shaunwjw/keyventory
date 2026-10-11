import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../data/app_database.dart';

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