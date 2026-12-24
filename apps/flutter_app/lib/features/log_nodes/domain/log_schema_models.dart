import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:meta/meta.dart';

import '../../../core/db/app_database.dart';
import '../../atlas/domain/atlas_models.dart';

/// Shared identifier regex (`^[a-z][a-z0-9_]*$`) for slugs and field keys.
final RegExp kLogIdentifierPattern = RegExp(r'^[a-z][a-z0-9_]*$');

/// Lifecycle kind for a log schema or node (`log_schemas.node_kind`).
enum LogNodeKind {
  log('log', 'Log'),
  appointment('appointment', 'Appointment');

  const LogNodeKind(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static LogNodeKind fromDb(String raw) {
    return raw == 'appointment' ? LogNodeKind.appointment : LogNodeKind.log;
  }
}

/// Lifecycle status for a `log_nodes` row (`log_nodes.status`).
enum LogNodeStatus {
  logged('logged', 'Logged'),
  scheduled('scheduled', 'Scheduled'),
  completed('completed', 'Completed'),
  canceled('canceled', 'Canceled');

  const LogNodeStatus(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static LogNodeStatus fromDb(String raw) {
    return switch (raw) {
      'scheduled' => LogNodeStatus.scheduled,
      'completed' => LogNodeStatus.completed,
      'canceled' => LogNodeStatus.canceled,
      _ => LogNodeStatus.logged,
    };
  }
}

/// All 12 canonical field types from `log_schema_definition.schema.json`.
enum LogFieldType {
  number('number', 'Number', isNumericCompatible: true),
  unitNumber('unit_number', 'Unit Number', isNumericCompatible: true),
  text('text', 'Short Text'),
  longText('long_text', 'Long Text'),
  boolean('boolean', 'Yes / No', isNumericCompatible: true),
  rating('rating', 'Rating Scale', isNumericCompatible: true),
  select('select', 'Single Select'),
  multiSelect('multi_select', 'Multi Select'),
  durationMin('duration_min', 'Duration (min)', isNumericCompatible: true),
  timeOfDay('time_of_day', 'Time of Day'),
  date('date', 'Date'),
  repeatableGroup('repeatable_group', 'Repeatable Group');

  const LogFieldType(
    this.dbValue,
    this.label, {
    this.isNumericCompatible = false,
  });

  final String dbValue;
  final String label;
  final bool isNumericCompatible;

  static LogFieldType? tryFromDb(String raw) {
    for (final value in LogFieldType.values) {
      if (value.dbValue == raw) {
        return value;
      }
    }
    return null;
  }

  static LogFieldType fromDb(String raw) =>
      tryFromDb(raw) ?? LogFieldType.text;
}

/// Normalizes an arbitrary display string into a valid lowercase `snake_case`
/// schema slug matching `^[a-z][a-z0-9_]*$`.
String normalizeSchemaSlug(String raw) => _normalizeIdentifier(raw, 'schema');

/// Normalizes an arbitrary field label into a valid lowercase `snake_case`
/// field key matching `^[a-z][a-z0-9_]*$`.
String normalizeFieldKey(String raw) => _normalizeIdentifier(raw, 'field');

String _normalizeIdentifier(String raw, String fallback) {
  final lower = raw.trim().toLowerCase();
  final replaced = lower
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  if (replaced.isEmpty) {
    return fallback;
  }
  final prefixed = RegExp(r'^[a-z]').hasMatch(replaced)
      ? replaced
      : '${fallback}_$replaced';
  return kLogIdentifierPattern.hasMatch(prefixed) ? prefixed : fallback;
}

/// Canonical definition of one field (or repeatable sub-field) inside a
/// `log_schema_versions.definition_json` document.
@immutable
class LogFieldDefinition {
  const LogFieldDefinition({
    required this.key,
    required this.label,
    required this.type,
    this.required = false,
    this.unit,
    this.units,
    this.min,
    this.max,
    this.step,
    this.options,
    this.allowCustomOption = false,
    this.deprecated = false,
    this.subFields,
  });

  factory LogFieldDefinition.fromJson(
    Map<String, Object?> json, {
    bool isSubField = false,
  }) {
    const allowedKeys = <String>{
      'key',
      'label',
      'type',
      'required',
      'unit',
      'units',
      'min',
      'max',
      'step',
      'options',
      'allowCustomOption',
      'deprecated',
      'subFields',
    };
    for (final key in json.keys) {
      if (!allowedKeys.contains(key)) {
        throw FormatException('Unexpected field property: $key');
      }
    }

    final key = json['key'];
    final label = json['label'];
    final typeRaw = json['type'];
    if (key is! String || label is! String || typeRaw is! String) {
      throw const FormatException(
        'Field requires string key, label, and type.',
      );
    }
    final type = LogFieldType.tryFromDb(typeRaw);
    if (type == null) {
      throw FormatException('Unsupported field type: $typeRaw');
    }

    final requiredRaw = json['required'];
    if (requiredRaw != null && requiredRaw is! bool) {
      throw FormatException('Field "$key" required must be a boolean.');
    }
    final unitRaw = json['unit'];
    if (unitRaw != null && unitRaw is! String) {
      throw FormatException('Field "$key" unit must be a string.');
    }
    List<String>? units;
    if (json['units'] != null) {
      final rawUnits = json['units'];
      if (rawUnits is! List) {
        throw FormatException('Field "$key" units must be a list of strings.');
      }
      units = <String>[];
      for (final item in rawUnits) {
        if (item is! String || item.trim().isEmpty) {
          throw FormatException('Field "$key" units must contain non-empty strings.');
        }
        units.add(item);
      }
    }

    final minRaw = json['min'];
    if (minRaw != null && (minRaw is! num || !minRaw.isFinite)) {
      throw FormatException('Field "$key" min must be a finite number.');
    }
    final maxRaw = json['max'];
    if (maxRaw != null && (maxRaw is! num || !maxRaw.isFinite)) {
      throw FormatException('Field "$key" max must be a finite number.');
    }
    final stepRaw = json['step'];
    if (stepRaw != null && (stepRaw is! num || !stepRaw.isFinite)) {
      throw FormatException('Field "$key" step must be a finite number.');
    }

    List<String>? options;
    if (json['options'] != null) {
      final rawOptions = json['options'];
      if (rawOptions is! List) {
        throw FormatException('Field "$key" options must be a list of strings.');
      }
      options = <String>[];
      for (final item in rawOptions) {
        if (item is! String || item.trim().isEmpty) {
          throw FormatException(
            'Field "$key" options must contain non-empty strings.',
          );
        }
        options.add(item);
      }
    }

    final allowCustomRaw = json['allowCustomOption'];
    if (allowCustomRaw != null && allowCustomRaw is! bool) {
      throw FormatException('Field "$key" allowCustomOption must be a boolean.');
    }
    final deprecatedRaw = json['deprecated'];
    if (deprecatedRaw != null && deprecatedRaw is! bool) {
      throw FormatException('Field "$key" deprecated must be a boolean.');
    }

    List<LogFieldDefinition>? subFields;
    if (json['subFields'] != null) {
      final rawSubs = json['subFields'];
      if (rawSubs is! List) {
        throw FormatException('Field "$key" subFields must be a list.');
      }
      subFields = <LogFieldDefinition>[];
      for (final rawSub in rawSubs) {
        if (rawSub is! Map) {
          throw FormatException('Field "$key" subFields entries must be objects.');
        }
        final map = _castStringMap(rawSub);
        if (map == null) {
          throw FormatException('Field "$key" subField keys must be strings.');
        }
        subFields.add(LogFieldDefinition.fromJson(map, isSubField: true));
      }
    }

    final field = LogFieldDefinition(
      key: key,
      label: label,
      type: type,
      required: (requiredRaw as bool?) ?? false,
      unit: unitRaw as String?,
      units: units,
      min: (minRaw as num?)?.toDouble(),
      max: (maxRaw as num?)?.toDouble(),
      step: (stepRaw as num?)?.toDouble(),
      options: options,
      allowCustomOption: (allowCustomRaw as bool?) ?? false,
      deprecated: (deprecatedRaw as bool?) ?? false,
      subFields: subFields,
    );
    final error = field.validate(isSubField: isSubField);
    if (error != null) {
      throw FormatException(error);
    }
    return field;
  }

  final String key;
  final String label;
  final LogFieldType type;
  final bool required;
  final String? unit;
  final List<String>? units;
  final double? min;
  final double? max;
  final double? step;
  final List<String>? options;
  final bool allowCustomOption;
  final bool deprecated;
  final List<LogFieldDefinition>? subFields;

  String? validate({bool isSubField = false}) {
    if (!kLogIdentifierPattern.hasMatch(key)) {
      return 'Field key "$key" must be lowercase snake_case.';
    }
    if (label.trim().isEmpty) {
      return 'Field "$key" requires a non-empty label.';
    }
    if (step != null && (!step!.isFinite || step! <= 0)) {
      return 'Field "$key" step must be greater than 0.';
    }
    if (min != null && max != null && min! > max!) {
      return 'Field "$key" min cannot be greater than max.';
    }
    if (type == LogFieldType.rating) {
      if (min == null || max == null) {
        return 'Rating field "$key" requires min and max values.';
      }
      if (min! >= max!) {
        return 'Rating field "$key" min must be less than max.';
      }
    }
    if (type == LogFieldType.select || type == LogFieldType.multiSelect) {
      if (options == null) {
        return '${type.label} field "$key" requires an options list.';
      }
      if (options!.toSet().length != options!.length) {
        return '${type.label} field "$key" contains duplicate options.';
      }
    }
    if (units != null) {
      if (units!.isEmpty) {
        return 'Field "$key" units cannot be empty when specified.';
      }
      if (units!.toSet().length != units!.length) {
        return 'Field "$key" contains duplicate units.';
      }
    }
    if (type == LogFieldType.repeatableGroup) {
      if (isSubField) {
        return 'Nested repeatable_group field "$key" is not supported.';
      }
      if (subFields == null || subFields!.isEmpty) {
        return 'Repeatable group "$key" requires at least one sub-field.';
      }
      final seen = <String>{};
      for (final sub in subFields!) {
        if (!seen.add(sub.key)) {
          return 'Repeatable group "$key" has duplicate sub-field key "${sub.key}".';
        }
        final subError = sub.validate(isSubField: true);
        if (subError != null) {
          return subError;
        }
      }
    }
    return null;
  }

  LogFieldDefinition copyWith({
    String? key,
    String? label,
    LogFieldType? type,
    bool? required,
    String? unit,
    bool clearUnit = false,
    List<String>? units,
    bool clearUnits = false,
    double? min,
    bool clearMin = false,
    double? max,
    bool clearMax = false,
    double? step,
    bool clearStep = false,
    List<String>? options,
    bool clearOptions = false,
    bool? allowCustomOption,
    bool? deprecated,
    List<LogFieldDefinition>? subFields,
    bool clearSubFields = false,
  }) {
    return LogFieldDefinition(
      key: key ?? this.key,
      label: label ?? this.label,
      type: type ?? this.type,
      required: required ?? this.required,
      unit: clearUnit ? null : (unit ?? this.unit),
      units: clearUnits ? null : (units ?? this.units),
      min: clearMin ? null : (min ?? this.min),
      max: clearMax ? null : (max ?? this.max),
      step: clearStep ? null : (step ?? this.step),
      options: clearOptions ? null : (options ?? this.options),
      allowCustomOption: allowCustomOption ?? this.allowCustomOption,
      deprecated: deprecated ?? this.deprecated,
      subFields: clearSubFields ? null : (subFields ?? this.subFields),
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'key': key,
      'label': label.trim(),
      'type': type.dbValue,
      if (required) 'required': true,
      if (unit != null && unit!.trim().isNotEmpty) 'unit': unit!.trim(),
      if (units != null && units!.isNotEmpty) 'units': units,
      if (min != null) 'min': _jsonNum(min!),
      if (max != null) 'max': _jsonNum(max!),
      if (step != null) 'step': _jsonNum(step!),
      if (type == LogFieldType.select || type == LogFieldType.multiSelect)
        'options': options ?? const <String>[],
      if (allowCustomOption) 'allowCustomOption': true,
      if (deprecated) 'deprecated': true,
      if (type == LogFieldType.repeatableGroup && subFields != null)
        'subFields': subFields!.map((s) => s.toJson()).toList(growable: false),
    };
  }

  static Object _jsonNum(double value) {
    final rounded = value.roundToDouble();
    return (value - rounded).abs() < 1e-9 ? rounded.toInt() : value;
  }

  @override
  bool operator ==(Object other) {
    const listEq = ListEquality<Object?>();
    return identical(this, other) ||
        other is LogFieldDefinition &&
            other.key == key &&
            other.label == label &&
            other.type == type &&
            other.required == required &&
            other.unit == unit &&
            listEq.equals(other.units, units) &&
            other.min == min &&
            other.max == max &&
            other.step == step &&
            listEq.equals(other.options, options) &&
            other.allowCustomOption == allowCustomOption &&
            other.deprecated == deprecated &&
            listEq.equals(other.subFields, subFields);
  }

  @override
  int get hashCode {
    const listEq = ListEquality<Object?>();
    return Object.hash(
      key,
      label,
      type,
      required,
      unit,
      units == null ? null : listEq.hash(units),
      min,
      max,
      step,
      options == null ? null : listEq.hash(options),
      allowCustomOption,
      deprecated,
      subFields == null ? null : listEq.hash(subFields),
    );
  }
}

/// Top-level versioned definition stored in `log_schema_versions.definition_json`.
@immutable
class LogSchemaDefinition {
  const LogSchemaDefinition({
    required this.fields,
    this.defaultChartMetric,
    this.aggregation,
    this.displaySummaryTemplate,
  });

  factory LogSchemaDefinition.fromJson(Map<String, Object?> json) {
    const allowedKeys = <String>{
      'fields',
      'defaultChartMetric',
      'aggregation',
      'displaySummaryTemplate',
    };
    for (final key in json.keys) {
      if (!allowedKeys.contains(key)) {
        throw FormatException('Unexpected schema definition property: $key');
      }
    }

    final rawFields = json['fields'];
    if (rawFields is! List || rawFields.isEmpty) {
      throw const FormatException('Schema definition requires non-empty fields.');
    }
    final fields = <LogFieldDefinition>[];
    for (final raw in rawFields) {
      if (raw is! Map) {
        throw const FormatException('Each field definition must be an object.');
      }
      final map = _castStringMap(raw);
      if (map == null) {
        throw const FormatException('Field keys must be strings.');
      }
      fields.add(LogFieldDefinition.fromJson(map));
    }

    final defaultChartMetric = json['defaultChartMetric'];
    if (defaultChartMetric != null && defaultChartMetric is! String) {
      throw const FormatException('defaultChartMetric must be a string.');
    }

    MetricAggregation? aggregation;
    final aggRaw = json['aggregation'];
    if (aggRaw != null) {
      if (aggRaw is! String) {
        throw const FormatException('aggregation must be a string.');
      }
      aggregation = MetricAggregation.tryFromDb(aggRaw);
      if (aggregation == null) {
        throw FormatException('Unsupported aggregation: $aggRaw');
      }
    }

    final template = json['displaySummaryTemplate'];
    if (template != null && (template is! String || template.trim().isEmpty)) {
      throw const FormatException(
        'displaySummaryTemplate must be a non-empty string.',
      );
    }

    final def = LogSchemaDefinition(
      fields: fields,
      defaultChartMetric: defaultChartMetric as String?,
      aggregation: aggregation,
      displaySummaryTemplate: template as String?,
    );
    final error = def.validate();
    if (error != null) {
      throw FormatException(error);
    }
    return def;
  }

  final List<LogFieldDefinition> fields;
  final String? defaultChartMetric;
  final MetricAggregation? aggregation;
  final String? displaySummaryTemplate;

  List<LogFieldDefinition> get activeFields =>
      fields.where((f) => !f.deprecated).toList(growable: false);

  List<LogFieldDefinition> get deprecatedFields =>
      fields.where((f) => f.deprecated).toList(growable: false);

  LogFieldDefinition? fieldByKey(String key) {
    for (final field in fields) {
      if (field.key == key) {
        return field;
      }
    }
    return null;
  }

  static LogSchemaDefinition? tryParseJson(String? rawJson) {
    if (rawJson == null || rawJson.trim().isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map) {
        return null;
      }
      final map = _castStringMap(decoded);
      if (map == null) {
        return null;
      }
      return LogSchemaDefinition.fromJson(map);
    } on FormatException {
      return null;
    }
  }

  String? validate() {
    if (fields.isEmpty) {
      return 'Add at least one field to this schema.';
    }
    final seenKeys = <String>{};
    for (final field in fields) {
      if (!seenKeys.add(field.key)) {
        return 'Duplicate field key "${field.key}".';
      }
      final fieldError = field.validate();
      if (fieldError != null) {
        return fieldError;
      }
    }
    if (defaultChartMetric != null &&
        defaultChartMetric!.trim().isNotEmpty &&
        !kLogIdentifierPattern.hasMatch(defaultChartMetric!.trim())) {
      return 'Default chart metric must be lowercase snake_case.';
    }
    return null;
  }

  LogSchemaDefinition copyWith({
    List<LogFieldDefinition>? fields,
    String? defaultChartMetric,
    bool clearDefaultChartMetric = false,
    MetricAggregation? aggregation,
    bool clearAggregation = false,
    String? displaySummaryTemplate,
    bool clearDisplaySummaryTemplate = false,
  }) {
    return LogSchemaDefinition(
      fields: fields ?? this.fields,
      defaultChartMetric: clearDefaultChartMetric
          ? null
          : (defaultChartMetric ?? this.defaultChartMetric),
      aggregation: clearAggregation ? null : (aggregation ?? this.aggregation),
      displaySummaryTemplate: clearDisplaySummaryTemplate
          ? null
          : (displaySummaryTemplate ?? this.displaySummaryTemplate),
    );
  }

  Map<String, Object?> toJson() {
    final trimmedMetric = defaultChartMetric?.trim();
    final trimmedTemplate = displaySummaryTemplate?.trim();
    return <String, Object?>{
      if (trimmedMetric != null && trimmedMetric.isNotEmpty)
        'defaultChartMetric': trimmedMetric,
      if (aggregation != null) 'aggregation': aggregation!.dbValue,
      if (trimmedTemplate != null && trimmedTemplate.isNotEmpty)
        'displaySummaryTemplate': trimmedTemplate,
      'fields': fields.map((f) => f.toJson()).toList(growable: false),
    };
  }

  String toJsonString() => jsonEncode(toJson());

  @override
  bool operator ==(Object other) {
    const listEq = ListEquality<LogFieldDefinition>();
    return identical(this, other) ||
        other is LogSchemaDefinition &&
            listEq.equals(other.fields, fields) &&
            other.defaultChartMetric == defaultChartMetric &&
            other.aggregation == aggregation &&
            other.displaySummaryTemplate == displaySummaryTemplate;
  }

  @override
  int get hashCode {
    const listEq = ListEquality<LogFieldDefinition>();
    return Object.hash(
      listEq.hash(fields),
      defaultChartMetric,
      aggregation,
      displaySummaryTemplate,
    );
  }
}

/// Combined schema metadata paired with its active version and full history.
@immutable
class LogSchemaBundle {
  const LogSchemaBundle({
    required this.schema,
    required this.currentVersion,
    required this.definition,
    this.versions = const <LogSchemaVersion>[],
  });

  final LogSchema schema;
  final LogSchemaVersion? currentVersion;
  final LogSchemaDefinition? definition;
  final List<LogSchemaVersion> versions;

  LogNodeKind get nodeKind => LogNodeKind.fromDb(schema.nodeKind);
  bool get isArchived => schema.archivedAtUtc != null;
}

/// Computed view model for displaying a [LogNode] row in feeds and Today.
@immutable
class LogNodeEntryView {
  const LogNodeEntryView({
    required this.node,
    required this.schema,
    required this.definition,
    required this.payload,
    required this.summaryText,
    this.links = const <EntityLink>[],
  });

  final LogNode node;
  final LogSchema? schema;
  final LogSchemaDefinition? definition;
  final Map<String, Object?> payload;
  final String summaryText;
  final List<EntityLink> links;

  LogNodeKind get nodeKind => LogNodeKind.fromDb(node.nodeKind);
  LogNodeStatus get status => LogNodeStatus.fromDb(node.status);
  bool get isEncrypted => node.encryptedPayload != null;

  String get displayTitle {
    final raw = node.title?.trim();
    if (raw != null && raw.isNotEmpty) {
      return raw;
    }
    return schema?.name ?? 'Log Entry';
  }
}

Map<String, Object?>? _castStringMap(Map<Object?, Object?> raw) {
  final result = <String, Object?>{};
  for (final entry in raw.entries) {
    final key = entry.key;
    if (key is! String) {
      return null;
    }
    result[key] = entry.value;
  }
  return result;
}
