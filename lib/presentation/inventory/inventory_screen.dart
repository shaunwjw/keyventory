import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import '../../data/app_database.dart';
import '../../domain/inventory_item.dart';
import 'component_form_screen.dart';
import '../../domain/component_categories.dart';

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
  final _searchController = TextEditingController();
  String _query = '';
  bool _ownedOnly = false;
  String? _selectedCategory; // null means "show all"

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openEdit(InventoryItem item) async {
    final db = ref.read(databaseProvider);
    final specs = await db.fetchSpecsFor(item.component.id);
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ComponentFormScreen(
          existing: item.component,
          existingSpecs: specs,
          usedUnits: item.used,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(Component component) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete component?'),
        content: Text(
          '"${component.name}" will be removed from your inventory and from any builds it\'s assigned to.',
        ),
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

  // first few filled in specs of a part, like the line in figure 3.6
  String _specLine(Component c, Map<int, Map<String, String>> specsById) {
    final values = specsById[c.id] ?? const <String, String>{};
    // custom categories only have notes
    if (isCustomCategory(c.category)) return (values['notes'] ?? '').trim();
    final shown = <String>[];
    for (final key in categorySpecFields[c.category] ?? const <String>[]) {
      final v = values[key];
      if (v != null && v.trim().isNotEmpty) shown.add(v);
      if (shown.length == 3) break;
    }
    return shown.join(' | ');
  }

  @override
  Widget build(BuildContext context) {
    final inventoryAsync = ref.watch(inventoryProvider);

    // all specs grouped by part, used for the little spec line on each card
    final specs = ref.watch(allSpecsProvider).value ?? const <ComponentSpec>[];
    final specsById = <int, Map<String, String>>{};
    for (final s in specs) {
      specsById.putIfAbsent(s.componentId, () => {})[s.specKey] = s.specValue;
    }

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
      body: inventoryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
        data: (allItems) {
          final q = _query.trim().toLowerCase();

          // apply the "owned only" and search filters
          final filtered = allItems.where((item) {
            final c = item.component;
            if (_ownedOnly && item.total == 0) return false;
            if (q.isNotEmpty &&
                !c.name.toLowerCase().contains(q) &&
                !c.manufacturer.toLowerCase().contains(q)) {
              return false;
            }
            return true;
          }).toList();

          // group what's left by category, owned parts first
          final grouped = <String, List<InventoryItem>>{};
          for (final item in filtered) {
            grouped.putIfAbsent(item.component.category, () => []).add(item);
          }
          for (final list in grouped.values) {
            list.sort((a, b) {
              if ((a.total == 0) != (b.total == 0)) {
                return a.total == 0 ? 1 : -1;
              }
              return a.component.name.compareTo(b.component.name);
            });
          }
          final categories = grouped.keys.toList()..sort();

          // The chip row is built from all items, so it doesnt change
          // shape while you type in the search box
          final allCategories = {
            for (final i in allItems) i.component.category,
          }.toList()..sort();

          // if the selected category no longer exists (say you deleted its
          // last part), fall back to "All" instead of crashing
          final selected = allCategories.contains(_selectedCategory)
              ? _selectedCategory
              : null;

          final visibleCategories = selected == null
              ? categories
              : (grouped.containsKey(selected) ? [selected] : <String>[]);

          final owned = allItems.where((i) => i.total > 0).length;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '$owned owned | ${allItems.length} parts in total',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Search name or manufacturer',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          ),
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: FilterChip(
                        label: const Text('Owned only'),
                        selected: _ownedOnly,
                        onSelected: (value) =>
                            setState(() => _ownedOnly = value),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: const Text('All'),
                        selected: selected == null,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = null),
                      ),
                    ),
                    for (final category in allCategories)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text(category),
                          selected: selected == category,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = category),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: visibleCategories.isEmpty
                    ? Center(
                        child: Text(
                          allItems.isEmpty
                              ? 'No components yet. Tap + to add one.'
                              : 'No components match your filters.',
                        ),
                      )
                    : ListView(
                        children: [
                          for (final category in visibleCategories) ...[
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                              child: Text(
                                category,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            for (final item in grouped[category]!)
                              Card(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 4,
                                ),
                                child: InkWell(
                                  onTap: () => _openEdit(item),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Chip(
                                                label: Text(
                                                  item.component.category,
                                                ),
                                                backgroundColor:
                                                    (categoryColors[item
                                                                .component
                                                                .category] ??
                                                            Colors.blueGrey)
                                                        .withValues(alpha: 0.2),
                                                labelStyle: TextStyle(
                                                  color:
                                                      categoryColors[item
                                                          .component
                                                          .category] ??
                                                      Colors.blueGrey,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                item.component.name,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              if (item
                                                  .component
                                                  .manufacturer
                                                  .isNotEmpty)
                                                Text(
                                                  item.component.manufacturer,
                                                ),

                                              if (_specLine(
                                                item.component,
                                                specsById,
                                              ).isNotEmpty)
                                                Text(
                                                  _specLine(
                                                    item.component,
                                                    specsById,
                                                  ),
                                                  style: Theme.of(
                                                    context,
                                                  ).textTheme.bodySmall,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              const SizedBox(height: 4),
                                              Text(
                                                item.total == 0
                                                    ? 'Not owned (tap to set quantity)'
                                                    : item.isAvailable
                                                    ? '${item.remaining} of ${item.total} available'
                                                    : 'None left (all ${item.total} assigned)',
                                                style: TextStyle(
                                                  color: item.total == 0
                                                      ? Colors.grey
                                                      : (item.isAvailable
                                                            ? null
                                                            : Colors.red),
                                                  fontWeight:
                                                      (item.total > 0 &&
                                                          !item.isAvailable)
                                                      ? FontWeight.bold
                                                      : null,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline,
                                          ),
                                          onPressed: () =>
                                              _confirmDelete(item.component),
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
