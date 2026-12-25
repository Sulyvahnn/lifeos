import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/widgets/paper_card.dart';
import '../../../../core/theme/lifeos_tokens.dart';
import '../../../atlas/domain/atlas_models.dart';
import '../../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../application/log_node_providers.dart';
import '../../domain/log_schema_models.dart';
import '../../domain/starter_log_schemas.dart';

/// Modal bottom sheet for creating or editing a versioned Log Node Schema in
/// Schema Studio, enforcing `field_key` and `type` immutability for persisted
/// fields.
class SchemaEditorSheet extends ConsumerStatefulWidget {
  const SchemaEditorSheet({
    super.key,
    this.existing,
  });

  final LogSchemaBundle? existing;

  static Future<bool?> show(
    BuildContext context, {
    LogSchemaBundle? existing,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SchemaEditorSheet(existing: existing),
    );
  }

  @override
  ConsumerState<SchemaEditorSheet> createState() => _SchemaEditorSheetState();
}

class _SchemaEditorSheetState extends ConsumerState<SchemaEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _slugController;
  late final TextEditingController _summaryTemplateController;
  late final TextEditingController _defaultMetricController;

  late String _iconKey;
  late LogNodeKind _nodeKind;
  late bool _pinnedQuickAdd;
  late bool _prefillLastValues;
  MetricAggregation? _aggregation;
  late List<LogFieldDefinition> _fields;
  late Set<String> _persistedKeys;
  late Map<String, Set<String>> _persistedSubKeysByParent;
  bool _slugManuallyEdited = false;

  bool _saving = false;
  String? _errorText;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final bundle = widget.existing;
    final schema = bundle?.schema;
    final def = bundle?.definition;

    _nameController = TextEditingController(text: schema?.name ?? '');
    _slugController = TextEditingController(text: schema?.slug ?? '');
    _summaryTemplateController =
        TextEditingController(text: def?.displaySummaryTemplate ?? '');
    _defaultMetricController =
        TextEditingController(text: def?.defaultChartMetric ?? '');

    _iconKey = schema?.iconKey ?? 'notes';
    _nodeKind = bundle?.nodeKind ?? LogNodeKind.log;
    _pinnedQuickAdd = schema?.pinnedQuickAdd ?? true;
    _prefillLastValues = schema?.prefillLastValues ?? false;
    _aggregation = def?.aggregation;
    _fields = List<LogFieldDefinition>.from(def?.fields ?? const []);
    _persistedKeys = {
      for (final f in def?.fields ?? const <LogFieldDefinition>[]) f.key,
    };
    _persistedSubKeysByParent = {
      for (final f in def?.fields ?? const <LogFieldDefinition>[])
        if (f.subFields != null)
          f.key: {for (final s in f.subFields!) s.key},
    };
    _nameController.addListener(_syncAutoSlug);
  }

  void _syncAutoSlug() {
    if (_isEditing || _slugManuallyEdited) {
      return;
    }
    final derived = normalizeSchemaSlug(_nameController.text);
    if (_nameController.text.trim().isEmpty) {
      _slugController.text = '';
      return;
    }
    _slugController.text = derived;
  }

  @override
  void dispose() {
    _nameController.removeListener(_syncAutoSlug);
    _nameController.dispose();
    _slugController.dispose();
    _summaryTemplateController.dispose();
    _defaultMetricController.dispose();
    super.dispose();
  }

  List<LogFieldDefinition> get _activeFields =>
      _fields.where((f) => !f.deprecated).toList(growable: false);

  List<LogFieldDefinition> get _deprecatedFields =>
      _fields.where((f) => f.deprecated).toList(growable: false);

  Future<void> _addOrEditField({LogFieldDefinition? existingField}) async {
    final isPersisted =
        existingField != null && _persistedKeys.contains(existingField.key);
    final blockedKeys = {
      for (final f in _fields)
        if (existingField == null || f.key != existingField.key) f.key,
    };
    final persistedSubKeys = existingField != null
        ? (_persistedSubKeysByParent[existingField.key] ?? const <String>{})
        : const <String>{};

    final result = await _FieldDefinitionDialog.show(
      context,
      existing: existingField,
      lockKeyAndType: isPersisted,
      blockedKeys: blockedKeys,
      persistedSubKeys: persistedSubKeys,
      allowRepeatableGroup: true,
    );
    if (result == null || !mounted) {
      return;
    }

    setState(() {
      _errorText = null;
      if (existingField == null) {
        _fields = <LogFieldDefinition>[..._fields, result];
      } else {
        _fields = [
          for (final f in _fields) f.key == existingField.key ? result : f,
        ];
      }
    });
  }

  void _removeOrDeprecateField(LogFieldDefinition target) {
    setState(() {
      if (_persistedKeys.contains(target.key)) {
        _fields = [
          for (final f in _fields)
            f.key == target.key
                ? f.copyWith(deprecated: true, required: false)
                : f,
        ];
      } else {
        _fields = _fields.where((f) => f.key != target.key).toList();
      }
    });
  }

  void _restoreDeprecatedField(LogFieldDefinition target) {
    setState(() {
      _fields = [
        for (final f in _fields)
          f.key == target.key ? f.copyWith(deprecated: false) : f,
      ];
    });
  }

  void _moveActiveField(int activeIndex, int delta) {
    final active = List<LogFieldDefinition>.from(_activeFields);
    final targetIndex = activeIndex + delta;
    if (targetIndex < 0 || targetIndex >= active.length) {
      return;
    }
    final moved = active.removeAt(activeIndex);
    active.insert(targetIndex, moved);
    setState(() {
      _fields = <LogFieldDefinition>[...active, ..._deprecatedFields];
    });
  }

  Future<void> _save() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    if (_activeFields.isEmpty) {
      setState(() => _errorText = 'Add at least one active field.');
      return;
    }

    final template = _summaryTemplateController.text.trim();
    final metricKey = _defaultMetricController.text.trim();
    final definition = LogSchemaDefinition(
      fields: _fields,
      defaultChartMetric: metricKey.isEmpty ? null : metricKey,
      aggregation: _aggregation,
      displaySummaryTemplate: template.isEmpty ? null : template,
    );
    final defError = definition.validate();
    if (defError != null) {
      setState(() => _errorText = defError);
      return;
    }

    setState(() {
      _saving = true;
      _errorText = null;
    });

    final repo = ref.read(logNodeRepositoryProvider);
    try {
      if (_isEditing) {
        await repo.updateSchema(
          id: widget.existing!.schema.id,
          name: _nameController.text,
          iconKey: _iconKey,
          nodeKind: _nodeKind,
          pinnedQuickAdd: _pinnedQuickAdd,
          prefillLastValues: _prefillLastValues,
          definition: definition,
        );
      } else {
        await repo.createSchema(
          slug: _slugController.text,
          name: _nameController.text,
          iconKey: _iconKey,
          nodeKind: _nodeKind,
          pinnedQuickAdd: _pinnedQuickAdd,
          prefillLastValues: _prefillLastValues,
          definition: definition,
        );
      }
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _errorText = error.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final activeFields = _activeFields;
    final deprecatedFields = _deprecatedFields;
    final currentVersion = widget.existing?.schema.currentVersion ?? 1;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        tokens.spaceLg,
        tokens.spaceMd,
        tokens.spaceLg,
        tokens.spaceXl + viewInsets.bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AtlasSheetHandle(),
            SizedBox(height: tokens.spaceLg),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _isEditing ? 'Edit Log Type' : 'New Log Type',
                    style: tokens.sectionTitle,
                  ),
                ),
                if (_isEditing)
                  AtlasBadge(label: 'v$currentVersion', muted: true),
              ],
            ),
            if (_isEditing) ...[
              SizedBox(height: tokens.spaceXs),
              Text(
                'Saving field changes publishes v${currentVersion + 1} while '
                'keeping historical entries pinned to their original version.',
                style: tokens.caption,
              ),
            ],
            SizedBox(height: tokens.spaceLg),
            TextFormField(
              controller: _nameController,
              enabled: !_saving,
              autofocus: !_isEditing,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'e.g. Caffeine, Mood, Reading',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a log type name.';
                }
                return null;
              },
            ),
            SizedBox(height: tokens.spaceMd),
            TextFormField(
              controller: _slugController,
              enabled: !_saving && !_isEditing,
              onChanged: (_) => _slugManuallyEdited = true,
              decoration: InputDecoration(
                labelText: 'Slug (immutable)',
                hintText: 'e.g. caffeine',
                helperText: _isEditing
                    ? 'Locked so links, metric rules, and MCP schemas stay stable.'
                    : 'Lowercase snake_case identifier.',
              ),
              validator: (value) {
                final trimmed = value?.trim().toLowerCase() ?? '';
                if (!kLogIdentifierPattern.hasMatch(trimmed)) {
                  return 'Use lowercase letters, digits, and underscores.';
                }
                return null;
              },
            ),
            SizedBox(height: tokens.spaceMd),
            Text('Kind', style: tokens.label),
            SizedBox(height: tokens.spaceXs),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<LogNodeKind>(
                segments: const [
                  ButtonSegment<LogNodeKind>(
                    value: LogNodeKind.log,
                    label: Text('Log Entry'),
                    icon: Icon(Icons.notes_outlined),
                  ),
                  ButtonSegment<LogNodeKind>(
                    value: LogNodeKind.appointment,
                    label: Text('Appointment'),
                    icon: Icon(Icons.event_outlined),
                  ),
                ],
                selected: <LogNodeKind>{_nodeKind},
                onSelectionChanged: _saving
                    ? null
                    : (sel) => setState(() => _nodeKind = sel.first),
              ),
            ),
            SizedBox(height: tokens.spaceMd),
            Text('Icon', style: tokens.label),
            SizedBox(height: tokens.spaceSm),
            Wrap(
              spacing: tokens.spaceSm,
              runSpacing: tokens.spaceSm,
              children: [
                for (final option in logSchemaIconRegistry)
                  ChoiceChip(
                    label: Text(option.label),
                    avatar: Icon(
                      option.icon,
                      size: 16,
                      color: _iconKey == option.key
                          ? tokens.accent
                          : tokens.inkSecondary,
                    ),
                    selected: _iconKey == option.key,
                    onSelected: _saving
                        ? null
                        : (_) => setState(() => _iconKey = option.key),
                  ),
              ],
            ),
            SizedBox(height: tokens.spaceSm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Pin to Quick-Add', style: tokens.body),
              subtitle: Text(
                'Show in the global 2-tap Quick-Add sheet.',
                style: tokens.caption,
              ),
              value: _pinnedQuickAdd,
              onChanged: _saving
                  ? null
                  : (v) => setState(() => _pinnedQuickAdd = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Repeat Last prefill', style: tokens.body),
              subtitle: Text(
                'Pre-fill new entries with your previous session as editable hints.',
                style: tokens.caption,
              ),
              value: _prefillLastValues,
              onChanged: _saving
                  ? null
                  : (v) => setState(() => _prefillLastValues = v),
            ),
            SizedBox(height: tokens.spaceLg),
            Row(
              children: [
                Expanded(
                  child: Text('Fields', style: tokens.sectionTitle),
                ),
                OutlinedButton.icon(
                  onPressed: _saving ? null : () => unawaited(_addOrEditField()),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Field'),
                ),
              ],
            ),
            SizedBox(height: tokens.spaceSm),
            if (activeFields.isEmpty)
              PaperCard(
                subtle: true,
                padding: EdgeInsets.all(tokens.spaceMd),
                child: Text(
                  'No fields yet. Add fields like numbers, ratings, selects, '
                  'or repeatable groups.',
                  style: tokens.caption,
                ),
              )
            else
              for (var i = 0; i < activeFields.length; i++) ...[
                PaperCard(
                  subtle: true,
                  padding: EdgeInsets.all(tokens.spaceMd),
                  onTap: _saving
                      ? null
                      : () => unawaited(
                            _addOrEditField(existingField: activeFields[i]),
                          ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: tokens.spaceXs,
                              runSpacing: tokens.spaceXs,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(activeFields[i].label, style: tokens.cardTitle),
                                AtlasBadge(label: activeFields[i].type.label, muted: true),
                                if (activeFields[i].required)
                                  const AtlasBadge(label: 'Required', highlighted: true),
                              ],
                            ),
                            SizedBox(height: tokens.spaceXs / 2),
                            Text(
                              activeFields[i].key,
                              style: tokens.mono,
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'Field options',
                        onSelected: (action) {
                          switch (action) {
                            case 'edit':
                              unawaited(
                                _addOrEditField(existingField: activeFields[i]),
                              );
                            case 'up':
                              _moveActiveField(i, -1);
                            case 'down':
                              _moveActiveField(i, 1);
                            case 'remove':
                              _removeOrDeprecateField(activeFields[i]);
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem<String>(
                            value: 'edit',
                            child: Text('Edit field'),
                          ),
                          if (i > 0)
                            const PopupMenuItem<String>(
                              value: 'up',
                              child: Text('Move up'),
                            ),
                          if (i < activeFields.length - 1)
                            const PopupMenuItem<String>(
                              value: 'down',
                              child: Text('Move down'),
                            ),
                          PopupMenuItem<String>(
                            value: 'remove',
                            child: Text(
                              _persistedKeys.contains(activeFields[i].key)
                                  ? 'Deprecate field'
                                  : 'Remove field',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: tokens.spaceSm),
              ],
            if (deprecatedFields.isNotEmpty) ...[
              SizedBox(height: tokens.spaceSm),
              Text('Deprecated fields (kept for history)', style: tokens.caption),
              SizedBox(height: tokens.spaceXs),
              Wrap(
                spacing: tokens.spaceSm,
                runSpacing: tokens.spaceXs,
                children: [
                  for (final dep in deprecatedFields)
                    ActionChip(
                      avatar: Icon(Icons.restore, size: 16, color: tokens.inkMuted),
                      label: Text('${dep.label} (${dep.key})'),
                      onPressed: _saving ? null : () => _restoreDeprecatedField(dep),
                    ),
                ],
              ),
            ],
            SizedBox(height: tokens.spaceLg),
            Text('Display & Analytics Hints (optional)', style: tokens.label),
            SizedBox(height: tokens.spaceSm),
            TextFormField(
              controller: _summaryTemplateController,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Summary template',
                hintText: 'e.g. {{cups}} cups · {{drink}}',
              ),
            ),
            SizedBox(height: tokens.spaceMd),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _defaultMetricController,
                    enabled: !_saving,
                    decoration: const InputDecoration(
                      labelText: 'Default chart field',
                      hintText: 'e.g. duration_min',
                    ),
                  ),
                ),
                SizedBox(width: tokens.spaceSm),
                Expanded(
                  child: DropdownButtonFormField<MetricAggregation?>(
                    key: ValueKey<String>(
                      'schema_agg_${_aggregation?.dbValue ?? 'none'}',
                    ),
                    initialValue: _aggregation,
                    decoration: const InputDecoration(labelText: 'Aggregation'),
                    items: [
                      const DropdownMenuItem<MetricAggregation?>(
                        value: null,
                        child: Text('None'),
                      ),
                      for (final agg in MetricAggregation.values)
                        DropdownMenuItem<MetricAggregation?>(
                          value: agg,
                          child: Text(agg.label),
                        ),
                    ],
                    onChanged: _saving
                        ? null
                        : (v) => setState(() => _aggregation = v),
                  ),
                ),
              ],
            ),
            if (_errorText != null) ...[
              SizedBox(height: tokens.spaceMd),
              Text(
                _errorText!,
                style: tokens.caption.copyWith(color: tokens.accent),
              ),
            ],
            SizedBox(height: tokens.spaceXl),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _saving
                      ? null
                      : () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                SizedBox(width: tokens.spaceSm),
                FilledButton(
                  onPressed: _saving ? null : () => unawaited(_save()),
                  child: Text(
                    _isEditing ? 'Save Log Type' : 'Create Log Type',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldDefinitionDialog extends StatefulWidget {
  const _FieldDefinitionDialog({
    this.existing,
    required this.lockKeyAndType,
    required this.blockedKeys,
    required this.persistedSubKeys,
    required this.allowRepeatableGroup,
  });

  final LogFieldDefinition? existing;
  final bool lockKeyAndType;
  final Set<String> blockedKeys;
  final Set<String> persistedSubKeys;
  final bool allowRepeatableGroup;

  static Future<LogFieldDefinition?> show(
    BuildContext context, {
    LogFieldDefinition? existing,
    required bool lockKeyAndType,
    required Set<String> blockedKeys,
    required Set<String> persistedSubKeys,
    required bool allowRepeatableGroup,
  }) {
    return showDialog<LogFieldDefinition>(
      context: context,
      builder: (context) => _FieldDefinitionDialog(
        existing: existing,
        lockKeyAndType: lockKeyAndType,
        blockedKeys: blockedKeys,
        persistedSubKeys: persistedSubKeys,
        allowRepeatableGroup: allowRepeatableGroup,
      ),
    );
  }

  @override
  State<_FieldDefinitionDialog> createState() => _FieldDefinitionDialogState();
}

class _FieldDefinitionDialogState extends State<_FieldDefinitionDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _labelController;
  late final TextEditingController _keyController;
  late final TextEditingController _unitController;
  late final TextEditingController _unitsCsvController;
  late final TextEditingController _minController;
  late final TextEditingController _maxController;
  late final TextEditingController _stepController;
  late final TextEditingController _optionsCsvController;

  late LogFieldType _type;
  late bool _required;
  late bool _allowCustomOption;
  late List<LogFieldDefinition> _subFields;
  bool _keyManuallyEdited = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final f = widget.existing;
    _labelController = TextEditingController(text: f?.label ?? '');
    _keyController = TextEditingController(text: f?.key ?? '');
    _unitController = TextEditingController(text: f?.unit ?? '');
    _unitsCsvController =
        TextEditingController(text: (f?.units ?? const <String>[]).join(', '));
    _minController = TextEditingController(
      text: f?.min == null
          ? (f?.type == LogFieldType.rating ? '1' : '')
          : '${f!.min}',
    );
    _maxController = TextEditingController(
      text: f?.max == null
          ? (f?.type == LogFieldType.rating ? '5' : '')
          : '${f!.max}',
    );
    _stepController = TextEditingController(
      text: f?.step == null ? '' : '${f!.step}',
    );
    _optionsCsvController =
        TextEditingController(text: (f?.options ?? const <String>[]).join(', '));
    _type = f?.type ?? LogFieldType.number;
    _required = f?.required ?? false;
    _allowCustomOption = f?.allowCustomOption ?? false;
    _subFields = List<LogFieldDefinition>.from(f?.subFields ?? const []);
    _labelController.addListener(_syncAutoKey);
  }

  void _syncAutoKey() {
    if (widget.lockKeyAndType || _keyManuallyEdited) {
      return;
    }
    if (_labelController.text.trim().isEmpty) {
      _keyController.text = '';
      return;
    }
    _keyController.text = normalizeFieldKey(_labelController.text);
  }

  @override
  void dispose() {
    _labelController.removeListener(_syncAutoKey);
    _labelController.dispose();
    _keyController.dispose();
    _unitController.dispose();
    _unitsCsvController.dispose();
    _minController.dispose();
    _maxController.dispose();
    _stepController.dispose();
    _optionsCsvController.dispose();
    super.dispose();
  }

  List<String> _splitCsv(String raw) {
    final seen = <String>{};
    final out = <String>[];
    for (final piece in raw.split(',')) {
      final trimmed = piece.trim();
      if (trimmed.isNotEmpty && seen.add(trimmed)) {
        out.add(trimmed);
      }
    }
    return out;
  }

  Future<void> _addOrEditSubField({LogFieldDefinition? existing}) async {
    final locked =
        existing != null && widget.persistedSubKeys.contains(existing.key);
    final blocked = {
      for (final s in _subFields)
        if (existing == null || s.key != existing.key) s.key,
    };
    final result = await _FieldDefinitionDialog.show(
      context,
      existing: existing,
      lockKeyAndType: locked,
      blockedKeys: blocked,
      persistedSubKeys: const <String>{},
      allowRepeatableGroup: false,
    );
    if (result == null || !mounted) {
      return;
    }
    setState(() {
      if (existing == null) {
        _subFields = <LogFieldDefinition>[..._subFields, result];
      } else {
        _subFields = [
          for (final s in _subFields) s.key == existing.key ? result : s,
        ];
      }
    });
  }

  void _confirm() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final key = _keyController.text.trim().toLowerCase();
    if (widget.blockedKeys.contains(key)) {
      setState(() => _errorText = 'Field key "$key" is already used.');
      return;
    }

    double? parseOpt(TextEditingController c) {
      final t = c.text.trim();
      return t.isEmpty ? null : double.tryParse(t);
    }

    final unit = _unitController.text.trim();
    final units = _splitCsv(_unitsCsvController.text);
    final options = _splitCsv(_optionsCsvController.text);

    final field = LogFieldDefinition(
      key: key,
      label: _labelController.text.trim(),
      type: _type,
      required: _required,
      unit: unit.isEmpty ? null : unit,
      units: _type == LogFieldType.unitNumber && units.isNotEmpty ? units : null,
      min: parseOpt(_minController),
      max: parseOpt(_maxController),
      step: parseOpt(_stepController),
      options: (_type == LogFieldType.select ||
              _type == LogFieldType.multiSelect)
          ? options
          : null,
      allowCustomOption: (_type == LogFieldType.select ||
              _type == LogFieldType.multiSelect)
          ? _allowCustomOption
          : false,
      deprecated: widget.existing?.deprecated ?? false,
      subFields: _type == LogFieldType.repeatableGroup ? _subFields : null,
    );

    final error = field.validate(isSubField: !widget.allowRepeatableGroup);
    if (error != null) {
      setState(() => _errorText = error);
      return;
    }
    Navigator.of(context).pop(field);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final allowedTypes = widget.allowRepeatableGroup
        ? LogFieldType.values
        : LogFieldType.values
            .where((t) => t != LogFieldType.repeatableGroup)
            .toList(growable: false);

    final showNumericBounds = _type == LogFieldType.number ||
        _type == LogFieldType.durationMin ||
        _type == LogFieldType.unitNumber ||
        _type == LogFieldType.rating;

    return AlertDialog(
      title: Text(widget.existing == null ? 'Add Field' : 'Edit Field'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _labelController,
                decoration: const InputDecoration(
                  labelText: 'Label',
                  hintText: 'e.g. Distance',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              SizedBox(height: tokens.spaceSm),
              TextFormField(
                controller: _keyController,
                enabled: !widget.lockKeyAndType,
                onChanged: (_) => _keyManuallyEdited = true,
                decoration: InputDecoration(
                  labelText: 'Field key (snake_case)',
                  helperText: widget.lockKeyAndType
                      ? 'Key and type stay locked for historical safety.'
                      : null,
                ),
                validator: (v) {
                  final trimmed = v?.trim().toLowerCase() ?? '';
                  if (!kLogIdentifierPattern.hasMatch(trimmed)) {
                    return 'Use lowercase snake_case.';
                  }
                  return null;
                },
              ),
              SizedBox(height: tokens.spaceSm),
              DropdownButtonFormField<LogFieldType>(
                key: ValueKey<String>('field_type_${_type.dbValue}'),
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Type'),
                items: [
                  for (final t in allowedTypes)
                    DropdownMenuItem<LogFieldType>(
                      value: t,
                      child: Text(t.label),
                    ),
                ],
                onChanged: widget.lockKeyAndType
                    ? null
                    : (next) {
                        if (next == null) {
                          return;
                        }
                        setState(() {
                          _type = next;
                          if (next == LogFieldType.rating) {
                            if (_minController.text.trim().isEmpty) {
                              _minController.text = '1';
                            }
                            if (_maxController.text.trim().isEmpty) {
                              _maxController.text = '5';
                            }
                          }
                        });
                      },
              ),
              if (_type == LogFieldType.number ||
                  _type == LogFieldType.durationMin ||
                  _type == LogFieldType.unitNumber) ...[
                SizedBox(height: tokens.spaceSm),
                TextFormField(
                  controller: _unitController,
                  decoration: const InputDecoration(
                    labelText: 'Default unit (optional)',
                    hintText: 'e.g. hrs, km, lb',
                  ),
                ),
              ],
              if (_type == LogFieldType.unitNumber) ...[
                SizedBox(height: tokens.spaceSm),
                TextFormField(
                  controller: _unitsCsvController,
                  decoration: const InputDecoration(
                    labelText: 'Selectable units (comma-separated)',
                    hintText: 'e.g. lb, kg',
                  ),
                ),
              ],
              if (showNumericBounds) ...[
                SizedBox(height: tokens.spaceSm),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _minController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: const InputDecoration(labelText: 'Min'),
                      ),
                    ),
                    SizedBox(width: tokens.spaceSm),
                    Expanded(
                      child: TextFormField(
                        controller: _maxController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: const InputDecoration(labelText: 'Max'),
                      ),
                    ),
                    SizedBox(width: tokens.spaceSm),
                    Expanded(
                      child: TextFormField(
                        controller: _stepController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(labelText: 'Step'),
                      ),
                    ),
                  ],
                ),
              ],
              if (_type == LogFieldType.select ||
                  _type == LogFieldType.multiSelect) ...[
                SizedBox(height: tokens.spaceSm),
                TextFormField(
                  controller: _optionsCsvController,
                  decoration: const InputDecoration(
                    labelText: 'Options (comma-separated)',
                    hintText: 'e.g. Low, Medium, High',
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Allow custom option', style: tokens.body),
                  value: _allowCustomOption,
                  onChanged: (v) => setState(() => _allowCustomOption = v),
                ),
              ],
              if (_type == LogFieldType.repeatableGroup) ...[
                SizedBox(height: tokens.spaceSm),
                Row(
                  children: [
                    Expanded(
                      child: Text('Sub-fields', style: tokens.label),
                    ),
                    TextButton.icon(
                      onPressed: () => unawaited(_addOrEditSubField()),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add'),
                    ),
                  ],
                ),
                for (final sub in _subFields)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(sub.label, style: tokens.body),
                    subtitle: Text('${sub.key} · ${sub.type.label}', style: tokens.caption),
                    onTap: () => unawaited(_addOrEditSubField(existing: sub)),
                    trailing: widget.persistedSubKeys.contains(sub.key)
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close, size: 16),
                            onPressed: () => setState(
                              () => _subFields.removeWhere((s) => s.key == sub.key),
                            ),
                          ),
                  ),
              ],
              SizedBox(height: tokens.spaceSm),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Required', style: tokens.body),
                value: _required,
                onChanged: (v) => setState(() => _required = v),
              ),
              if (_errorText != null) ...[
                SizedBox(height: tokens.spaceXs),
                Text(
                  _errorText!,
                  style: tokens.caption.copyWith(color: tokens.accent),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _confirm,
          child: Text(widget.existing == null ? 'Add Field' : 'Save Field'),
        ),
      ],
    );
  }
}
