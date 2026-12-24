import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import '../../data/app_database.dart';
import '../../domain/build_report.dart';
import 'compare_builds_screen.dart';

const List<String> buildStatuses = ['Planned', 'In-progress', 'Completed'];

class BuildsListScreen extends ConsumerWidget {
  const BuildsListScreen({super.key});

  Future<void> _showNewBuildDialog(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    var status = 'Planned';

    final result = await showDialog<(String, String)>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New Build'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Build name'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: [
                  for (final s in buildStatuses)
                    DropdownMenuItem(value: s, child: Text(s)),
                ],
                onChanged: (value) {
                  if (value != null) setDialogState(() => status = value);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(context, (controller.text.trim(), status)),
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );

    if (result != null && result.$1.isNotEmpty) {
      await ref
          .read(databaseProvider)
          .createBuild(name: result.$1, status: result.$2);
    }
  }

  void _openBuild(WidgetRef ref, int buildId) {
    ref.read(selectedBuildIdProvider.notifier).state = buildId;
    ref.read(currentTabProvider.notifier).state = 1; // build details tab
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final buildsAsync = ref.watch(buildsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Builds'),
        actions: [
          IconButton(
            icon: const Icon(Icons.compare_arrows),
            tooltip: 'Compare builds',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CompareBuildsScreen()),
            ),
          ),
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
              child: Text('No builds yet, tap + to start one.'),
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
                    _BuildCard(
                      item: build,
                      onTap: () => _openBuild(ref, build.id),
                      onDelete: () => _confirmDeleteBuild(context, ref, build),
                    ),
                ],
            ],
          );
        },
      ),
    );
  }
}

class _BuildCard extends ConsumerWidget {
  final Build item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _BuildCard({
    required this.item,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportAsync = ref.watch(buildReportProvider(item.id));

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Chip(label: Text(item.status)),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: onDelete,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              reportAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (e, st) => Text('Error: $e'),
                data: (report) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LinearProgressIndicator(value: report.progress),
                    const SizedBox(height: 6),
                    Text(
                      '${report.filledSlots}/${requiredSlots.length} slots | ${report.issuesText}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: report.conflicts > 0
                            ? Colors.red
                            : (report.toCheck > 0 ? Colors.blue : null),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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
