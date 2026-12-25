import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/lifeos_tokens.dart';
import '../../../../core/time/logical_date.dart';
import '../../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../../log_nodes/application/log_node_repository.dart';
import '../../../log_nodes/domain/log_schema_models.dart';
import '../../domain/table_engine.dart';

/// Modal dialog for inline-editing a single fixed or scalar schema field cell.
/// Catches [LogPayloadValidationException] and surfaces inline errors without
/// dismissing the dialog.
class InlineCellEditorDialog extends StatefulWidget {
  const InlineCellEditorDialog({
    super.key,
    required this.column,
    required this.initialValue,
    required this.today,
    required this.onCommit,
    this.isAppointment = false,
  });

  final TableColumnDef column;
  final Object? initialValue;
  final LogicalDate today;
  final bool isAppointment;
  final Future<void> Function(Object? value) onCommit;

  static Future<bool?> show(
    BuildContext context, {
    required TableColumnDef column,
    required Object? initialValue,
    required LogicalDate today,
    required Future<void> Function(Object? value) onCommit,
    bool isAppointment = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => InlineCellEditorDialog(
        column: column,
        initialValue: initialValue,
        today: today,
        onCommit: onCommit,
        isAppointment: isAppointment,
      ),
    );
  }

  @override
  State<InlineCellEditorDialog> createState() => _InlineCellEditorDialogState();
}

class _InlineCellEditorDialogState extends State<InlineCellEditorDialog> {
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _customOptionController = TextEditingController();

  bool _saving = false;
  String? _error;

  String? _selectedUnit;
  bool _boolValue = false;
  String? _selectedOption;
  Set<String> _multiValues = <String>{};
  LogNodeStatus _statusValue = LogNodeStatus.logged;

  LogFieldDefinition? get _field => widget.column.fieldDef;

  @override
  void initState() {
    super.initState();
    final raw = widget.initialValue;
    if (widget.column.key == kColStatus) {
      _statusValue = raw is LogNodeStatus
          ? raw
          : LogNodeStatus.fromDb(raw?.toString() ?? 'logged');
    } else if (widget.column.key == kColPrivate) {
      _boolValue = raw is bool ? raw : false;
    } else if (_field?.type == LogFieldType.boolean) {
      _boolValue = raw is bool ? raw : false;
    } else if (_field?.type == LogFieldType.unitNumber) {
      final units = _field?.units;
      _selectedUnit = _field?.unit ??
          ((units != null && units.isNotEmpty) ? units.first : '');
      if (raw is Map) {
        _textController.text = raw['value']?.toString() ?? '';
        final u = raw['unit'];
        if (u is String && u.trim().isNotEmpty) {
          _selectedUnit = u.trim();
        }
      } else if (raw != null) {
        _textController.text = raw.toString();
      }
    } else if (_field?.type == LogFieldType.select) {
      if (raw is String && raw.trim().isNotEmpty) {
        _selectedOption = raw.trim();
      }
    } else if (_field?.type == LogFieldType.multiSelect) {
      if (raw is List) {
        _multiValues = raw.whereType<String>().map((s) => s.trim()).where((s) => s.isNotEmpty).toSet();
      }
    } else if (raw != null) {
      _textController.text = raw.toString();
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _customOptionController.dispose();
    super.dispose();
  }

  Object? _buildValue() {
    final key = widget.column.key;
    if (key == kColStatus) {
      return _statusValue;
    }
    if (key == kColPrivate || _field?.type == LogFieldType.boolean) {
      return _boolValue;
    }
    if (key == kColTitle || key == kColNotes) {
      return _textController.text.trim();
    }
    if (key == kColLogicalDate) {
      return _textController.text.trim();
    }
    final field = _field;
    if (field == null) {
      return _textController.text.trim();
    }
    switch (field.type) {
      case LogFieldType.number:
      case LogFieldType.durationMin:
      case LogFieldType.rating:
        final raw = _textController.text.trim();
        return raw.isEmpty ? null : raw;
      case LogFieldType.unitNumber:
        final raw = _textController.text.trim();
        if (raw.isEmpty) return null;
        return <String, Object?>{
          'value': raw,
          'unit': _selectedUnit ?? field.unit ?? '',
        };
      case LogFieldType.select:
        final custom = _customOptionController.text.trim();
        if (custom.isNotEmpty) return custom;
        return _selectedOption;
      case LogFieldType.multiSelect:
        return _multiValues.toList(growable: false);
      case LogFieldType.boolean:
        return _boolValue;
      case LogFieldType.text:
      case LogFieldType.longText:
      case LogFieldType.timeOfDay:
      case LogFieldType.date:
        final raw = _textController.text.trim();
        return raw.isEmpty ? null : raw;
      case LogFieldType.repeatableGroup:
        return widget.initialValue;
    }
  }

  Future<void> _submit({bool clearValue = false}) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onCommit(clearValue ? null : _buildValue());
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on LogPayloadValidationException catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = e.toString();
        });
      }
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = e.toString();
        });
      }
    }
  }

  Future<void> _pickDate() async {
    final picked = await pickAtlasLogicalDate(
      context,
      initialIsoDate: _textController.text.trim().isEmpty
          ? null
          : _textController.text.trim(),
      today: widget.today,
    );
    if (picked != null && mounted) {
      setState(() => _textController.text = picked);
    }
  }

  Future<void> _pickTime() async {
    final current = _textController.text.trim();
    var initial = const TimeOfDay(hour: 8, minute: 0);
    final parts = current.split(':');
    if (parts.length == 2) {
      final h = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      if (h != null && m != null && h >= 0 && h < 24 && m >= 0 && m < 60) {
        initial = TimeOfDay(hour: h, minute: m);
      }
    }
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null && mounted) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      setState(() => _textController.text = '$hh:$mm');
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final field = _field;
    final canClear = !widget.column.isFixed &&
        field != null &&
        !field.required &&
        field.type != LogFieldType.boolean;

    return AlertDialog(
      title: Text('Edit ${widget.column.label}'),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildEditorBody(tokens),
              if (_error != null) ...[
                SizedBox(height: tokens.spaceSm),
                Text(
                  _error!,
                  style: tokens.caption.copyWith(color: tokens.accent),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        if (canClear)
          TextButton(
            onPressed: _saving ? null : () => _submit(clearValue: true),
            child: const Text('Clear'),
          ),
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : () => _submit(),
          child: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save'),
        ),
      ],
    );
  }

  Widget _buildEditorBody(LifeOsTokens tokens) {
    final key = widget.column.key;
    if (key == kColStatus) {
      final statuses = widget.isAppointment
          ? const <LogNodeStatus>[
              LogNodeStatus.scheduled,
              LogNodeStatus.completed,
              LogNodeStatus.canceled,
              LogNodeStatus.logged,
            ]
          : LogNodeStatus.values;
      return Wrap(
        spacing: tokens.spaceXs,
        runSpacing: tokens.spaceXs,
        children: [
          for (final status in statuses)
            ChoiceChip(
              label: Text(status.label),
              selected: _statusValue == status,
              onSelected: (_) => setState(() => _statusValue = status),
            ),
        ],
      );
    }

    if (key == kColPrivate || _field?.type == LogFieldType.boolean) {
      return SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(widget.column.label, style: tokens.body),
        value: _boolValue,
        onChanged: (v) => setState(() => _boolValue = v),
      );
    }

    if (key == kColLogicalDate || _field?.type == LogFieldType.date) {
      return TextField(
        controller: _textController,
        decoration: InputDecoration(
          labelText: 'YYYY-MM-DD',
          suffixIcon: IconButton(
            tooltip: 'Pick date',
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today_outlined),
          ),
        ),
      );
    }

    if (key == kColNotes || _field?.type == LogFieldType.longText) {
      return TextField(
        controller: _textController,
        maxLines: 4,
        decoration: InputDecoration(labelText: widget.column.label),
      );
    }

    final field = _field;
    if (field == null) {
      return TextField(
        controller: _textController,
        decoration: InputDecoration(labelText: widget.column.label),
      );
    }

    switch (field.type) {
      case LogFieldType.number:
      case LogFieldType.durationMin:
      case LogFieldType.rating:
        final hint = <String>[
          if (field.min != null) 'min ${field.min}',
          if (field.max != null) 'max ${field.max}',
          if (field.unit != null && field.unit!.isNotEmpty) field.unit!,
        ].join(' · ');
        return TextField(
          controller: _textController,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          autofocus: true,
          decoration: InputDecoration(
            labelText: field.label,
            helperText: hint.isEmpty ? null : hint,
          ),
        );

      case LogFieldType.unitNumber:
        final unitChoices = (field.units != null && field.units!.isNotEmpty)
            ? field.units!
            : (field.unit != null && field.unit!.isNotEmpty
                ? <String>[field.unit!]
                : const <String>['unit']);
        if (_selectedUnit == null || !unitChoices.contains(_selectedUnit)) {
          _selectedUnit = unitChoices.first;
        }
        return Row(
          children: [
            Expanded(
              child: TextField(
                controller: _textController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                autofocus: true,
                decoration: InputDecoration(labelText: field.label),
              ),
            ),
            SizedBox(width: tokens.spaceSm),
            SizedBox(
              width: 96,
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _selectedUnit,
                decoration: const InputDecoration(labelText: 'Unit'),
                items: [
                  for (final u in unitChoices)
                    DropdownMenuItem<String>(
                      value: u,
                      child: Text(
                        u,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (v) => setState(() => _selectedUnit = v),
              ),
            ),
          ],
        );

      case LogFieldType.select:
        final options = field.options ?? const <String>[];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: tokens.spaceXs,
              runSpacing: tokens.spaceXs,
              children: [
                for (final opt in options)
                  ChoiceChip(
                    label: Text(opt),
                    selected: _selectedOption == opt &&
                        _customOptionController.text.trim().isEmpty,
                    onSelected: (_) => setState(() {
                      _selectedOption = opt;
                      _customOptionController.clear();
                    }),
                  ),
              ],
            ),
            if (field.allowCustomOption || options.isEmpty) ...[
              SizedBox(height: tokens.spaceSm),
              TextField(
                controller: _customOptionController,
                decoration: const InputDecoration(
                  labelText: 'Custom value',
                ),
              ),
            ],
          ],
        );

      case LogFieldType.multiSelect:
        final options = <String>{
          ...(field.options ?? const <String>[]),
          ..._multiValues,
        }.toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: tokens.spaceXs,
              runSpacing: tokens.spaceXs,
              children: [
                for (final opt in options)
                  FilterChip(
                    label: Text(opt),
                    selected: _multiValues.contains(opt),
                    onSelected: (selected) => setState(() {
                      if (selected) {
                        _multiValues.add(opt);
                      } else {
                        _multiValues.remove(opt);
                      }
                    }),
                  ),
              ],
            ),
            if (field.allowCustomOption || options.isEmpty) ...[
              SizedBox(height: tokens.spaceSm),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customOptionController,
                      decoration: const InputDecoration(labelText: 'Add tag'),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Add tag',
                    onPressed: () {
                      final trimmed = _customOptionController.text.trim();
                      if (trimmed.isNotEmpty) {
                        setState(() {
                          _multiValues.add(trimmed);
                          _customOptionController.clear();
                        });
                      }
                    },
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ],
          ],
        );

      case LogFieldType.timeOfDay:
        return TextField(
          controller: _textController,
          decoration: InputDecoration(
            labelText: 'HH:MM (24-hour)',
            suffixIcon: IconButton(
              tooltip: 'Pick time',
              onPressed: _pickTime,
              icon: const Icon(Icons.schedule_outlined),
            ),
          ),
        );

      case LogFieldType.text:
      case LogFieldType.longText:
      case LogFieldType.date:
      case LogFieldType.boolean:
      case LogFieldType.repeatableGroup:
        return TextField(
          controller: _textController,
          autofocus: true,
          decoration: InputDecoration(labelText: field.label),
        );
    }
  }
}
