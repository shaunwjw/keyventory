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
import '../../domain/component_categories.dart';

// label of the section for parts from categories the user made
const _othersLabel = 'Others';

class BuildDetailScreen extends ConsumerWidget {
  const BuildDetailScreen({super.key});

  Future<int?> _askQuantity(
    BuildContext context,
    Component c,
    int max, {
    int initial = 1,
    String confirmLabel = 'Assign',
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
              labelText: 'Quantity (up to $max)',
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
              child: Text(confirmLabel),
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

  // lets the user change how many of a part this build uses
  Future<void> _editQuantity(
    BuildContext context,
    WidgetRef ref,
    int buildId,
    Component c,
    int current,
  ) async {
    final db = ref.read(databaseProvider);
    final inventory = await db.watchInventory().first;
    final matches = inventory.where((i) => i.component.id == c.id);
    if (matches.isEmpty) return;

    // what this build could hold is whats still free plus what it already has
    final max = matches.first.remaining + current;

    if (!context.mounted) return;
    if (max <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Only 1 ${c.name} available, so the quantity stays at 1',
          ),
        ),
      );
      return;
    }

    final newQty = await _askQuantity(
      context,
      c,
      max,
      initial: current,
      confirmLabel: 'Save',
    );
    if (newQty == null || newQty == current) return;

    final error = await db.updateAssignmentQuantity(buildId, c.id, newQty);
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  // used for assigning and replacing, a null category means the others section
  Future<void> _pickComponentToAssign(
    BuildContext context,
    WidgetRef ref,
    int buildId, {
    required String? category,
    Component? replacing,
    int replacingQuantity = 1,
  }) async {
    final db = ref.read(databaseProvider);
    final inventory = await db.watchInventory().first;
    final assigned = await db.watchComponentsForBuild(buildId).first;
    final assignedIds = assigned.map((c) => c.id).toSet();

    // others offers every category the user made, otherwise just the one category
    final notInBuild = inventory.where((i) {
      final part = i.component;
      final inScope = category == null
          ? isCustomCategory(part.category)
          : part.category == category;
      return inScope && !assignedIds.contains(part.id);
    }).toList();

    // custom parts have no compatibility rules so no status is shown for them
    final showStatus = category != null && !isCustomCategory(category);

    final assignable = notInBuild.where((i) => i.isAvailable).toList();
    // owned but every unit is already in builds
    final exhausted = notInBuild
        .where((i) => i.total > 0 && !i.isAvailable)
        .toList();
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

    final title = replacing != null
        ? 'Replace ${replacing.name}'
        : (category == null ? 'Assign to Others' : 'Assign a $category');
    final emptyText = category == null
        ? 'Nothing available. Make a category and a part in the Inventory tab, then set a quantity on it.'
        : 'No $category available. Set a quantity on the ones you own in the Inventory tab.';

    final chosen = await showDialog<Component>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(title),
        children: [
          if (ranked.isEmpty && exhausted.isEmpty)
            Padding(padding: const EdgeInsets.all(16), child: Text(emptyText)),
          for (final rec in ranked)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, rec.component),
              child: Opacity(
                opacity:
                    showStatus &&
                        rec.result.status == CompatibilityStatus.incompatible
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
                            (showStatus ? '' : '${rec.component.category} | ') +
                                '${remainingById[rec.component.id]} available',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          if (showStatus &&
                              rec.result.status !=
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
                    if (showStatus)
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
    // when replacing, start from the old amount but never above what is left
    final startQty = replacing == null
        ? 1
        : (replacingQuantity > maxQty ? maxQty : replacingQuantity);

    // only switches ask how many, everything else just uses the start amount
    final quantity = quantityPromptCategories.contains(category)
        ? await _askQuantity(context, chosen, maxQty, initial: startQty)
        : startQty;
    if (quantity == null) return;

    final error = replacing == null
        ? await db.assignComponentToBuild(
            buildId,
            chosen.id,
            quantity: quantity,
          )
        : await db.replaceAssignment(
            buildId,
            replacing.id,
            chosen.id,
            quantity: quantity,
          );

    if (error != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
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
    final isOthers = category == _othersLabel;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 0),
      child: Row(
        children: [
          Text(category, style: Theme.of(context).textTheme.titleMedium),
          if (isOthers || !requiredSlots.contains(category))
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(
                isOthers ? 'your own categories' : 'optional',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          const Spacer(),
          TextButton.icon(
            onPressed: () => _pickComponentToAssign(
              context,
              ref,
              buildId,
              // null makes the picker offer every category the user made
              category: isOthers ? null : category,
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
    final isOthers = category == _othersLabel;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        dense: true,
        leading: const Icon(Icons.radio_button_unchecked, color: Colors.grey),
        title: Text(
          isOthers
              ? 'Nothing from your own categories assigned'
              : 'No $category assigned',
          style: const TextStyle(color: Colors.grey),
        ),
        onTap: () => _pickComponentToAssign(
          context,
          ref,
          buildId,
          category: isOthers ? null : category,
        ),
      ),
    );
  }

  // one assigned part with its actions and a warning panel when it has one
  Widget _assignedCard(
    BuildContext context,
    WidgetRef ref,
    Build build,
    Component c,
    ValidationResult? result,
    int quantity, {
    String? notes,
    Map<int, String> names = const {},
  }) {
    // parts from user made categories have no compatibility status
    final custom = isCustomCategory(c.category);
    final status = result?.status ?? CompatibilityStatus.compatible;
    final color = custom ? Colors.blueGrey : statusColors[status]!;
    // only switches use quantities above one, so only they can be edited
    final canEditQuantity = quantityPromptCategories.contains(c.category);

    final subtitleLines = <String>[
      if (custom) c.category,
      if (canEditQuantity)
        'x$quantity | tap to change'
      else if (quantity != 1)
        'x$quantity',
      if (custom && notes != null && notes.trim().isNotEmpty) notes.trim(),
    ];

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          ListTile(
            leading: Container(width: 4, color: color),
            title: Text(c.name),
            subtitle: subtitleLines.isEmpty
                ? null
                : Text(
                    subtitleLines.join('\n'),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
            trailing: custom
                ? null
                : Chip(
                    label: Text(statusLabels[status]!),
                    backgroundColor: color.withValues(alpha: 0.2),
                    labelStyle: TextStyle(color: color),
                  ),
            onTap: canEditQuantity
                ? () => _editQuantity(context, ref, build.id, c, quantity)
                : null,
          ),
          if (!custom &&
              status != CompatibilityStatus.compatible &&
              result != null)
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
                  // only a manual check can be dismissed, once the user has verified it
                  if (status == CompatibilityStatus.manualCheck &&
                      result.manualWith.isNotEmpty)
                    TextButton(
                      onPressed: () => ref
                          .read(databaseProvider)
                          .confirmPairs(build.id, c.id, result.manualWith),
                      child: const Text('Mark as checked'),
                    ),
                ],
              ),
            ),
          if (!custom && result != null && result.confirmedWith.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 16,
                    color: Colors.green,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Checked manually with '
                      '${result.confirmedWith.map((id) => names[id] ?? 'another part').join(', ')}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  TextButton(
                    onPressed: () => ref
                        .read(databaseProvider)
                        .undoConfirmation(build.id, c.id, result.confirmedWith),
                    child: const Text('Undo'),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 8, bottom: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _pickComponentToAssign(
                    context,
                    ref,
                    build.id,
                    category: c.category,
                    replacing: c,
                    replacingQuantity: quantity,
                  ),
                  icon: const Icon(Icons.swap_horiz, size: 18),
                  label: const Text('Replace'),
                ),
                TextButton.icon(
                  onPressed: () => ref
                      .read(databaseProvider)
                      .unassignComponentFromBuild(build.id, c.id),
                  icon: const Icon(Icons.close, size: 18),
                  label: const Text('Remove'),
                ),
              ],
            ),
          ),
        ],
      ),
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
                  builder: (_) =>
                      CompareBuildsScreen(initialLeftId: selectedId),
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
          final allSpecs =
              ref.watch(allSpecsProvider).value ?? const <ComponentSpec>[];
          // notes of the parts the user made, keyed by part id
          final notesById = {
            for (final s in allSpecs)
              if (s.specKey == 'notes') s.componentId: s.specValue,
          };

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

                    // part names by id, used in the "checked manually with" note
                    final names = {for (final c in components) c.id: c.name};

                    // built in categories keep their sections, parts from
                    // categories the user made all land in others
                    final byCategory = <String, List<Component>>{};
                    final otherParts = <Component>[];
                    for (final c in components) {
                      if (isCustomCategory(c.category)) {
                        otherParts.add(c);
                      } else {
                        byCategory.putIfAbsent(c.category, () => []).add(c);
                      }
                    }
                    otherParts.sort(
                      (a, b) => a.category == b.category
                          ? a.name.compareTo(b.name)
                          : a.category.compareTo(b.category),
                    );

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
                                names: names,
                              ),
                        ],
                        _sectionHeader(
                          context,
                          ref,
                          build.id,
                          _othersLabel,
                          otherParts.isNotEmpty,
                        ),
                        if (otherParts.isEmpty)
                          _emptySlot(context, ref, build.id, _othersLabel)
                        else
                          for (final c in otherParts)
                            _assignedCard(
                              context,
                              ref,
                              build,
                              c,
                              resultFor(c.id),
                              quantities[c.id] ?? 1,
                              notes: notesById[c.id],
                              names: names,
                            ),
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
