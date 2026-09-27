import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/app_database.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final ownedComponentsProvider = StreamProvider<List<Component>>(
  (ref) => ref.watch(databaseProvider).watchOwnedComponents(),
);