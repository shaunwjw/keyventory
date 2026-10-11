import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import '../../data/app_database.dart';

const List<String> buildStatuses = ['planned', 'in-progress', 'completed'];

class BuildsListScreen extends ConsumerWidget {
  const BuildsListScreen({super.key});

  Future<void> _showNewBuildDialog(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Build'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Build name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Create'),
          ),
        ],
      ),
    );

    if (name != null && name.isNotEmpty) {
      await ref.read(databaseProvider).createBuild(name: name);
    }
  }

  void _openBuild(WidgetRef ref, int buildId) {
    ref.read(selectedBuildIdProvider.notifier).state = buildId;
    ref.read(currentTabProvider.notifier).state = 1; // Build Details tab
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final buildsAsync = ref.watch(buildsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Builds'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showNewBuildDialog(context, ref),
          ),
        ],
      ),
      body: buildsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
        data: (builds) {
          if (builds.isEmpty) {
            return const Center(
              child: Text('No builds yet — tap + to start one.'),
            );
          }

          final grouped = <String, List<Build>>{
            for (final status in buildStatuses) status: [],
          };
          for (final b in builds) {
            grouped.putIfAbsent(b.status, () => []).add(b);
          }

          return ListView(
            children: [
              for (final status in buildStatuses)
                if (grouped[status]!.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      status[0].toUpperCase() + status.substring(1),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  for (final build in grouped[status]!)
                    Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: ListTile(
                        title: Text(build.name),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Chip(label: Text(build.status)),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () =>
                                  _confirmDeleteBuild(context, ref, build),
                            ),
                          ],
                        ),
                        onTap: () => _openBuild(ref, build.id),
                      ),
                    ),
                ],
            ],
          );
        },
      ),
    );
  }
}

Future<void> _confirmDeleteBuild(
  BuildContext context,
  WidgetRef ref,
  Build build,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Delete build?'),
      content: Text(
        '"${build.name}" and all its component assignments will be removed. Components stay in your inventory.',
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
    await ref.read(databaseProvider).deleteBuild(build.id);
    // if the build being deleted is the one currently open in buildetails, clear the selection so that tab doesn't point at a build that no longer exists.
    if (ref.read(selectedBuildIdProvider) == build.id) {
      ref.read(selectedBuildIdProvider.notifier).state = null;
    }
  }
}
