import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../app/widgets/paper_card.dart';
import '../../../../core/theme/lifeos_tokens.dart';
import '../../../../core/time/logical_date.dart';
import '../../../atlas/domain/goal_progress_engine.dart';
import '../../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../domain/log_schema_models.dart';

/// Dynamic renderer supporting all 12 canonical [LogFieldType]s from
/// `log_schema_definition.schema.json`, strictly consuming [LifeOsTokens].
class DynamicLogFieldInput extends StatelessWidget {
  const DynamicLogFieldInput({
    super.key,
    required this.field,
    required this.value,
    required this.onChanged,
    required this.today,
    this.errorText,
    this.allErrors = const <String, String>{},
    this.suggestionsByKey = const <String, List<String>>{},
    this.enabled = true,
    this.fieldKeyPrefix = '',
  });

  final LogFieldDefinition field;
  final Object? value;
  final ValueChanged<Object?> onChanged;
  final LogicalDate today;
  final String? errorText;
  final Map<String, String> allErrors;
  final Map<String, List<String>> suggestionsByKey;
  final bool enabled;
  final String fieldKeyPrefix;

  String get _fullKey =>
      fieldKeyPrefix.isEmpty ? field.key : '$fieldKeyPrefix.${field.key}';

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final widgetBody = switch (field.type) {
      LogFieldType.number => _NumberFieldEditor(
          key: ValueKey<String>('field_num_$_fullKey'),
          field: field,
          value: value,
          onChanged: onChanged,
          enabled: enabled,
        ),
      LogFieldType.durationMin => _DurationMinFieldEditor(
          key: ValueKey<String>('field_dur_$_fullKey'),
          field: field,
          value: value,
          onChanged: onChanged,
          enabled: enabled,
        ),
      LogFieldType.unitNumber => _UnitNumberFieldEditor(
          key: ValueKey<String>('field_unit_$_fullKey'),
          field: field,
          value: value,
          onChanged: onChanged,
          enabled: enabled,
        ),
      LogFieldType.text => _TextFieldEditor(
          key: ValueKey<String>('field_txt_$_fullKey'),
          field: field,
          value: value,
          onChanged: onChanged,
          suggestions: suggestionsByKey[_fullKey] ??
              suggestionsByKey[field.key] ??
              const <String>[],
          enabled: enabled,
        ),
      LogFieldType.longText => _TextFieldEditor(
          key: ValueKey<String>('field_ltxt_$_fullKey'),
          field: field,
          value: value,
          onChanged: onChanged,
          multiline: true,
          suggestions: const <String>[],
          enabled: enabled,
        ),
      LogFieldType.boolean => SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            field.required ? '${field.label} *' : field.label,
            style: tokens.body,
          ),
          value: value is bool ? value as bool : false,
          onChanged: enabled ? (v) => onChanged(v) : null,
        ),
      LogFieldType.rating => _RatingFieldEditor(
          field: field,
          value: value,
          onChanged: onChanged,
          enabled: enabled,
        ),
      LogFieldType.select => _SelectFieldEditor(
          key: ValueKey<String>('field_sel_$_fullKey'),
          field: field,
          value: value,
          onChanged: onChanged,
          enabled: enabled,
        ),
      LogFieldType.multiSelect => _MultiSelectFieldEditor(
          key: ValueKey<String>('field_msel_$_fullKey'),
          field: field,
          value: value,
          onChanged: onChanged,
          enabled: enabled,
        ),
      LogFieldType.timeOfDay => _TimeOfDayFieldEditor(
          field: field,
          value: value,
          onChanged: onChanged,
          enabled: enabled,
        ),
      LogFieldType.date => _DateFieldEditor(
          field: field,
          value: value,
          onChanged: onChanged,
          today: today,
          enabled: enabled,
        ),
      LogFieldType.repeatableGroup => _RepeatableGroupFieldEditor(
          field: field,
          value: value,
          onChanged: onChanged,
          today: today,
          allErrors: allErrors,
          suggestionsByKey: suggestionsByKey,
          enabled: enabled,
        ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        widgetBody,
        if (errorText != null) ...[
          SizedBox(height: tokens.spaceXs),
          Text(
            errorText!,
            style: tokens.caption.copyWith(color: tokens.accent),
          ),
        ],
      ],
    );
  }
}

String _fieldDisplayLabel(LogFieldDefinition field) {
  final base = field.required ? '${field.label} *' : field.label;
  if (field.unit != null &&
      field.unit!.isNotEmpty &&
      field.type != LogFieldType.unitNumber) {
    return '$base (${field.unit})';
  }
  return base;
}

double? _toDouble(Object? raw) {
  if (raw is num && raw.isFinite) {
    return raw.toDouble();
  }
  if (raw is String) {
    final parsed = double.tryParse(raw.trim());
    if (parsed != null && parsed.isFinite) {
      return parsed;
    }
  }
  return null;
}

class _NumberFieldEditor extends StatefulWidget {
  const _NumberFieldEditor({
    super.key,
    required this.field,
    required this.value,
    required this.onChanged,
    required this.enabled,
  });

  final LogFieldDefinition field;
  final Object? value;
  final ValueChanged<Object?> onChanged;
  final bool enabled;

  @override
  State<_NumberFieldEditor> createState() => _NumberFieldEditorState();
}

class _NumberFieldEditorState extends State<_NumberFieldEditor> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _formatIncoming(widget.value));
  }

  @override
  void didUpdateWidget(covariant _NumberFieldEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    final incoming = _toDouble(widget.value);
    final current = _toDouble(_controller.text);
    if (incoming != current &&
        !(incoming == null && _controller.text.trim().isEmpty)) {
      final nextText = _formatIncoming(widget.value);
      _controller.value = TextEditingValue(
        text: nextText,
        selection: TextSelection.collapsed(offset: nextText.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatIncoming(Object? raw) {
    final d = _toDouble(raw);
    if (d != null) {
      return formatMetricNumber(d);
    }
    return raw is String ? raw : '';
  }

  void _stepBy(double delta) {
    final current = _toDouble(_controller.text) ?? widget.field.min ?? 0;
    var next = current + delta;
    if (widget.field.min != null && next < widget.field.min!) {
      next = widget.field.min!;
    }
    if (widget.field.max != null && next > widget.field.max!) {
      next = widget.field.max!;
    }
    final formatted = formatMetricNumber(next);
    _controller.text = formatted;
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final step = widget.field.step;

    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _controller,
            enabled: widget.enabled,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            decoration: InputDecoration(
              labelText: _fieldDisplayLabel(widget.field),
              suffixText: widget.field.unit,
            ),
            onChanged: (raw) {
              final trimmed = raw.trim();
              if (trimmed.isEmpty) {
                widget.onChanged(null);
                return;
              }
              final parsed = double.tryParse(trimmed);
              widget.onChanged(parsed ?? raw);
            },
          ),
        ),
        if (step != null && step > 0) ...[
          SizedBox(width: tokens.spaceXs),
          IconButton.outlined(
            tooltip: 'Decrease ${widget.field.label}',
            onPressed: widget.enabled ? () => _stepBy(-step) : null,
            icon: const Icon(Icons.remove, size: 18),
          ),
          IconButton.outlined(
            tooltip: 'Increase ${widget.field.label}',
            onPressed: widget.enabled ? () => _stepBy(step) : null,
            icon: const Icon(Icons.add, size: 18),
          ),
        ],
      ],
    );
  }
}

class _DurationMinFieldEditor extends StatefulWidget {
  const _DurationMinFieldEditor({
    super.key,
    required this.field,
    required this.value,
    required this.onChanged,
    required this.enabled,
  });

  final LogFieldDefinition field;
  final Object? value;
  final ValueChanged<Object?> onChanged;
  final bool enabled;

  @override
  State<_DurationMinFieldEditor> createState() =>
      _DurationMinFieldEditorState();
}

class _DurationMinFieldEditorState extends State<_DurationMinFieldEditor> {
  static const List<int> _presets = <int>[15, 30, 45, 60, 90];
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final d = _toDouble(widget.value);
    _controller = TextEditingController(
      text: d == null ? '' : formatMetricNumber(d),
    );
  }

  @override
  void didUpdateWidget(covariant _DurationMinFieldEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    final incoming = _toDouble(widget.value);
    final current = _toDouble(_controller.text);
    if (incoming != current &&
        !(incoming == null && _controller.text.trim().isEmpty)) {
      final next = incoming == null ? '' : formatMetricNumber(incoming);
      _controller.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final currentVal = _toDouble(widget.value);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _controller,
          enabled: widget.enabled,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: _fieldDisplayLabel(widget.field),
            suffixText: 'min',
          ),
          onChanged: (raw) {
            final trimmed = raw.trim();
            if (trimmed.isEmpty) {
              widget.onChanged(null);
              return;
            }
            widget.onChanged(double.tryParse(trimmed) ?? raw);
          },
        ),
        SizedBox(height: tokens.spaceSm),
        Wrap(
          spacing: tokens.spaceSm,
          runSpacing: tokens.spaceXs,
          children: [
            for (final preset in _presets)
              ChoiceChip(
                label: Text('${preset}m'),
                selected: currentVal != null &&
                    (currentVal - preset).abs() < 1e-6,
                onSelected: widget.enabled
                    ? (_) {
                        _controller.text = '$preset';
                        widget.onChanged(preset);
                      }
                    : null,
              ),
          ],
        ),
      ],
    );
  }
}

class _UnitNumberFieldEditor extends StatefulWidget {
  const _UnitNumberFieldEditor({
    super.key,
    required this.field,
    required this.value,
    required this.onChanged,
    required this.enabled,
  });

  final LogFieldDefinition field;
  final Object? value;
  final ValueChanged<Object?> onChanged;
  final bool enabled;

  @override
  State<_UnitNumberFieldEditor> createState() => _UnitNumberFieldEditorState();
}

class _UnitNumberFieldEditorState extends State<_UnitNumberFieldEditor> {
  late final TextEditingController _controller;
  late String _unit;

  List<String> get _availableUnits {
    if (widget.field.units != null && widget.field.units!.isNotEmpty) {
      return widget.field.units!;
    }
    if (widget.field.unit != null && widget.field.unit!.trim().isNotEmpty) {
      return <String>[widget.field.unit!.trim()];
    }
    return const <String>['lb', 'kg'];
  }

  @override
  void initState() {
    super.initState();
    final units = _availableUnits;
    if (widget.value is Map) {
      final map = widget.value as Map;
      final d = _toDouble(map['value']);
      _controller = TextEditingController(
        text: d == null ? '' : formatMetricNumber(d),
      );
      final rawUnit = map['unit'];
      _unit = rawUnit is String && rawUnit.trim().isNotEmpty
          ? rawUnit.trim()
          : units.first;
    } else {
      final d = _toDouble(widget.value);
      _controller = TextEditingController(
        text: d == null ? '' : formatMetricNumber(d),
      );
      _unit = units.first;
    }
  }

  @override
  void didUpdateWidget(covariant _UnitNumberFieldEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value is Map) {
      final map = widget.value as Map;
      final incoming = _toDouble(map['value']);
      final current = _toDouble(_controller.text);
      if (incoming != current &&
          !(incoming == null && _controller.text.trim().isEmpty)) {
        final next = incoming == null ? '' : formatMetricNumber(incoming);
        _controller.value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: next.length),
        );
      }
      final rawUnit = map['unit'];
      if (rawUnit is String && rawUnit.trim().isNotEmpty) {
        _unit = rawUnit.trim();
      }
    } else if (widget.value == null && _controller.text.isNotEmpty) {
      _controller.clear();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _emit(String rawText, String unit) {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) {
      widget.onChanged(null);
      return;
    }
    final parsed = double.tryParse(trimmed);
    widget.onChanged(<String, Object?>{
      'value': parsed ?? trimmed,
      'unit': unit,
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final units = _availableUnits;
    final selectedUnit = units.contains(_unit) ? _unit : units.first;

    return Row(
      children: [
        Expanded(
          flex: 2,
          child: TextFormField(
            controller: _controller,
            enabled: widget.enabled,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: _fieldDisplayLabel(widget.field),
            ),
            onChanged: (raw) => _emit(raw, selectedUnit),
          ),
        ),
        SizedBox(width: tokens.spaceSm),
        Expanded(
          child: DropdownButtonFormField<String>(
            key: ValueKey<String>('unit_${widget.field.key}_$selectedUnit'),
            initialValue: selectedUnit,
            decoration: const InputDecoration(labelText: 'Unit'),
            items: [
              for (final u in units)
                DropdownMenuItem<String>(value: u, child: Text(u)),
            ],
            onChanged: widget.enabled
                ? (next) {
                    if (next == null) {
                      return;
                    }
                    setState(() => _unit = next);
                    _emit(_controller.text, next);
                  }
                : null,
          ),
        ),
      ],
    );
  }
}

class _TextFieldEditor extends StatefulWidget {
  const _TextFieldEditor({
    super.key,
    required this.field,
    required this.value,
    required this.onChanged,
    required this.suggestions,
    required this.enabled,
    this.multiline = false,
  });

  final LogFieldDefinition field;
  final Object? value;
  final ValueChanged<Object?> onChanged;
  final List<String> suggestions;
  final bool enabled;
  final bool multiline;

  @override
  State<_TextFieldEditor> createState() => _TextFieldEditorState();
}

class _TextFieldEditorState extends State<_TextFieldEditor> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.value is String ? widget.value as String : '',
    );
  }

  @override
  void didUpdateWidget(covariant _TextFieldEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    final incoming = widget.value is String ? widget.value as String : '';
    if (incoming != _controller.text && incoming.isEmpty) {
      _controller.clear();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _controller,
          enabled: widget.enabled,
          minLines: widget.multiline ? 2 : 1,
          maxLines: widget.multiline ? 5 : 1,
          decoration: InputDecoration(
            labelText: _fieldDisplayLabel(widget.field),
          ),
          onChanged: (raw) =>
              widget.onChanged(raw.trim().isEmpty ? null : raw),
        ),
        if (widget.suggestions.isNotEmpty) ...[
          SizedBox(height: tokens.spaceXs),
          Wrap(
            spacing: tokens.spaceXs,
            runSpacing: tokens.spaceXs,
            children: [
              for (final suggestion in widget.suggestions.take(8))
                ActionChip(
                  label: Text(suggestion),
                  onPressed: widget.enabled
                      ? () {
                          _controller.value = TextEditingValue(
                            text: suggestion,
                            selection: TextSelection.collapsed(
                              offset: suggestion.length,
                            ),
                          );
                          widget.onChanged(suggestion);
                        }
                      : null,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _RatingFieldEditor extends StatelessWidget {
  const _RatingFieldEditor({
    required this.field,
    required this.value,
    required this.onChanged,
    required this.enabled,
  });

  final LogFieldDefinition field;
  final Object? value;
  final ValueChanged<Object?> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final minVal = field.min ?? 1;
    final maxVal = field.max ?? 5;
    final step = field.step ?? 1;
    final isIntegerScale = (step - 1).abs() < 1e-6 &&
        (minVal - minVal.roundToDouble()).abs() < 1e-6 &&
        (maxVal - maxVal.roundToDouble()).abs() < 1e-6 &&
        (maxVal - minVal) <= 10;
    final current = _toDouble(value);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(_fieldDisplayLabel(field), style: tokens.label),
            const Spacer(),
            if (current != null)
              AtlasBadge(
                label: '${formatMetricNumber(current)} / ${formatMetricNumber(maxVal)}',
                highlighted: true,
              ),
            if (current != null && enabled)
              TextButton(
                onPressed: () => onChanged(null),
                child: const Text('Clear'),
              ),
          ],
        ),
        SizedBox(height: tokens.spaceXs),
        if (isIntegerScale)
          Wrap(
            spacing: tokens.spaceSm,
            runSpacing: tokens.spaceXs,
            children: [
              for (var i = minVal.round(); i <= maxVal.round(); i++)
                ChoiceChip(
                  label: Text('$i'),
                  selected: current != null && (current - i).abs() < 1e-6,
                  onSelected: enabled ? (_) => onChanged(i) : null,
                ),
            ],
          )
        else
          Slider(
            value: (current ?? minVal).clamp(minVal, maxVal),
            min: minVal,
            max: maxVal,
            divisions: ((maxVal - minVal) / step).round().clamp(1, 40),
            label: formatMetricNumber((current ?? minVal).clamp(minVal, maxVal)),
            onChanged: enabled ? (v) => onChanged(v) : null,
          ),
      ],
    );
  }
}

class _SelectFieldEditor extends StatefulWidget {
  const _SelectFieldEditor({
    super.key,
    required this.field,
    required this.value,
    required this.onChanged,
    required this.enabled,
  });

  final LogFieldDefinition field;
  final Object? value;
  final ValueChanged<Object?> onChanged;
  final bool enabled;

  @override
  State<_SelectFieldEditor> createState() => _SelectFieldEditorState();
}

class _SelectFieldEditorState extends State<_SelectFieldEditor> {
  final TextEditingController _customController = TextEditingController();

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final selected = widget.value is String ? (widget.value as String).trim() : null;
    final baseOptions = widget.field.options ?? const <String>[];
    final allOptions = <String>[
      ...baseOptions,
      if (selected != null &&
          selected.isNotEmpty &&
          !baseOptions.contains(selected))
        selected,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_fieldDisplayLabel(widget.field), style: tokens.label),
        SizedBox(height: tokens.spaceSm),
        Wrap(
          spacing: tokens.spaceSm,
          runSpacing: tokens.spaceXs,
          children: [
            for (final option in allOptions)
              ChoiceChip(
                label: Text(option),
                selected: selected == option,
                onSelected: widget.enabled
                    ? (isSelected) => widget.onChanged(
                          isSelected ? option : (widget.field.required ? option : null),
                        )
                    : null,
              ),
          ],
        ),
        if (widget.field.allowCustomOption) ...[
          SizedBox(height: tokens.spaceSm),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _customController,
                  enabled: widget.enabled,
                  decoration: InputDecoration(
                    hintText: 'Custom ${widget.field.label.toLowerCase()}…',
                  ),
                ),
              ),
              SizedBox(width: tokens.spaceSm),
              OutlinedButton(
                onPressed: widget.enabled
                    ? () {
                        final text = _customController.text.trim();
                        if (text.isEmpty) {
                          return;
                        }
                        _customController.clear();
                        widget.onChanged(text);
                      }
                    : null,
                child: const Text('Use'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _MultiSelectFieldEditor extends StatefulWidget {
  const _MultiSelectFieldEditor({
    super.key,
    required this.field,
    required this.value,
    required this.onChanged,
    required this.enabled,
  });

  final LogFieldDefinition field;
  final Object? value;
  final ValueChanged<Object?> onChanged;
  final bool enabled;

  @override
  State<_MultiSelectFieldEditor> createState() =>
      _MultiSelectFieldEditorState();
}

class _MultiSelectFieldEditorState extends State<_MultiSelectFieldEditor> {
  final TextEditingController _customController = TextEditingController();

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  List<String> get _selectedList {
    if (widget.value is List) {
      return (widget.value as List)
          .whereType<String>()
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(growable: false);
    }
    return const <String>[];
  }

  void _toggle(String option, bool add) {
    final next = List<String>.from(_selectedList);
    if (add) {
      if (!next.contains(option)) {
        next.add(option);
      }
    } else {
      next.remove(option);
    }
    widget.onChanged(next.isEmpty ? null : next);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final selected = _selectedList;
    final baseOptions = widget.field.options ?? const <String>[];
    final displayOptions = <String>[
      ...baseOptions,
      for (final item in selected)
        if (!baseOptions.contains(item)) item,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_fieldDisplayLabel(widget.field), style: tokens.label),
        if (displayOptions.isNotEmpty) ...[
          SizedBox(height: tokens.spaceSm),
          Wrap(
            spacing: tokens.spaceSm,
            runSpacing: tokens.spaceXs,
            children: [
              for (final option in displayOptions)
                FilterChip(
                  label: Text(option),
                  selected: selected.contains(option),
                  onSelected:
                      widget.enabled ? (v) => _toggle(option, v) : null,
                ),
            ],
          ),
        ],
        if (widget.field.allowCustomOption) ...[
          SizedBox(height: tokens.spaceSm),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _customController,
                  enabled: widget.enabled,
                  decoration: InputDecoration(
                    hintText: 'Add ${widget.field.label.toLowerCase()}…',
                  ),
                ),
              ),
              SizedBox(width: tokens.spaceSm),
              OutlinedButton.icon(
                onPressed: widget.enabled
                    ? () {
                        final text = _customController.text.trim();
                        if (text.isEmpty) {
                          return;
                        }
                        _customController.clear();
                        _toggle(text, true);
                      }
                    : null,
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _TimeOfDayFieldEditor extends StatelessWidget {
  const _TimeOfDayFieldEditor({
    required this.field,
    required this.value,
    required this.onChanged,
    required this.enabled,
  });

  final LogFieldDefinition field;
  final Object? value;
  final ValueChanged<Object?> onChanged;
  final bool enabled;

  TimeOfDay _parseOrNow(String? raw) {
    if (raw != null && raw.contains(':')) {
      final parts = raw.split(':');
      if (parts.length == 2) {
        final h = int.tryParse(parts[0]);
        final m = int.tryParse(parts[1]);
        if (h != null && m != null && h >= 0 && h <= 23 && m >= 0 && m <= 59) {
          return TimeOfDay(hour: h, minute: m);
        }
      }
    }
    return const TimeOfDay(hour: 9, minute: 0);
  }

  Future<void> _pick(BuildContext context) async {
    final initial = _parseOrNow(value is String ? value as String : null);
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null) {
      return;
    }
    final formatted =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    onChanged(formatted);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final current = value is String && (value as String).trim().isNotEmpty
        ? (value as String).trim()
        : null;

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: enabled ? () => unawaited(_pick(context)) : null,
            icon: const Icon(Icons.schedule_outlined, size: 18),
            label: Text(
              current == null
                  ? _fieldDisplayLabel(field)
                  : '${field.label}: $current',
              style: current == null ? null : tokens.mono,
            ),
          ),
        ),
        if (current != null && enabled) ...[
          SizedBox(width: tokens.spaceXs),
          IconButton(
            tooltip: 'Clear ${field.label}',
            onPressed: () => onChanged(null),
            icon: Icon(Icons.close, color: tokens.inkSecondary),
          ),
        ],
      ],
    );
  }
}

class _DateFieldEditor extends StatelessWidget {
  const _DateFieldEditor({
    required this.field,
    required this.value,
    required this.onChanged,
    required this.today,
    required this.enabled,
  });

  final LogFieldDefinition field;
  final Object? value;
  final ValueChanged<Object?> onChanged;
  final LogicalDate today;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final current = value is String && (value as String).trim().isNotEmpty
        ? (value as String).trim()
        : null;

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: enabled
                ? () => unawaited(() async {
                      final picked = await pickAtlasLogicalDate(
                        context,
                        initialIsoDate: current,
                        today: today,
                      );
                      if (picked != null) {
                        onChanged(picked);
                      }
                    }())
                : null,
            icon: const Icon(Icons.event_outlined, size: 18),
            label: Text(
              current == null
                  ? _fieldDisplayLabel(field)
                  : '${field.label}: $current',
              style: current == null ? null : tokens.mono,
            ),
          ),
        ),
        if (current != null && enabled) ...[
          SizedBox(width: tokens.spaceXs),
          IconButton(
            tooltip: 'Clear ${field.label}',
            onPressed: () => onChanged(null),
            icon: Icon(Icons.close, color: tokens.inkSecondary),
          ),
        ],
      ],
    );
  }
}

class _RepeatableGroupFieldEditor extends StatelessWidget {
  const _RepeatableGroupFieldEditor({
    required this.field,
    required this.value,
    required this.onChanged,
    required this.today,
    required this.allErrors,
    required this.suggestionsByKey,
    required this.enabled,
  });

  final LogFieldDefinition field;
  final Object? value;
  final ValueChanged<Object?> onChanged;
  final LogicalDate today;
  final Map<String, String> allErrors;
  final Map<String, List<String>> suggestionsByKey;
  final bool enabled;

  List<Map<String, Object?>> get _rows {
    if (value is List) {
      return (value as List)
          .whereType<Map>()
          .map(
            (m) => <String, Object?>{
              for (final e in m.entries)
                if (e.key is String) e.key as String: e.value,
            },
          )
          .toList();
    }
    return <Map<String, Object?>>[];
  }

  void _emit(List<Map<String, Object?>> rows) {
    onChanged(rows.isEmpty ? null : rows);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final rows = _rows;
    final subFields = (field.subFields ?? const <LogFieldDefinition>[])
        .where((s) => !s.deprecated)
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(_fieldDisplayLabel(field), style: tokens.cardTitle),
            ),
            AtlasBadge(label: '${rows.length}'),
          ],
        ),
        SizedBox(height: tokens.spaceSm),
        if (rows.isEmpty)
          PaperCard(
            subtle: true,
            padding: EdgeInsets.all(tokens.spaceMd),
            child: Text(
              'No ${field.label.toLowerCase()} added yet.',
              style: tokens.caption,
            ),
          )
        else
          for (var rowIndex = 0; rowIndex < rows.length; rowIndex++) ...[
            PaperCard(
              subtle: true,
              padding: EdgeInsets.all(tokens.spaceMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('#${rowIndex + 1}', style: tokens.mono),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Duplicate row ${rowIndex + 1}',
                        onPressed: enabled
                            ? () {
                                final copy = Map<String, Object?>.from(
                                  rows[rowIndex],
                                );
                                final next = List<Map<String, Object?>>.from(rows)
                                  ..insert(rowIndex + 1, copy);
                                _emit(next);
                              }
                            : null,
                        icon: Icon(
                          Icons.copy_outlined,
                          size: 18,
                          color: tokens.inkSecondary,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove row ${rowIndex + 1}',
                        onPressed: enabled
                            ? () {
                                final next = List<Map<String, Object?>>.from(rows)
                                  ..removeAt(rowIndex);
                                _emit(next);
                              }
                            : null,
                        icon: Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: tokens.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: tokens.spaceXs),
                  for (var subIdx = 0; subIdx < subFields.length; subIdx++) ...[
                    DynamicLogFieldInput(
                      field: subFields[subIdx],
                      value: rows[rowIndex][subFields[subIdx].key],
                      today: today,
                      enabled: enabled,
                      fieldKeyPrefix: field.key,
                      suggestionsByKey: suggestionsByKey,
                      errorText: allErrors[
                          '${field.key}[$rowIndex].${subFields[subIdx].key}'],
                      onChanged: (nextVal) {
                        final nextRows = List<Map<String, Object?>>.from(rows);
                        final updatedRow =
                            Map<String, Object?>.from(nextRows[rowIndex]);
                        if (nextVal == null) {
                          updatedRow.remove(subFields[subIdx].key);
                        } else {
                          updatedRow[subFields[subIdx].key] = nextVal;
                        }
                        nextRows[rowIndex] = updatedRow;
                        _emit(nextRows);
                      },
                    ),
                    if (subIdx != subFields.length - 1)
                      SizedBox(height: tokens.spaceSm),
                  ],
                ],
              ),
            ),
            SizedBox(height: tokens.spaceSm),
          ],
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: enabled
                ? () {
                    final next = List<Map<String, Object?>>.from(rows)
                      ..add(<String, Object?>{});
                    _emit(next);
                  }
                : null,
            icon: const Icon(Icons.add, size: 18),
            label: Text('Add ${field.label} row'),
          ),
        ),
      ],
    );
  }
}
