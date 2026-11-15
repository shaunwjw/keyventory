import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import '../../data/app_database.dart';
import '../../domain/build_report.dart';
import '../../domain/component_categories.dart';
import '../status_style.dart';

class CompareBuildsScreen extends ConsumerStatefulWidget {
  final int? initialLeftId;
  const CompareBuildsScreen({super.key, this.initialLeftId});

  @override
  ConsumerState<CompareBuildsScreen> createState() =>
      _CompareBuildsScreenState();
}

class _CompareBuildsScreenState extends ConsumerState<CompareBuildsScreen> {
  int? _leftId;
  int? _rightId;

  @override
  void initState() {
    super.initState();
    _leftId = widget.initialLeftId;
  }

  Widget _picker(
    List<Build> builds,
    int? selected,
    ValueChanged<int?> onChanged,
  ) {
    // if the selected build was deleted, fall back to "nothing selected"
    final value = builds.any((b) => b.id == selected) ? selected : null;
    return DropdownButton<int>(
      isExpanded: true,
      hint: const Text('Pick a build'),
      value: value,
      items: [
        for (final b in builds)
          DropdownMenuItem(
            value: b.id,
            child: Text(b.name, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: onChanged,
    );
  }

  Widget _row(String label, Widget left, Widget right) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: left),
              const SizedBox(width: 12),
              Expanded(child: right),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final buildsAsync = ref.watch(buildsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Compare Builds')),
      body: buildsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
        data: (builds) {
          if (builds.length < 2) {
            return const Center(
              child: Text('Create at least two builds to compare them.'),
            );
          }

          Build? find(int? id) {
            for (final b in builds) {
              if (b.id == id) return b;
            }
            return null;
          }

          final left = find(_leftId);
          final right = find(_rightId);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: _picker(
                        builds,
                        _leftId,
                        (v) => setState(() => _leftId = v),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _picker(
                        builds,
                        _rightId,
                        (v) => setState(() => _rightId = v),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: (left == null || right == null)
                    ? const Center(child: Text('Pick two builds to compare.'))
                    : ListView(
                        children: [
                          _row(
                            'Overview',
                            _SummaryCell(item: left),
                            _SummaryCell(item: right),
                          ),
                          for (final category in categorySpecFields.keys)
                            _row(
                              category,
                              _CategoryCell(target: left, category: category),
                              _CategoryCell(target: right, category: category),
                            ),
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

class _SummaryCell extends ConsumerWidget {
  final Build item;
  const _SummaryCell({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportAsync = ref.watch(buildReportProvider(item.id));

    return reportAsync.when(
      loading: () => const LinearProgressIndicator(),
      error: (e, st) => Text('Error: $e'),
      data: (report) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Chip(label: Text(item.status)),
          const SizedBox(height: 6),
          LinearProgressIndicator(value: report.progress),
          const SizedBox(height: 4),
          Text('${report.filledSlots}/${requiredSlots.length} slots filled'),
          Text(
            report.issuesText,
            style: TextStyle(
              color: report.conflicts > 0
                  ? Colors.red
                  : (report.toCheck > 0 ? Colors.blue : null),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryCell extends ConsumerWidget {
  final Build target;
  final String category;
  const _CategoryCell({required this.target, required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportAsync = ref.watch(buildReportProvider(target.id));

    return reportAsync.when(
      loading: () => const Text('...'),
      error: (e, st) => const Text('Error'),
      data: (report) {
        final parts = report.components
            .where((c) => c.category == category)
            .toList();

        if (parts.isEmpty) {
          return Text('Empty', style: TextStyle(color: Colors.grey[600]));
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final c in parts)
              Text(
                c.name,
                style: TextStyle(color: statusColors[report.statusOf(c.id)]),
              ),
          ],
        );
      },
    );
  }
}
