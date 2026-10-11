import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import '../../data/app_database.dart';
import 'builds_list_screen.dart';

class BuildDetailScreen extends ConsumerWidget {
  const BuildDetailScreen({super.key});

  Future<void> _pickComponentToAssign(
      BuildContext context, WidgetRef ref, int buildId) async {
    final db = ref.read(databaseProvider);
    final owned = await db.watchOwnedComponents().first;
    final assigned = await db.watchComponentsForBuild(buildId).first;
    final assignedIds = assigned.map((c) => c.id).toSet();
    final available = owned.where((c) => !assignedIds.contains(c.id)).toList();

    if (!context.mounted) return;

    final chosen = await showDialog<Component>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Assign a component'),
        children: [
          if (available.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Everything in your inventory is already assigned.'),
            ),
          for (final c in available)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, c),
              child: Text('${c.name} (${c.category})'),
            ),
        ],
      ),
    );

    if (chosen != null) {
      await db.assignComponentToBuild(buildId, chosen.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final buildAsync = ref.watch(selectedBuildProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Build Details')),
      body: buildAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
        data: (build) {
          if (build == null) {
            return const Center(
              child: Text('Pick a build from the Builds List tab.'),
            );
          }

          final componentsAsync = ref.watch(selectedBuildComponentsProvider);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(build.name,
                          style: Theme.of(context).textTheme.headlineSmall),
                    ),
                    DropdownButton<String>(
                      value: build.status,
                      items: [
                        for (final s in buildStatuses)
                          DropdownMenuItem(value: s, child: Text(s)),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          ref
                              .read(databaseProvider)
                              .updateBuildStatus(build.id, value);
                        }
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: componentsAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, st) => Center(child: Text('Error: $e')),
                  data: (components) {
                    if (components.isEmpty) {
                      return const Center(
                          child: Text('No components assigned yet.'));
                    }
                    return ListView(
                      children: [
                        for (final c in components)
                          Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 4),
                            child: ListTile(
                              title: Text(c.name),
                              subtitle: Text(c.category),
                              trailing: IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () => ref
                                    .read(databaseProvider)
                                    .unassignComponentFromBuild(
                                        build.id, c.id),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  onPressed: () =>
                      _pickComponentToAssign(context, ref, build.id),
                  icon: const Icon(Icons.add),
                  label: const Text('Assign Component'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}