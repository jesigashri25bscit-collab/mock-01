import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/preservation_entry.dart';
import '../providers/entries_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_text_field.dart';
import '../widgets/preserva_brand.dart';

class AddEntryScreen extends StatefulWidget {
  static const String routeName = '/add-entry';

  const AddEntryScreen({super.key, this.entry});

  final PreservationEntry? entry;

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _regionController = TextEditingController();
  final TextEditingController _eraController = TextEditingController();
  final TextEditingController _summaryController = TextEditingController();
  final TextEditingController _ingredientsController = TextEditingController();
  final TextEditingController _stepsController = TextEditingController();
  final TextEditingController _storageLifeController = TextEditingController();
  final TextEditingController _safetyNotesController = TextEditingController();
  String _selectedMethod = '';
  String? _methodError;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final PreservationEntry? entry = widget.entry;
    if (entry == null) {
      return;
    }

    _selectedMethod = entry.method;
    _titleController.text = entry.title;
    _regionController.text = entry.region;
    _eraController.text = entry.era;
    _summaryController.text = entry.summary;
    _ingredientsController.text = entry.ingredients.join('\n');
    _stepsController.text = entry.steps.join('\n');
    _storageLifeController.text = entry.storageLife;
    _safetyNotesController.text = entry.safetyNotes;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _regionController.dispose();
    _eraController.dispose();
    _summaryController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    _storageLifeController.dispose();
    _safetyNotesController.dispose();
    super.dispose();
  }

  List<String> _lines(String value) {
    return value
        .split(RegExp(r'\r?\n'))
        .map((String line) => line.trim())
        .where((String line) => line.isNotEmpty)
        .toList();
  }

  void _selectMethod(String method) {
    setState(() {
      _selectedMethod = method;
      _methodError = null;
    });
  }

  void _save() {
    if (_isSaving) {
      return;
    }

    final bool formIsValid = _formKey.currentState!.validate();
    final bool methodIsValid = _selectedMethod.isNotEmpty;

    setState(() {
      _methodError = methodIsValid ? null : 'Select a method';
    });

    if (!formIsValid || !methodIsValid) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final PreservationEntry? existingEntry = widget.entry;
    final PreservationEntry entry = PreservationEntry(
      id: existingEntry?.id ?? 'custom-${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      method: _selectedMethod,
      region: _regionController.text.trim(),
      era: _eraController.text.trim(),
      summary: _summaryController.text.trim(),
      ingredients: _lines(_ingredientsController.text),
      steps: _lines(_stepsController.text),
      storageLife: _storageLifeController.text.trim(),
      safetyNotes: _safetyNotesController.text.trim(),
      sourceNote: existingEntry?.sourceNote ??
          'Family or local method recorded in Preserva.',
    );

    final EntriesProvider entries = context.read<EntriesProvider>();
    if (existingEntry == null) {
      entries.addEntry(entry);
    } else {
      entries.updateEntry(entry);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final bool isEditing = widget.entry != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Entry' : 'Add Entry')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                PreservaLogo(
                  emblemSize: 44,
                  fontSize: 18,
                  horizontal: true,
                  inverted: theme.brightness == Brightness.dark,
                ),
                const SizedBox(height: AppSpacing.lg),
                const ArchivalKicker(
                  text: 'Field Entry',
                  color: AppColors.terracotta,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isEditing
                      ? 'Edit this preservation method'
                      : 'Record a family method',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                const ArchivalRule(color: AppColors.antiqueGold),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Title',
                  controller: _titleController,
                  hint: 'e.g. Grandma’s garden beans',
                  icon: Icons.title,
                  textInputAction: TextInputAction.next,
                  validator: (String? value) {
                    final String title = value?.trim() ?? '';
                    if (title.length < 3) {
                      return 'Title must be at least 3 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Method',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: <Widget>[
                    for (final String method in EntriesProvider.entryMethods)
                      ChoiceChip(
                        label: Text(method),
                        selected: _selectedMethod == method,
                        onSelected: (bool selected) {
                          if (selected) {
                            _selectMethod(method);
                          }
                        },
                      ),
                  ],
                ),
                if (_methodError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(
                      _methodError!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.error,
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Region',
                  controller: _regionController,
                  icon: Icons.language,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Era',
                  controller: _eraController,
                  icon: Icons.history,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Summary',
                  controller: _summaryController,
                  icon: Icons.description_outlined,
                  keyboardType: TextInputType.multiline,
                  maxLines: 3,
                  minLines: 2,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Ingredients',
                  controller: _ingredientsController,
                  hint: 'One ingredient per line',
                  icon: Icons.list_alt,
                  keyboardType: TextInputType.multiline,
                  maxLines: 4,
                  minLines: 2,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Steps',
                  controller: _stepsController,
                  hint: 'One step per line, in order',
                  icon: Icons.format_list_numbered,
                  keyboardType: TextInputType.multiline,
                  maxLines: 5,
                  minLines: 3,
                  textInputAction: TextInputAction.next,
                  validator: (String? value) {
                    if (_lines(value ?? '').isEmpty) {
                      return 'Add at least one step';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Storage Life',
                  controller: _storageLifeController,
                  icon: Icons.access_time,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Safety Notes',
                  controller: _safetyNotesController,
                  icon: Icons.warning_amber_outlined,
                  keyboardType: TextInputType.multiline,
                  maxLines: 3,
                  minLines: 2,
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isSaving ? null : _save,
                        icon: const Icon(Icons.save_outlined),
                        label: Text(
                          _isSaving
                              ? 'Saving...'
                              : isEditing
                                  ? 'Update'
                                  : 'Save',
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.cancel_outlined),
                        label: const Text('Cancel'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
