import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/lifeos_tokens.dart';
import '../../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../../log_nodes/domain/log_schema_models.dart';
import '../../domain/saved_view_models.dart';

/// Bottom sheet configuring a dynamic single-field predicate for Data Tables.
class TableFieldFilterSheet extends StatefulWidget {
  const TableFieldFilterSheet({
    super.key,
    required this.fields,
    this.initialFilter,
  });

  final List<LogFieldDefinition> fields;
  final TableFieldFilter? initialFilter;

  static Future<TableFieldFilter?> show(
    BuildContext context, {
    required List<LogFieldDefinition> fields,
    TableFieldFilter? initialFilter,
  }) {
    return showModalBottomSheet<TableFieldFilter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => TableFieldFilterSheet(
        fields: fields,
        initialFilter: initialFilter,
      ),
    );
  }

  @override
  State<TableFieldFilterSheet> createState() => _TableFieldFilterSheetState();
}

class _TableFieldFilterSheetState extends State<TableFieldFilterSheet> {
  late String _fieldKey;
  late TableFilterOperator _operator;
  late final TextEditingController _valueController;

  LogFieldDefinition get _selectedField {
    for (final f in widget.fields) {
      if (f.key == _fieldKey) return f;
    }
    return widget.fields.first;
  }

  @override
  void initState() {
    super.initState();
    final initial = widget.initialFilter;
    _fieldKey = initial != null &&
            widget.fields.any((f) => f.key == initial.fieldKey)
        ? initial.fieldKey
        : widget.fields.first.key;
    _operator = initial?.operator ?? _defaultOperatorFor(_selectedField.type);
    _valueController = TextEditingController(text: initial?.value ?? '');
  }

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  TableFilterOperator _defaultOperatorFor(LogFieldType type) {
    return switch (type) {
      LogFieldType.boolean => TableFilterOperator.isTrue,
      LogFieldType.number ||
      LogFieldType.unitNumber ||
      LogFieldType.durationMin ||
      LogFieldType.rating =>
        TableFilterOperator.gte,
      LogFieldType.select => TableFilterOperator.equals,
      _ => TableFilterOperator.contains,
    };
  }

  List<TableFilterOperator> _operatorsFor(LogFieldType type) {
    if (type == LogFieldType.boolean) {
      return const <TableFilterOperator>[
        TableFilterOperator.isTrue,
        TableFilterOperator.isFalse,
      ];
    }
    if (type == LogFieldType.number ||
        type == LogFieldType.unitNumber ||
        type == LogFieldType.durationMin ||
        type == LogFieldType.rating) {
      return const <TableFilterOperator>[
        TableFilterOperator.gte,
        TableFilterOperator.lte,
        TableFilterOperator.equals,
      ];
    }
    return const <TableFilterOperator>[
      TableFilterOperator.contains,
      TableFilterOperator.equals,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final field = _selectedField;
    final ops = _operatorsFor(field.type);
    if (!ops.contains(_operator)) {
      _operator = ops.first;
    }
    final selectOptions = field.options ?? const <String>[];

    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.spaceLg,
        tokens.spaceMd,
        tokens.spaceLg,
        tokens.spaceXl + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AtlasSheetHandle(),
          SizedBox(height: tokens.spaceLg),
          Text('Filter by Field', style: tokens.sectionTitle),
          SizedBox(height: tokens.spaceMd),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _fieldKey,
            decoration: const InputDecoration(labelText: 'Field'),
            items: [
              for (final f in widget.fields)
                DropdownMenuItem<String>(
                  value: f.key,
                  child: Text(
                    f.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (nextKey) {
              if (nextKey == null) return;
              setState(() {
                _fieldKey = nextKey;
                _operator = _defaultOperatorFor(_selectedField.type);
              });
            },
          ),
          SizedBox(height: tokens.spaceMd),
          Wrap(
            spacing: tokens.spaceXs,
            runSpacing: tokens.spaceXs,
            children: [
              for (final op in ops)
                ChoiceChip(
                  label: Text(op.label),
                  selected: _operator == op,
                  onSelected: (_) => setState(() => _operator = op),
                ),
            ],
          ),
          if (_operator.requiresValue) ...[
            SizedBox(height: tokens.spaceMd),
            if (field.type == LogFieldType.select && selectOptions.isNotEmpty) ...[
              Wrap(
                spacing: tokens.spaceXs,
                runSpacing: tokens.spaceXs,
                children: [
                  for (final opt in selectOptions)
                    ChoiceChip(
                      label: Text(opt),
                      selected: _valueController.text == opt,
                      onSelected: (_) => setState(() {
                        _valueController.text = opt;
                      }),
                    ),
                ],
              ),
              SizedBox(height: tokens.spaceSm),
            ],
            TextField(
              controller: _valueController,
              decoration: InputDecoration(
                labelText: 'Value',
                hintText: field.unit != null ? 'e.g. 10 (${field.unit})' : null,
              ),
            ),
          ],
          SizedBox(height: tokens.spaceLg),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(null),
                child: const Text('Cancel'),
              ),
              SizedBox(width: tokens.spaceSm),
              FilledButton(
                onPressed: () {
                  Navigator.of(context).pop(
                    TableFieldFilter(
                      fieldKey: _fieldKey,
                      operator: _operator,
                      value: _operator.requiresValue
                          ? _valueController.text.trim()
                          : '',
                    ),
                  );
                },
                child: const Text('Apply'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
