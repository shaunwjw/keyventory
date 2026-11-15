import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import '../status_style.dart';
import '../../data/app_database.dart';
import 'builds_list_screen.dart';
import 'compare_builds_screen.dart';
import '../../domain/validation_result.dart';
import '../../domain/recommendation_engine.dart';
import '../../domain/build_report.dart';

class BuildDetailScreen extends ConsumerWidget {
  const BuildDetailScreen({super.key});

  Future<int?> _askQuantity(
    BuildContext context,
    Component c,
    int max, {
    int initial = 1,
  }) async {
    if (max <= 1) return 1; // nothing to choose

    final controller = TextEditingController(text: '$initial');
    String? error;

    // not disposing the controller on purpose, the closing animation still reads it
    return showDialog<int>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('How many ${c.name}?'),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Quantity ($max available)',
              errorText: error,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final q = int.tryParse(controller.text.trim());
                if (q == null || q < 1 || q > max) {
                  setDialogState(() => error = 'Enter a number from 1 to $max');
                  return;
                }
                Navigator.pop(context, q);
              },
              child: const Text('Assign'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _renameBuild(
    BuildContext context,
    WidgetRef ref,
    Build build,
  ) async {
    final controller = TextEditingController(text: build.name);

    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename build'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Build name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (name != null && name.isNotEmpty && name != build.name) {
      await ref.read(databaseProvider).renameBuild(build.id, name);
    }
  }

  // used for assigning and replacing, only parts of this category are offered
  Future<void> _pickComponentToAssign(
    BuildContext context,
    WidgetRef ref,
    int buildId, {
    required String category,
    Component? replacing,
    int replacingQuantity = 1,
  }) async {
    final db = ref.read(databaseProvider);
    final inventory = await db.watchInventory().first;
    final assigned = await db.watchComponentsForBuild(buildId).first;
    final assignedIds = assigned.map((c) => c.id).toSet();

    // only this category, and nothing thats already in the build
    final notInBuild = inventory.where((i) {
      if (i.component.category != category) return false;
      if (assignedIds.contains(i.component.id)) return false;
      return true;
    }).toList();

    final assignable = notInBuild.where((i) => i.isAvailable).toList();
    // owned but every unit is already in builds
    final exhausted =
        notInBuild.where((i) => i.total > 0 && !i.isAvailable).toList();
    final remainingById = {
      for (final i in notInBuild) i.component.id: i.remaining,
    };

    final specs = await db.fetchSpecsForComponents([
      ...assigned.map((c) => c.id),
      ...assignable.map((i) => i.component.id),
    ]);
    final rules = await db.fetchAllRules();

    final ranked = rankCandidates(
      // the part being replaced is on its way out so leave it out of the check
      buildComponents: assigned.where((c) => c.id != replacing?.id).toList(),
      candidates: assignable.map((i) => i.component).toList(),
      allSpecs: specs,
      rules: rules,
    );

    if (!context.mounted) return;

    final chosen = await showDialog<Component>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(
          replacing == null ? 'Assign a $category' : 'Replace ${replacing.name}',
        ),
        children: [
          if (ranked.isEmpty && exhausted.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'No $category available. Set a quantity on the ones you own in the Inventory tab.',
              ),
            ),
          for (final rec in ranked)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, rec.component),
              child: Opacity(
                opacity: rec.result.status == CompatibilityStatus.incompatible
                    ? 0.55
                    : 1,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(rec.component.name),
                          Text(
                            '${remainingById[rec.component.id]} available',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          if (rec.result.status !=
                              CompatibilityStatus.compatible)
                            Text(
                              rec.result.message,
                              style: TextStyle(
                                fontSize: 12,
                                color: statusColors[rec.result.status],
                              ),
                            ),
                        ],
                      ),
                    ),
                    Chip(
                      label: Text(statusLabels[rec.result.status]!),
                      backgroundColor: statusColors[rec.result.status]!
                          .withValues(alpha: 0.2),
                      labelStyle: TextStyle(
                        color: statusColors[rec.result.status],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          for (final item in exhausted)
            SimpleDialogOption(
              // no onPressed so tapping does nothing
              child: Opacity(
                opacity: 0.4,
                child: Text('${item.component.name} (none left)'),
              ),
            ),
        ],
      ),
    );

    if (chosen == null) return;
    if (!context.mounted) return;

    final maxQty = remainingById[chosen.id] ?? 1;
    final quantity = await _askQuantity(
      context,
      chosen,
      maxQty,
      initial: replacing == null
          ? 1
          : (replacingQuantity > maxQty ? maxQty : replacingQuantity),
    );
    if (quantity == null) return;

    final error = replacing == null
        ? await db.assignComponentToBuild(buildId, chosen.id, quantity: quantity)
        : await db.replaceAssignment(
            buildId,
            replacing.id,
            chosen.id,
            quantity: quantity,
          );

    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  // title row of a section with the add button on the right
  Widget _sectionHeader(
    BuildContext context,
    WidgetRef ref,
    int buildId,
    String category,
    bool hasParts,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 0),
      child: Row(
        children: [
          Text(category, style: Theme.of(context).textTheme.titleMedium),
          if (!requiredSlots.contains(category))
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(
                'optional',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          const Spacer(),
          TextButton.icon(
            onPressed: () => _pickComponentToAssign(
              context,
              ref,
              buildId,
              category: category,
            ),
            icon: const Icon(Icons.add, size: 18),
            label: Text(hasParts ? 'Add another' : 'Assign'),
          ),
        ],
      ),
    );
  }

  // what a section shows when nothing is assigned yet
  Widget _emptySlot(
    BuildContext context,
    WidgetRef ref,
    int buildId,
    String category,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        dense: true,
        leading: const Icon(Icons.radio_button_unchecked, color: Colors.grey),
        title: Text(
          'No $category assigned',
          style: const TextStyle(color: Colors.grey),
        ),
        onTap: () => _pickComponentToAssign(
          context,
          ref,
          buildId,
          category: category,
        ),
      ),
    );
  }

  // one assigned part plus its warning panel if it has one
  Widget _assignedCard(
    BuildContext context,
    WidgetRef ref,
    Build build,
    Component c,
    ValidationResult? result,
    int quantity,
  ) {
    final status = result?.status ?? CompatibilityStatus.compatible;
    final color = statusColors[status]!;

    return Column(
      children: [
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ListTile(
            leading: Container(width: 4, color: color),
            title: Text(c.name),
            subtitle: Text('x$quantity'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Chip(
                  label: Text(statusLabels[status]!),
                  backgroundColor: color.withValues(alpha: 0.2),
                  labelStyle: TextStyle(color: color),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => ref
                      .read(databaseProvider)
                      .unassignComponentFromBuild(build.id, c.id),
                ),
              ],
            ),
          ),
        ),
        if (status != CompatibilityStatus.compatible && result != null)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: color, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(result.message, style: TextStyle(color: color)),
                ),
                if (status == CompatibilityStatus.incompatible)
                  TextButton(
                    onPressed: () => _pickComponentToAssign(
                      context,
                      ref,
                      build.id,
                      category: c.category,
                      replacing: c,
                      replacingQuantity: quantity,
                    ),
                    child: const Text('Replace'),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final buildAsync = ref.watch(selectedBuildProvider);
    final selectedId = ref.watch(selectedBuildIdProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Build Details'),
        actions: [
          if (selectedId != null)
            IconButton(
              icon: const Icon(Icons.compare_arrows),
              tooltip: 'Compare with another build',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CompareBuildsScreen(initialLeftId: selectedId),
                ),
              ),
            ),
        ],
      ),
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
          final validationAsync = ref.watch(buildValidationProvider);
          final report = ref.watch(buildReportProvider(build.id)).value;
          final quantities =
              ref.watch(selectedBuildQuantitiesProvider).value ?? {};

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        build.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      tooltip: 'Rename build',
                      onPressed: () => _renameBuild(context, ref, build),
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
                    final results = validationAsync.value ?? [];
                    ValidationResult? resultFor(int componentId) {
                      for (final r in results) {
                        if (r.componentId == componentId) return r;
                      }
                      return null;
                    }

                    // group the assigned parts by category
                    final byCategory = <String, List<Component>>{};
                    for (final c in components) {
                      byCategory.putIfAbsent(c.category, () => []).add(c);
                    }

                    // the fixed sections first, then any category we didnt plan for
                    final sections = [
                      ...buildSlotOrder,
                      ...byCategory.keys.where(
                        (c) => !buildSlotOrder.contains(c),
                      ),
                    ];

                    return ListView(
                      children: [
                        for (final category in sections) ...[
                          _sectionHeader(
                            context,
                            ref,
                            build.id,
                            category,
                            (byCategory[category] ?? []).isNotEmpty,
                          ),
                          if ((byCategory[category] ?? []).isEmpty)
                            _emptySlot(context, ref, build.id, category)
                          else
                            for (final c in byCategory[category]!)
                              _assignedCard(
                                context,
                                ref,
                                build,
                                c,
                                resultFor(c.id),
                                quantities[c.id] ?? 1,
                              ),
                        ],
                        const SizedBox(height: 8),
                      ],
                    );
                  },
                ),
              ),
              if (report != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Build progress',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          Text(
                            '${report.filledSlots}/${requiredSlots.length} slots'
                            ' (${(report.progress * 100).round()}%)',
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(value: report.progress),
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