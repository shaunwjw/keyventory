import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import '../../data/app_database.dart';

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final components = ref.watch(ownedComponentsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('My Inventory')),
      body: components.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
        data: (list) => ListView(
          children: [for (final c in list) ListTile(title: Text(c.name))],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => ref.read(databaseProvider).into(
              ref.read(databaseProvider).components,
            ).insert(ComponentsCompanion.insert(
              name: 'Test switch (or anything really)', manufacturer: 'Gateron', category: 'Switch')),
        child: const Icon(Icons.add),
      ),
    );
  }
}