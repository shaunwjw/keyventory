import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import '../../data/app_database.dart';
import 'component_form_screen.dart';

const Map<String, Color> categoryColors = {
  'PCB': Colors.blue,
  'Switch': Colors.orange,
  'Case': Colors.purple,
  'Stabilizer': Colors.teal,
  'Keycap': Colors.pink,
  'Plate': Colors.brown,
  'Daughterboard': Colors.green,
  'Cable': Colors.indigo,
};

class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  String? _selectedCategory;

  Future<void> _openEdit(Component component) async {
    final db = ref.read(databaseProvider);
    final specs = await db.fetchSpecsFor(component.id);
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ComponentFormScreen(existing: component, existingSpecs: specs),
      ),
    );
  }

  Future<void> _confirmDelete(Component component) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete component?'),
        content: Text(
            '"${component.name}" will be removed from your inventory and from any builds it\'s assigned to.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(databaseProvider).deleteComponent(component.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final componentsAsync = ref.watch(ownedComponentsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Inventory'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ComponentFormScreen()),
            ),
          ),
        ],
      ),
      body: componentsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
        data: (components) {
          final grouped = <String, List<Component>>{};
          for (final c in components) {
            grouped.putIfAbsent(c.category, () => []).add(c);
          }

          final categories = grouped.keys.toList()..sort();
          final visibleCategories =
              _selectedCategory == null ? categories : [_selectedCategory!];

          return Column(
            children: [
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: const Text('All'),
                        selected: _selectedCategory == null,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = null),
                      ),
                    ),
                    for (final category in categories)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text(category),
                          selected: _selectedCategory == category,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = category),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  children: [
                    for (final category in visibleCategories) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Text(
                          category,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      for (final component in grouped[category]!)
                        Card(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 4),
                          child: InkWell(
                            onTap: () => _openEdit(component),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Chip(
                                          label: Text(component.category),
                                          backgroundColor:
                                              categoryColors[
                                                      component.category]
                                                  ?.withValues(alpha: 0.2),
                                          labelStyle: TextStyle(
                                            color: categoryColors[
                                                component.category],
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          component.name,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                        Text(component.manufacturer),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () =>
                                        _confirmDelete(component),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}