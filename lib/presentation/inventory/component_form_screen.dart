import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import '../../data/app_database.dart';
import '../../domain/component_categories.dart';
import '../../domain/spec_field_config.dart';

// stands in for the "Others" menu entry, never saved as a value
const _othersToken = '__others__';

// stands in for the "New category" menu entry, never saved
const _newCategoryToken = '__new_category__';

class ComponentFormScreen extends ConsumerStatefulWidget {
  final Component? existing; // null means adding a new component
  final List<ComponentSpec> existingSpecs;
  final int usedUnits; // units already assigned to builds

  const ComponentFormScreen({
    super.key,
    this.existing,
    this.existingSpecs = const [],
    this.usedUnits = 0,
  });

  @override
  ConsumerState<ComponentFormScreen> createState() =>
      _ComponentFormScreenState();
}

class _ComponentFormScreenState extends ConsumerState<ComponentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _manufacturerController;
  late final TextEditingController _quantityController;
  late final TextEditingController _notesController;
  // bumped to rebuild the category dropdown after the new category dialog
  int _categoryRevision = 0;
  late final TextEditingController _kitNameController;
  String? _selectedCategory;

  // declaring a kit, only offered for a case that isnt in a kit yet
  bool _isKit = false;
  final Set<String> _kitIncludes = {};

  // each spec field keeps its value in one of these, by field type
  final Map<String, TextEditingController> _textControllers = {};
  final Map<String, String?> _singleValues = {};
  final Map<String, Set<String>> _multiValues = {};
  // bumped to rebuild a dropdown after the others dialog closes
  final Map<String, int> _fieldRevision = {};

  // what the form looked like when it opened, to tell if anything changed
  late final String _initialSnapshot;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _manufacturerController = TextEditingController(
      text: widget.existing?.manufacturer ?? '',
    );
    _quantityController = TextEditingController(
      text: '${widget.existing?.quantity ?? 1}',
    );
    _kitNameController = TextEditingController();
    _notesController = TextEditingController(
      text: _existingValue('notes') ?? '',
    );
    _selectedCategory = widget.existing?.category;
    if (_selectedCategory != null) {
      _loadSpecsFor(_selectedCategory!);
    }
    _initialSnapshot = _snapshot();
  }

  String? _existingValue(String key) {
    for (final s in widget.existingSpecs) {
      if (s.specKey == key) return s.specValue;
    }
    return null;
  }

  // a case that already has a kit just uses the normal kit dropdown
  bool get _alreadyInKit => (_existingValue(kitKey) ?? '').isNotEmpty;
  // a category the user made, its only extra field is notes
  bool get _isCustom =>
      _selectedCategory != null && isCustomCategory(_selectedCategory!);

  // true when any field of the category offers the bundle options
  bool _usesBundleOptions(String category) {
    for (final key in categorySpecFields[category] ?? const <String>[]) {
      final options = configFor(category, key).options;
      if (options.any(bundleOptions.contains)) return true;
    }
    return false;
  }

  void _loadSpecsFor(String category) {
    _textControllers.clear();
    _singleValues.clear();
    _multiValues.clear();

    for (final key in categorySpecFields[category] ?? const <String>[]) {
      final existing = _existingValue(key);
      switch (configFor(category, key).type) {
        case SpecFieldType.text:
          _textControllers[key] = TextEditingController(text: existing ?? '');
        case SpecFieldType.dropdown:
          _singleValues[key] = (existing == null || existing.isEmpty)
              ? null
              : existing;
        case SpecFieldType.multiSelect:
          _multiValues[key] = existing == null
              ? <String>{}
              : splitValues(existing).toSet();
      }
    }
  }

  // everything the user can edit, squashed into one string
  String _snapshot() {
    final parts = <String>[
      _selectedCategory ?? '',
      _nameController.text.trim(),
      _manufacturerController.text.trim(),
      _quantityController.text.trim(),
      _notesController.text.trim(),
      'kit=$_isKit|${_kitNameController.text.trim()}|'
          '${(_kitIncludes.toList()..sort()).join(',')}',
    ];

    final category = _selectedCategory;
    if (category != null) {
      for (final key in categorySpecFields[category] ?? const <String>[]) {
        switch (configFor(category, key).type) {
          case SpecFieldType.text:
            parts.add('$key=${_textControllers[key]?.text.trim() ?? ''}');
          case SpecFieldType.dropdown:
            parts.add('$key=${_singleValues[key] ?? ''}');
          case SpecFieldType.multiSelect:
            final chosen = (_multiValues[key] ?? <String>{}).toList()..sort();
            parts.add('$key=${chosen.join(',')}');
        }
      }
    }
    return parts.join('\u0001');
  }

  bool get _isDirty => _snapshot() != _initialSnapshot;

  Future<void> _handleBack() async {
    if (!_isDirty) {
      Navigator.pop(context);
      return;
    }

    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text(
          'You have unsaved changes. If you leave now, they will be lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );

    if (discard == true && mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _manufacturerController.dispose();
    _quantityController.dispose();
    _kitNameController.dispose();
    _notesController.dispose();
    for (final c in _textControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _selectedCategory == null) {
      return;
    }

    final category = _selectedCategory!;
    final specs = <String, String>{};
    for (final key in categorySpecFields[category] ?? const <String>[]) {
      switch (configFor(category, key).type) {
        case SpecFieldType.text:
          specs[key] = _textControllers[key]?.text.trim() ?? '';
        case SpecFieldType.dropdown:
          specs[key] = _singleValues[key] ?? '';
        case SpecFieldType.multiSelect:
          specs[key] = (_multiValues[key] ?? <String>{}).join(', ');
      }
    }

        // notes are saved for every category, a blank value removes the row
    specs['notes'] = _notesController.text.trim();

    // declaring a kit sets the case's own kit to the new kit name
    final declaringKit = category == 'Case' && _isKit && !_alreadyInKit;
    final kitName = _kitNameController.text.trim();
    if (declaringKit) specs[kitKey] = kitName;

    final db = ref.read(databaseProvider);
    await db.upsertComponent(
      componentId: widget.existing?.id,
      name: _nameController.text.trim(),
      manufacturer: _isCustom ? '' : _manufacturerController.text.trim(),
      category: category,
      quantity: int.parse(_quantityController.text.trim()),
      specs: specs,
    );

    // the kit name shows up as an option on the case and the ticked categories
    if (declaringKit) await db.createKit(kitName, _kitIncludes.toList());

    if (mounted) Navigator.pop(context);
  }

  Future<void> _openOtherOptions(
    String key,
    String fieldId,
    String label,
    List<String> builtIn,
  ) async {
    final picked = await showDialog<String>(
      context: context,
      builder: (_) => _OtherOptionsDialog(
        fieldId: fieldId,
        label: label,
        builtInOptions: builtIn,
        onDeleted: (deleted) {
          // if the option being deleted is the selected one, clear it
          if (_singleValues[key] == deleted) {
            setState(() => _singleValues[key] = null);
          }
        },
      ),
    );

    if (!mounted) return;
    setState(() {
      if (picked != null) _singleValues[key] = picked;
      // a new key makes flutter rebuild the dropdown with the right value
      _fieldRevision[key] = (_fieldRevision[key] ?? 0) + 1;
    });
  }

  // opens the dialog for making or removing categories, a new one gets selected
  Future<void> _openNewCategory() async {
    final picked = await showDialog<String>(
      context: context,
      builder: (_) => _NewCategoryDialog(
        onDeleted: (name) {
          // the deleted category was the selected one
          if (_selectedCategory == name) {
            setState(() => _selectedCategory = null);
          }
        },
      ),
    );

    if (!mounted) return;
    setState(() {
      if (picked != null) {
        _selectedCategory = picked;
        _isKit = false;
        _kitIncludes.clear();
        _loadSpecsFor(picked);
      }
      // a new key makes flutter rebuild the dropdown with the right value
      _categoryRevision++;
    });
  }

  // same dialog as the dropdowns, a picked option gets added to the selection
  Future<void> _openOtherForMulti(
    String key,
    String fieldId,
    String label,
    List<String> builtIn,
  ) async {
    final picked = await showDialog<String>(
      context: context,
      builder: (_) => _OtherOptionsDialog(
        fieldId: fieldId,
        label: label,
        builtInOptions: builtIn,
        onDeleted: (deleted) =>
            setState(() => _multiValues[key]?.remove(deleted)),
      ),
    );

    if (!mounted || picked == null) return;
    setState(() {
      final chosen = _multiValues.putIfAbsent(key, () => <String>{});
      chosen.remove(notSupported);
      chosen.add(picked);
    });
  }

  Widget _specField(String category, String key) {
    final config = configFor(category, key);
    final label = labelFor(key);

    if (config.type == SpecFieldType.text) {
      return TextFormField(
        controller: _textControllers[key],
        decoration: InputDecoration(labelText: label),
      );
    }

    final fieldId = configIdFor(category, key);
    final customs =
        (ref.watch(specOptionsProvider).value ?? const <SpecOption>[])
            .where((o) => o.fieldId == fieldId)
            .map((o) => o.value)
            .toList();

    if (config.type == SpecFieldType.multiSelect) {
      final chosen = _multiValues[key] ??= <String>{};
      // built in options, then custom ones, then anything saved that is no longer listed
      final options = <String>{
        ...config.options,
        ...customs,
        ...chosen,
      }.toList();

      return InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        child: Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final option in options)
              FilterChip(
                label: Text(option),
                selected: chosen.contains(option),
                onSelected: (on) => setState(() {
                  if (on) {
                    if (option == notSupported) {
                      // not supported excludes every other option
                      chosen
                        ..clear()
                        ..add(option);
                    } else {
                      chosen
                        ..remove(notSupported)
                        ..add(option);
                    }
                  } else {
                    chosen.remove(option);
                  }
                }),
              ),
            ActionChip(
              avatar: const Icon(Icons.add, size: 16),
              label: const Text('Others'),
              onPressed: () =>
                  _openOtherForMulti(key, fieldId, label, config.options),
            ),
          ],
        ),
      );
    }

    final current = _singleValues[key];

    // built in options, then the custom ones, then (if needed) the saved value
    // of a part whose option has since been deleted
    final options = <String>[
      ...config.options,
      ...customs.where((c) => !config.options.contains(c)),
      if (current != null &&
          !config.options.contains(current) &&
          !customs.contains(current))
        current,
    ];

    return DropdownButtonFormField<String>(
      key: ValueKey('$category.$key#${_fieldRevision[key] ?? 0}'),
      initialValue: current,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        const DropdownMenuItem<String>(
          value: null,
          child: Text('Not specified'),
        ),
        for (final o in options)
          DropdownMenuItem<String>(value: o, child: Text(o)),
        const DropdownMenuItem<String>(
          value: _othersToken,
          child: Text(
            'Others (add or remove options)...',
            style: TextStyle(fontStyle: FontStyle.italic),
          ),
        ),
      ],
      onChanged: (value) {
        if (value == _othersToken) {
          _openOtherOptions(key, fieldId, label, config.options);
        } else {
          setState(() => _singleValues[key] = value);
        }
      },
    );
  }

  // the "this case is a kit" part, only shown for a case
  Widget _kitSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('This case is a kit'),
              subtitle: const Text(
                'Parts from the same kit are treated as compatible with each other',
              ),
              value: _isKit,
              onChanged: (on) => setState(() {
                _isKit = on;
                // start the kit name off as the case name
                if (on && _kitNameController.text.isEmpty) {
                  _kitNameController.text = _nameController.text.trim();
                }
              }),
            ),
            if (_isKit) ...[
              TextFormField(
                controller: _kitNameController,
                decoration: const InputDecoration(labelText: 'Kit name'),
                validator: (value) {
                  final name = (value ?? '').trim();
                  if (name.isEmpty) return 'Give the kit a name';
                  final taken =
                      (ref.read(specOptionsProvider).value ??
                              const <SpecOption>[])
                          .any(
                            (o) =>
                                o.fieldId == 'Case.kit' &&
                                o.value.toLowerCase() == name.toLowerCase(),
                          );
                  if (taken) return 'A kit with this name already exists';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text(
                'What else comes in the kit?',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final category in kitIncludableCategories)
                    FilterChip(
                      label: Text(category),
                      selected: _kitIncludes.contains(category),
                      onSelected: (on) => setState(() {
                        if (on) {
                          _kitIncludes.add(category);
                        } else {
                          _kitIncludes.remove(category);
                        }
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'The kit name becomes an option on the case and on every '
                'category you tick here.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }

  // lists the builds this part is in, with how many units each build uses
  Widget _assignedSection(int componentId) {
    final assignedAsync = ref.watch(assignedBuildsProvider(componentId));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Currently assigned to',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            assignedAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: LinearProgressIndicator(),
              ),
              error: (e, st) => Text('Error: $e'),
              data: (assigned) {
                if (assigned.isEmpty) {
                  return Text(
                    'Not assigned to any build',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  );
                }
                return Column(
                  children: [
                    for (final entry in assigned)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        leading: const Icon(Icons.build_outlined, size: 20),
                        title: Text(entry.build.name),
                        subtitle: Text(entry.build.status),
                        trailing: entry.quantity != 1
                            ? Text('x${entry.quantity}')
                            : null,
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    // built in categories, then the ones the user made
    final customNames =
        (ref.watch(customCategoriesProvider).value ?? const <CustomCategory>[])
            .map((c) => c.name);
    final categoryNames = <String>{
      ...categorySpecFields.keys,
      ...customNames,
      if (_selectedCategory != null) _selectedCategory!,
    }.toList();

    return PopScope(
      // we decide ourselves whether leaving is allowed (see _handleBack)
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isEditing ? 'Edit Component' : 'Add Component'),
        ),
        body: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    DropdownButtonFormField<String>(
                      key: ValueKey('category#$_categoryRevision'),
                      initialValue: _selectedCategory,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: [
                        for (final category in categoryNames)
                          DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          ),
                        if (!isEditing)
                          const DropdownMenuItem(
                            value: _newCategoryToken,
                            child: Text(
                              'New category...',
                              style: TextStyle(fontStyle: FontStyle.italic),
                            ),
                          ),
                      ],
                      onChanged: isEditing
                          ? null // locked once created so saved specs stay valid
                          : (value) {
                              if (value == null) return;
                              if (value == _newCategoryToken) {
                                _openNewCategory();
                                return;
                              }
                              setState(() {
                                _selectedCategory = value;
                                _isKit = false;
                                _kitIncludes.clear();
                                _loadSpecsFor(value);
                              });
                            },
                      validator: (value) =>
                          value == null ? 'Pick a category' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Name'),
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                          ? 'Required'
                          : null,
                    ),
                    if (!_isCustom) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _manufacturerController,
                        decoration: const InputDecoration(
                          labelText: 'Manufacturer',
                        ),
                        validator: (value) =>
                            (value == null || value.trim().isEmpty)
                            ? 'Required'
                            : null,
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _quantityController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Quantity owned',
                        helperText: widget.usedUnits > 0
                            ? '${widget.usedUnits} already assigned to builds'
                            : null,
                      ),
                      validator: (value) {
                        final q = int.tryParse((value ?? '').trim());
                        if (q == null || q < 0) {
                          return 'Enter a whole number, 0 or more';
                        }
                        if (q < widget.usedUnits) {
                          return 'Can\'t go below ${widget.usedUnits} (already assigned)';
                        }
                        return null;
                      },
                    ),
                    
                    if (_selectedCategory == 'Case' && !_alreadyInKit) ...[
                      const SizedBox(height: 16),
                      _kitSection(),
                    ],
                    if (_selectedCategory != null && !_isCustom) ...[
                      const SizedBox(height: 20),
                      Text(
                        'Specifications',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (_usesBundleOptions(_selectedCategory!)) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Proprietary (included with kit) only fits parts from the same '
                          'kit. Universal options are flagged for a manual check instead '
                          'of failing, and so is plain Proprietary.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                      const SizedBox(height: 12),
                      for (final key in categorySpecFields[_selectedCategory]!)
                        // the case's kit dropdown is replaced by the toggle while declaring
                        if (!(key == kitKey && _isKit))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _specField(_selectedCategory!, key),
                          ),
                    ],
                                        // every category gets notes, saved as the notes spec
                    if (_selectedCategory != null) ...[
                      SizedBox(height: _isCustom ? 16 : 4),
                      TextFormField(
                        controller: _notesController,
                        decoration: const InputDecoration(
                          labelText: 'Notes',
                          alignLabelWithHint: true,
                        ),
                        textCapitalization: TextCapitalization.sentences,
                        minLines: 3,
                        maxLines: 6,
                      ),
                    ],
                    if (isEditing) ...[
                      const SizedBox(height: 8),
                      _assignedSection(widget.existing!.id),
                    ],
                  ],
                ),
              ),
              // pinned below the scrolling list so its always on screen
              const Divider(height: 1),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _save,
                      child: const Text('Save'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// the dialog behind the "Others" entry: add a new option, or delete one
class _OtherOptionsDialog extends ConsumerStatefulWidget {
  final String fieldId;
  final String label;
  final List<String> builtInOptions;
  final void Function(String deletedValue) onDeleted;

  const _OtherOptionsDialog({
    required this.fieldId,
    required this.label,
    required this.builtInOptions,
    required this.onDeleted,
  });

  @override
  ConsumerState<_OtherOptionsDialog> createState() =>
      _OtherOptionsDialogState();
}

class _OtherOptionsDialogState extends ConsumerState<_OtherOptionsDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'Enter a name for the new option');
      return;
    }
    if (text.contains(',')) {
      setState(() => _error = 'Commas are not allowed in options');
      return;
    }

    // if it already exists (ignoring case), select that one instead of
    // creating a near-duplicate such as "usb-c" next to "USB-C"
    final all = ref.read(specOptionsProvider).value ?? const <SpecOption>[];
    final existing = [
      ...widget.builtInOptions,
      ...all.where((o) => o.fieldId == widget.fieldId).map((o) => o.value),
    ];
    for (final option in existing) {
      if (option.toLowerCase() == text.toLowerCase()) {
        Navigator.pop(context, option);
        return;
      }
    }

    await ref.read(databaseProvider).addSpecOption(widget.fieldId, text);
    if (mounted) Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) {
    final customs =
        (ref.watch(specOptionsProvider).value ?? const <SpecOption>[])
            .where((o) => o.fieldId == widget.fieldId)
            .toList();

    return AlertDialog(
      title: Text('${widget.label}: other options'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'New option',
                errorText: _error,
              ),
              onSubmitted: (_) => _add(),
            ),
            const SizedBox(height: 16),
            Text(
              'Your custom options',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            if (customs.isEmpty)
              Text('None yet.', style: Theme.of(context).textTheme.bodySmall)
            else
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final o in customs)
                    InputChip(
                      label: Text(o.value),
                      onDeleted: () async {
                        await ref.read(databaseProvider).deleteSpecOption(o.id);
                        widget.onDeleted(o.value);
                      },
                    ),
                ],
              ),
            const SizedBox(height: 8),
            Text(
              'Deleting an option does not change parts that already use it.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
        FilledButton(onPressed: _add, child: const Text('Add')),
      ],
    );
  }
}

// the dialog behind "New category": make a category or remove an unused one
class _NewCategoryDialog extends ConsumerStatefulWidget {
  final void Function(String deletedName) onDeleted;

  const _NewCategoryDialog({required this.onDeleted});

  @override
  ConsumerState<_NewCategoryDialog> createState() => _NewCategoryDialogState();
}

class _NewCategoryDialogState extends ConsumerState<_NewCategoryDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'Enter a category name');
      return;
    }
    if (text.length > 30) {
      setState(() => _error = 'Keep it under 30 characters');
      return;
    }

    final lower = text.toLowerCase();
    // built in names and the others section are taken
    final reserved = [...categorySpecFields.keys, 'Others'];
    if (reserved.any((r) => r.toLowerCase() == lower)) {
      setState(
        () => _error = 'That name is already used by a built in category',
      );
      return;
    }

    // an existing category with the same name is just selected
    final existing =
        ref.read(customCategoriesProvider).value ?? const <CustomCategory>[];
    for (final c in existing) {
      if (c.name.toLowerCase() == lower) {
        Navigator.pop(context, c.name);
        return;
      }
    }

    await ref.read(databaseProvider).addCustomCategory(text);
    if (mounted) Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) {
    final customs =
        ref.watch(customCategoriesProvider).value ?? const <CustomCategory>[];
    final used =
        ref
            .watch(inventoryProvider)
            .value
            ?.map((i) => i.component.category)
            .toSet() ??
        <String>{};

    return AlertDialog(
      title: const Text('New category'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Category name',
                hintText: 'e.g., deskmat',
                errorText: _error,
              ),
              onSubmitted: (_) => _add(),
            ),
            const SizedBox(height: 16),
            Text(
              'Your categories',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            if (customs.isEmpty)
              Text('None yet.', style: Theme.of(context).textTheme.bodySmall)
            else
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final c in customs)
                    InputChip(
                      label: Text(c.name),
                      // a category that still has parts cant be deleted
                      onDeleted: used.contains(c.name)
                          ? null
                          : () async {
                              final error = await ref
                                  .read(databaseProvider)
                                  .deleteCustomCategory(c.id, c.name);
                              if (error != null && mounted) {
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(SnackBar(content: Text(error)));
                              } else {
                                widget.onDeleted(c.name);
                              }
                            },
                    ),
                ],
              ),
            const SizedBox(height: 8),
            Text(
              'Only categories with no parts can be deleted.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
        FilledButton(onPressed: _add, child: const Text('Add')),
      ],
    );
  }
}
