import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import '../../data/app_database.dart';
import '../../domain/component_categories.dart';
import '../../domain/spec_field_config.dart';

// stands in for the "Others" menu entry. it is never saved as a value
const _othersToken = '__others__';

class ComponentFormScreen extends ConsumerStatefulWidget {
  final Component? existing; // null = adding a new component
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
  String? _selectedCategory;

  // each spec field keeps its value in one of these, by field type
  final Map<String, TextEditingController> _textControllers = {};
  final Map<String, String?> _singleValues = {};
  // bumped to rebuild a dropdown after the "Others" dialog closes
  final Map<String, int> _fieldRevision = {};

  // what the form looked like when it opened, to tell if anything changed
  late final String _initialSnapshot;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _manufacturerController =
        TextEditingController(text: widget.existing?.manufacturer ?? '');
    _quantityController =
        TextEditingController(text: '${widget.existing?.quantity ?? 1}');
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

  void _loadSpecsFor(String category) {
    _textControllers.clear();
    _singleValues.clear();

    for (final key in categorySpecFields[category] ?? const <String>[]) {
      final existing = _existingValue(key);
      switch (configFor(category, key).type) {
        case SpecFieldType.text:
          _textControllers[key] = TextEditingController(text: existing ?? '');
        case SpecFieldType.dropdown:
          _singleValues[key] =
              (existing == null || existing.isEmpty) ? null : existing;
      }
    }
  }

  // everything the user can edit, flattened into one string
  String _snapshot() {
    final parts = <String>[
      _selectedCategory ?? '',
      _nameController.text.trim(),
      _manufacturerController.text.trim(),
      _quantityController.text.trim(),
    ];

    final category = _selectedCategory;
    if (category != null) {
      for (final key in categorySpecFields[category] ?? const <String>[]) {
        switch (configFor(category, key).type) {
          case SpecFieldType.text:
            parts.add('$key=${_textControllers[key]?.text.trim() ?? ''}');
          case SpecFieldType.dropdown:
            parts.add('$key=${_singleValues[key] ?? ''}');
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
      }
    }

    final db = ref.read(databaseProvider);
    await db.upsertComponent(
      componentId: widget.existing?.id,
      name: _nameController.text.trim(),
      manufacturer: _manufacturerController.text.trim(),
      category: category,
      quantity: int.parse(_quantityController.text.trim()),
      specs: specs,
    );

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
          // if the option being deleted is the one selected, clear it
          if (_singleValues[key] == deleted) {
            setState(() => _singleValues[key] = null);
          }
        },
      ),
    );

    if (!mounted) return;
    setState(() {
      if (picked != null) _singleValues[key] = picked;
      // a new key makes Flutter rebuild the dropdown with the right value
      _fieldRevision[key] = (_fieldRevision[key] ?? 0) + 1;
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
    final customs = (ref.watch(specOptionsProvider).value ?? const <SpecOption>[])
        .where((o) => o.fieldId == fieldId)
        .map((o) => o.value)
        .toList();
    final current = _singleValues[key];

    // built-in options, then the user's custom ones, then (if needed) the
    // saved value of a part whose option has since been deleted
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

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;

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
                      initialValue: _selectedCategory,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: [
                        for (final category in categorySpecFields.keys)
                          DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          ),
                      ],
                      onChanged: isEditing
                          ? null // locked once created (so saved specs stay valid)
                          : (value) {
                              if (value == null) return;
                              setState(() {
                                _selectedCategory = value;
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
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _manufacturerController,
                      decoration:
                          const InputDecoration(labelText: 'Manufacturer'),
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                              ? 'Required'
                              : null,
                    ),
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
                    if (_selectedCategory != null) ...[
                      const SizedBox(height: 20),
                      Text(
                        'Specifications',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '"(kit included)" options are treated as compatible. '
                        '"proprietary" and "universal" are flagged for a manual check.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      for (final key in categorySpecFields[_selectedCategory]!)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _specField(_selectedCategory!, key),
                        ),
                    ],
                  ],
                ),
              ),
              // pinned below the scrolling list, so it is always on screen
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
                        await ref
                            .read(databaseProvider)
                            .deleteSpecOption(o.id);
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