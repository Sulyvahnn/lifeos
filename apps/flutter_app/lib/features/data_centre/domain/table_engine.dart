import 'package:meta/meta.dart';

import '../../../core/time/logical_date.dart';
import '../../atlas/domain/goal_progress_engine.dart';
import '../../log_nodes/domain/log_schema_models.dart';
import 'saved_view_models.dart';

const String kColLogicalDate = 'logical_date';
const String kColTitle = 'title';
const String kColStatus = 'status';
const String kColNotes = 'notes_md';
const String kColPrivate = 'is_private';

/// Column definition driving the virtualized per-schema Data Centre table.
@immutable
class TableColumnDef {
  const TableColumnDef({
    required this.key,
    required this.label,
    required this.width,
    this.fieldDef,
    this.isFixed = false,
    this.isEditableInline = true,
    this.isNumeric = false,
  });

  final String key;
  final String label;
  final double width;
  final LogFieldDefinition? fieldDef;
  final bool isFixed;
  final bool isEditableInline;
  final bool isNumeric;
}

/// View model pairing a [LogNodeEntryView] with its linked Atlas goal IDs.
@immutable
class TableRowModel {
  const TableRowModel({
    required this.entryView,
    this.linkedGoalIds = const <String>{},
  });

  final LogNodeEntryView entryView;
  final Set<String> linkedGoalIds;

  String get id => entryView.node.id;
  bool get isEncrypted => entryView.isEncrypted;
}

/// Summary statistics displayed in the Data Centre table footer.
@immutable
class TableMetricSummary {
  const TableMetricSummary({
    required this.fieldKey,
    required this.fieldLabel,
    this.unit,
    required this.count,
    required this.sum,
    required this.avg,
    required this.min,
    required this.max,
  });

  final String fieldKey;
  final String fieldLabel;
  final String? unit;
  final int count;
  final double sum;
  final double avg;
  final double min;
  final double max;

  String formatCompact() {
    final unitSuffix = (unit != null && unit!.isNotEmpty) ? ' $unit' : '';
    return '$fieldLabel · Avg ${formatMetricNumber(avg)}$unitSuffix · '
        'Sum ${formatMetricNumber(sum)}$unitSuffix ($count)';
  }
}

/// Builds the ordered table columns for [bundle]: Date, Title, Status, active
/// schema fields, Privacy, and Notes.
List<TableColumnDef> buildColumnsForSchema(LogSchemaBundle? bundle) {
  final columns = <TableColumnDef>[
    const TableColumnDef(
      key: kColLogicalDate,
      label: 'Date',
      width: 112,
      isFixed: true,
    ),
    const TableColumnDef(
      key: kColTitle,
      label: 'Title',
      width: 210,
      isFixed: true,
    ),
    const TableColumnDef(
      key: kColStatus,
      label: 'Status',
      width: 116,
      isFixed: true,
    ),
  ];

  final activeFields = bundle?.definition?.activeFields ?? const <LogFieldDefinition>[];
  for (final field in activeFields) {
    final isNumeric = field.type == LogFieldType.number ||
        field.type == LogFieldType.unitNumber ||
        field.type == LogFieldType.rating ||
        field.type == LogFieldType.durationMin;
    final width = switch (field.type) {
      LogFieldType.longText => 210.0,
      LogFieldType.repeatableGroup => 148.0,
      LogFieldType.multiSelect => 170.0,
      LogFieldType.boolean => 104.0,
      LogFieldType.rating => 102.0,
      LogFieldType.timeOfDay => 102.0,
      LogFieldType.date => 116.0,
      _ => 132.0,
    };
    columns.add(
      TableColumnDef(
        key: field.key,
        label: field.label,
        width: width,
        fieldDef: field,
        isFixed: false,
        isEditableInline: field.type != LogFieldType.repeatableGroup,
        isNumeric: isNumeric,
      ),
    );
  }

  columns.addAll(const <TableColumnDef>[
    TableColumnDef(
      key: kColPrivate,
      label: 'Private',
      width: 84,
      isFixed: true,
    ),
    TableColumnDef(
      key: kColNotes,
      label: 'Notes',
      width: 220,
      isFixed: true,
    ),
  ]);

  return columns;
}

/// Formats any cell value across all 12 canonical [LogFieldType]s cleanly.
String formatTableCellValue(
  LogFieldDefinition? field,
  Object? rawValue, {
  bool isEncrypted = false,
}) {
  if (isEncrypted) {
    return 'Encrypted';
  }
  if (rawValue == null) {
    return '—';
  }
  if (field?.type == LogFieldType.rating) {
    final numVal = _extractRawNumber(rawValue);
    if (numVal == null) {
      return '—';
    }
    final maxVal = field?.max;
    final numStr = formatMetricNumber(numVal);
    if (maxVal != null) {
      return '$numStr/${formatMetricNumber(maxVal)}';
    }
    return numStr;
  }
  if (field?.type == LogFieldType.boolean) {
    if (rawValue is bool) {
      return rawValue ? 'Yes' : 'No';
    }
    return '—';
  }
  if (rawValue is bool) {
    return rawValue ? 'Yes' : 'No';
  }
  if (rawValue is num) {
    if (!rawValue.isFinite) {
      return '—';
    }
    final formatted = formatMetricNumber(rawValue.toDouble());
    final unit = field?.unit?.trim();
    if (unit != null && unit.isNotEmpty) {
      return '$formatted $unit';
    }
    return formatted;
  }
  if (rawValue is Map) {
    final val = _extractRawNumber(rawValue['value']);
    if (val == null) {
      return '—';
    }
    final unitRaw = rawValue['unit'];
    final unit = (unitRaw is String && unitRaw.trim().isNotEmpty)
        ? unitRaw.trim()
        : (field?.unit?.trim() ?? '');
    final formatted = formatMetricNumber(val);
    return unit.isEmpty ? formatted : '$formatted $unit';
  }
  if (rawValue is List) {
    if (rawValue.isEmpty) {
      return '—';
    }
    if (rawValue.first is Map || field?.type == LogFieldType.repeatableGroup) {
      final count = rawValue.length;
      final label = field?.label.toLowerCase() ?? 'items';
      if (label == 'exercises') {
        return '$count ${count == 1 ? 'exercise' : 'exercises'}';
      }
      return '$count ${count == 1 ? 'item' : 'items'}';
    }
    final items = rawValue
        .whereType<String>()
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
    return items.isEmpty ? '—' : items.join(', ');
  }
  if (rawValue is String) {
    final trimmed = rawValue.trim();
    return trimmed.isEmpty ? '—' : trimmed;
  }
  return rawValue.toString();
}

/// Returns the formatted display string for a fixed or payload column on [row].
String formatTableRowColumn(TableRowModel row, TableColumnDef column) {
  final node = row.entryView.node;
  if (column.isFixed) {
    return switch (column.key) {
      kColLogicalDate => node.logicalDate,
      kColTitle => row.entryView.displayTitle,
      kColStatus => row.entryView.status.label,
      kColPrivate => node.isPrivate ? 'Yes' : 'No',
      kColNotes => row.isEncrypted
          ? 'Encrypted'
          : (node.notesMd.trim().isEmpty ? '—' : node.notesMd.trim()),
      _ => '—',
    };
  }
  return formatTableCellValue(
    column.fieldDef,
    row.entryView.payload[column.key],
    isEncrypted: row.isEncrypted,
  );
}

/// Filters and sorts [rows] according to [config] and [columns].
List<TableRowModel> filterAndSortTableRows({
  required List<TableRowModel> rows,
  required List<TableColumnDef> columns,
  required TableViewConfig config,
  required LogicalDate today,
}) {
  final bounds = config.dateRange.resolveBounds(
    today,
    customStartIso: config.customStartIso,
    customEndIso: config.customEndIso,
  );
  final startIso = bounds.startIso;
  final endIso = bounds.endIso;
  final statusFilter = config.statusFilter;
  final privacyFilter = config.privacyFilter;
  final fieldFilter = config.fieldFilter;
  final searchLower = config.searchQuery.trim().toLowerCase();

  final fieldColumnMap = <String, TableColumnDef>{
    for (final col in columns) col.key: col,
  };
  final filterCol = fieldFilter != null ? fieldColumnMap[fieldFilter.fieldKey] : null;

  final filtered = <TableRowModel>[];
  for (final row in rows) {
    final node = row.entryView.node;
    if (node.deletedAtUtc != null) {
      continue;
    }
    if (startIso != null && node.logicalDate.compareTo(startIso) < 0) {
      continue;
    }
    if (endIso != null && node.logicalDate.compareTo(endIso) > 0) {
      continue;
    }
    if (statusFilter != null &&
        statusFilter.isNotEmpty &&
        node.status != statusFilter) {
      continue;
    }
    if (privacyFilter == PrivacyFilter.publicOnly && node.isPrivate) {
      continue;
    }
    if (privacyFilter == PrivacyFilter.privateOnly && !node.isPrivate) {
      continue;
    }
    if (fieldFilter != null &&
        !_matchesFieldFilter(row, fieldFilter, filterCol?.fieldDef)) {
      continue;
    }
    if (searchLower.isNotEmpty &&
        !_matchesSearch(row, columns, searchLower)) {
      continue;
    }
    filtered.add(row);
  }

  final sortCol = fieldColumnMap[config.sortColumnKey];
  final ascending = config.sortAscending;
  filtered.sort((a, b) {
    final cmp = _compareRows(a, b, config.sortColumnKey, sortCol);
    if (cmp != 0) {
      return ascending ? cmp : -cmp;
    }
    // Deterministic tie-breaker: logical_date DESC, occurred_at_utc DESC, id DESC.
    final dateCmp = b.entryView.node.logicalDate.compareTo(
      a.entryView.node.logicalDate,
    );
    if (dateCmp != 0) {
      return dateCmp;
    }
    final tsCmp = b.entryView.node.occurredAtUtc.compareTo(
      a.entryView.node.occurredAtUtc,
    );
    if (tsCmp != 0) {
      return tsCmp;
    }
    return b.id.compareTo(a.id);
  });

  return filtered;
}

/// Computes summary stats across filtered non-encrypted rows for [bundle]'s
/// `defaultChartMetric` (falling back to the first numeric-compatible field).
TableMetricSummary? computeTableNumericSummary({
  required LogSchemaBundle? bundle,
  required List<TableRowModel> rows,
}) {
  final definition = bundle?.definition;
  if (definition == null) {
    return null;
  }

  LogFieldDefinition? targetField;
  final defaultKey = definition.defaultChartMetric;
  if (defaultKey != null) {
    final candidate = definition.fieldByKey(defaultKey);
    if (candidate != null &&
        !candidate.deprecated &&
        _isSummaryNumericType(candidate.type)) {
      targetField = candidate;
    }
  }
  if (targetField == null) {
    for (final field in definition.activeFields) {
      if (_isSummaryNumericType(field.type)) {
        targetField = field;
        break;
      }
    }
  }
  if (targetField == null) {
    return null;
  }

  var count = 0;
  var sum = 0.0;
  var minVal = double.infinity;
  var maxVal = double.negativeInfinity;
  String? inferredUnit = targetField.unit;

  for (final row in rows) {
    if (row.isEncrypted || row.entryView.node.status == 'canceled') {
      continue;
    }
    final raw = row.entryView.payload[targetField.key];
    final val = _extractRawNumber(raw);
    if (val == null) {
      continue;
    }
    if (inferredUnit == null && raw is Map && raw['unit'] is String) {
      final u = (raw['unit'] as String).trim();
      if (u.isNotEmpty) {
        inferredUnit = u;
      }
    }
    count += 1;
    sum += val;
    if (val < minVal) minVal = val;
    if (val > maxVal) maxVal = val;
  }

  if (count == 0) {
    return null;
  }

  return TableMetricSummary(
    fieldKey: targetField.key,
    fieldLabel: targetField.label,
    unit: inferredUnit,
    count: count,
    sum: sum,
    avg: sum / count,
    min: minVal,
    max: maxVal,
  );
}

/// Serializes [columns] and [rows] to RFC-4180 compliant CSV text.
String exportTableToCsv({
  required List<TableColumnDef> columns,
  required List<TableRowModel> rows,
}) {
  final buffer = StringBuffer();
  buffer.writeln(columns.map((c) => _escapeCsvCell(c.label)).join(','));
  for (final row in rows) {
    final cells = <String>[];
    for (final col in columns) {
      final text = formatTableRowColumn(row, col);
      cells.add(_escapeCsvCell(text == '—' ? '' : text));
    }
    buffer.writeln(cells.join(','));
  }
  return buffer.toString();
}

String _escapeCsvCell(String raw) {
  if (raw.contains(',') ||
      raw.contains('"') ||
      raw.contains('\n') ||
      raw.contains('\r')) {
    return '"${raw.replaceAll('"', '""')}"';
  }
  return raw;
}

bool _isSummaryNumericType(LogFieldType type) {
  return type == LogFieldType.number ||
      type == LogFieldType.unitNumber ||
      type == LogFieldType.durationMin ||
      type == LogFieldType.rating;
}

bool _matchesFieldFilter(
  TableRowModel row,
  TableFieldFilter filter,
  LogFieldDefinition? fieldDef,
) {
  if (row.isEncrypted) {
    return false;
  }
  final raw = row.entryView.payload[filter.fieldKey];
  final target = filter.value.trim();

  switch (filter.operator) {
    case TableFilterOperator.isTrue:
      return raw is bool && raw;
    case TableFilterOperator.isFalse:
      return raw is bool && !raw;
    case TableFilterOperator.gte:
      final numVal = _extractRawNumber(raw);
      final threshold = double.tryParse(target);
      if (numVal == null || threshold == null || !threshold.isFinite) {
        return false;
      }
      return numVal >= threshold;
    case TableFilterOperator.lte:
      final numVal = _extractRawNumber(raw);
      final threshold = double.tryParse(target);
      if (numVal == null || threshold == null || !threshold.isFinite) {
        return false;
      }
      return numVal <= threshold;
    case TableFilterOperator.equals:
      if (raw == null) {
        return false;
      }
      final numVal = _extractRawNumber(raw);
      final numTarget = double.tryParse(target);
      if (numVal != null && numTarget != null && numTarget.isFinite) {
        return (numVal - numTarget).abs() < 1e-9;
      }
      if (raw is bool) {
        final lower = target.toLowerCase();
        if (lower == 'true' || lower == 'yes') return raw;
        if (lower == 'false' || lower == 'no') return !raw;
      }
      final formatted = formatTableCellValue(fieldDef, raw).toLowerCase();
      return formatted == target.toLowerCase() ||
          raw.toString().trim().toLowerCase() == target.toLowerCase();
    case TableFilterOperator.contains:
      if (raw == null) {
        return false;
      }
      if (target.isEmpty) {
        return true;
      }
      final needle = target.toLowerCase();
      if (raw is List) {
        return raw.any((item) => item.toString().toLowerCase().contains(needle));
      }
      final formatted = formatTableCellValue(fieldDef, raw).toLowerCase();
      return formatted.contains(needle) ||
          raw.toString().toLowerCase().contains(needle);
  }
}

bool _matchesSearch(
  TableRowModel row,
  List<TableColumnDef> columns,
  String searchLower,
) {
  final node = row.entryView.node;
  if (node.logicalDate.toLowerCase().contains(searchLower)) {
    return true;
  }
  if (row.entryView.displayTitle.toLowerCase().contains(searchLower)) {
    return true;
  }
  if (!row.isEncrypted && node.notesMd.toLowerCase().contains(searchLower)) {
    return true;
  }
  if (row.isEncrypted) {
    return false;
  }
  for (final col in columns) {
    if (col.isFixed) {
      continue;
    }
    final raw = row.entryView.payload[col.key];
    if (raw == null) {
      continue;
    }
    if (formatTableCellValue(col.fieldDef, raw)
        .toLowerCase()
        .contains(searchLower)) {
      return true;
    }
  }
  return false;
}

int _compareRows(
  TableRowModel a,
  TableRowModel b,
  String sortKey,
  TableColumnDef? column,
) {
  if (sortKey == kColLogicalDate) {
    return a.entryView.node.logicalDate.compareTo(b.entryView.node.logicalDate);
  }
  if (sortKey == kColTitle) {
    return a.entryView.displayTitle
        .toLowerCase()
        .compareTo(b.entryView.displayTitle.toLowerCase());
  }
  if (sortKey == kColStatus) {
    return a.entryView.node.status.compareTo(b.entryView.node.status);
  }
  if (sortKey == kColPrivate) {
    return (a.entryView.node.isPrivate ? 1 : 0)
        .compareTo(b.entryView.node.isPrivate ? 1 : 0);
  }
  if (sortKey == kColNotes) {
    final aNotes = a.isEncrypted ? '' : a.entryView.node.notesMd.toLowerCase();
    final bNotes = b.isEncrypted ? '' : b.entryView.node.notesMd.toLowerCase();
    return aNotes.compareTo(bNotes);
  }

  final rawA = a.isEncrypted ? null : a.entryView.payload[sortKey];
  final rawB = b.isEncrypted ? null : b.entryView.payload[sortKey];
  if (rawA == null && rawB == null) {
    return 0;
  }
  if (rawA == null) {
    return -1;
  }
  if (rawB == null) {
    return 1;
  }

  final fieldType = column?.fieldDef?.type;
  if (column?.isNumeric == true ||
      fieldType == LogFieldType.number ||
      fieldType == LogFieldType.unitNumber ||
      fieldType == LogFieldType.rating ||
      fieldType == LogFieldType.durationMin) {
    final numA = _extractRawNumber(rawA);
    final numB = _extractRawNumber(rawB);
    if (numA != null && numB != null) {
      return numA.compareTo(numB);
    }
    if (numA == null && numB == null) {
      return 0;
    }
    return numA == null ? -1 : 1;
  }
  if (fieldType == LogFieldType.boolean || rawA is bool || rawB is bool) {
    final boolA = rawA is bool ? (rawA ? 1 : 0) : -1;
    final boolB = rawB is bool ? (rawB ? 1 : 0) : -1;
    return boolA.compareTo(boolB);
  }
  if (fieldType == LogFieldType.repeatableGroup ||
      (rawA is List && rawB is List)) {
    final lenA = rawA is List ? rawA.length : 0;
    final lenB = rawB is List ? rawB.length : 0;
    return lenA.compareTo(lenB);
  }

  return formatTableCellValue(column?.fieldDef, rawA)
      .toLowerCase()
      .compareTo(formatTableCellValue(column?.fieldDef, rawB).toLowerCase());
}

double? _extractRawNumber(Object? raw) {
  if (raw is num) {
    final d = raw.toDouble();
    return d.isFinite ? d : null;
  }
  if (raw is Map) {
    return _extractRawNumber(raw['value']);
  }
  if (raw is String) {
    final parsed = double.tryParse(raw.trim());
    return (parsed != null && parsed.isFinite) ? parsed : null;
  }
  return null;
}
