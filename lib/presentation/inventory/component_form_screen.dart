import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import '../../data/app_database.dart';
import '../../domain/component_categories.dart';

class ComponentFormScreen extends ConsumerStatefulWidget {
  final Component? existing; // null = adding a new component
  final List<ComponentSpec> existingSpecs;

  const ComponentFormScreen({
    super.key,
    this.existing,
    this.existingSpecs = const [],
  });

  @override
  ConsumerState<ComponentFormScreen> createState() =>
      _ComponentFormScreenState();
}

class _ComponentFormScreenState extends ConsumerState<ComponentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _manufacturerController;
  String? _selectedCategory;
  final Map<String, TextEditingController> _specControllers = {};

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.existing?.name ?? '');
    _manufacturerController =
        TextEditingController(text: widget.existing?.manufacturer ?? '');
    _selectedCategory = widget.existing?.category;
    if (_selectedCategory != null) {
      _buildSpecControllersFor(_selectedCategory!);
    }
  }

  void _buildSpecControllersFor(String category) {
    _specControllers.clear();
    final fields = categorySpecFields[category] ?? [];
    for (final key in fields) {
      String? existingValue;
      for (final s in widget.existingSpecs) {
        if (s.specKey == key) {
          existingValue = s.specValue;
          break;
        }
      }
      _specControllers[key] = TextEditingController(text: existingValue ?? '');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _manufacturerController.dispose();
    for (final c in _specControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _selectedCategory == null) {
      return;
    }

    final specs = {
      for (final entry in _specControllers.entries)
        entry.key: entry.value.text.trim(),
    };

    final db = ref.read(databaseProvider);
    await db.upsertComponent(
      componentId: widget.existing?.id,
      name: _nameController.text.trim(),
      manufacturer: _manufacturerController.text.trim(),
      category: _selectedCategory!,
      specs: specs,
    );

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Component' : 'Add Component'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                for (final category in categorySpecFields.keys)
                  DropdownMenuItem(value: category, child: Text(category)),
              ],
              onChanged: isEditing
                  ? null // locked once created (so saved specs stay valid)
                  : (value) {
                      if (value == null) return;
                      setState(() {
                        _selectedCategory = value;
                        _buildSpecControllersFor(value);
                      });
                    },
              validator: (value) => value == null ? 'Pick a category' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (value) =>
                  (value == null || value.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _manufacturerController,
              decoration: const InputDecoration(labelText: 'Manufacturer'),
              validator: (value) =>
                  (value == null || value.trim().isEmpty) ? 'Required' : null,
            ),
            if (_selectedCategory != null) ...[
              const SizedBox(height: 20),
              Text('Specifications',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final key in categorySpecFields[_selectedCategory]!)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    controller: _specControllers[key],
                    decoration: InputDecoration(labelText: key),
                  ),
                ),
            ],
            const SizedBox(height: 20),
            FilledButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}