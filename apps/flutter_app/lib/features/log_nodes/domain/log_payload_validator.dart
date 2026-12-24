import 'package:meta/meta.dart';

import '../../../core/time/logical_date.dart';
import 'log_schema_models.dart';

final RegExp _timeOfDayPattern = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$');

/// Normalized payload and per-field validation errors produced by
/// [validateAndNormalizePayload].
@immutable
class LogPayloadValidationResult {
  const LogPayloadValidationResult({
    required this.normalizedPayload,
    required this.fieldErrors,
  });

  final Map<String, Object?> normalizedPayload;
  final Map<String, String> fieldErrors;

  bool get isValid => fieldErrors.isEmpty;
}

/// Validates and normalizes [rawPayload] against [definition] across all 12
/// canonical field types while preserving unknown/deprecated keys already
/// present on historical entries.
LogPayloadValidationResult validateAndNormalizePayload(
  LogSchemaDefinition definition,
  Map<String, Object?> rawPayload,
) {
  final normalized = <String, Object?>{};
  final errors = <String, String>{};
  final knownKeys = <String>{};

  for (final field in definition.fields) {
    knownKeys.add(field.key);
    if (field.deprecated) {
      if (rawPayload.containsKey(field.key) && rawPayload[field.key] != null) {
        normalized[field.key] = rawPayload[field.key];
      }
      continue;
    }

    final rawValue = rawPayload[field.key];
    _validateField(
      field: field,
      rawValue: rawValue,
      errorKey: field.key,
      normalizedOut: normalized,
      errorsOut: errors,
    );
  }

  // Preserve historical/unknown keys untouched so older records never lose data.
  for (final entry in rawPayload.entries) {
    if (!knownKeys.contains(entry.key) && entry.value != null) {
      normalized[entry.key] = entry.value;
    }
  }

  return LogPayloadValidationResult(
    normalizedPayload: normalized,
    fieldErrors: errors,
  );
}

void _validateField({
  required LogFieldDefinition field,
  required Object? rawValue,
  required String errorKey,
  required Map<String, Object?> normalizedOut,
  required Map<String, String> errorsOut,
}) {
  switch (field.type) {
    case LogFieldType.number:
    case LogFieldType.durationMin:
      final parsed = _tryParseFiniteDouble(rawValue);
      if (_isEffectivelyEmpty(rawValue)) {
        if (field.required) {
          errorsOut[errorKey] = '${field.label} is required.';
        }
        return;
      }
      if (parsed == null) {
        errorsOut[errorKey] = '${field.label} must be a valid number.';
        return;
      }
      if (field.min != null && parsed < field.min!) {
        errorsOut[errorKey] =
            '${field.label} must be at least ${_fmt(field.min!)}.';
        return;
      }
      if (field.max != null && parsed > field.max!) {
        errorsOut[errorKey] =
            '${field.label} must be at most ${_fmt(field.max!)}.';
        return;
      }
      normalizedOut[field.key] = _jsonNumber(parsed);

    case LogFieldType.unitNumber:
      if (_isEffectivelyEmpty(rawValue)) {
        if (field.required) {
          errorsOut[errorKey] = '${field.label} is required.';
        }
        return;
      }
      final fallbackUnit = field.unit ??
          ((field.units != null && field.units!.isNotEmpty)
              ? field.units!.first
              : '');
      double? value;
      String? unit;
      if (rawValue is Map) {
        final rawNum = rawValue['value'];
        if (_isEffectivelyEmpty(rawNum)) {
          if (field.required) {
            errorsOut[errorKey] = '${field.label} is required.';
          }
          return;
        }
        value = _tryParseFiniteDouble(rawNum);
        final rawUnit = rawValue['unit'];
        unit = rawUnit is String ? rawUnit.trim() : fallbackUnit;
      } else {
        value = _tryParseFiniteDouble(rawValue);
        unit = fallbackUnit;
      }
      if (value == null) {
        errorsOut[errorKey] = '${field.label} must be a valid number.';
        return;
      }
      if (unit.isEmpty) {
        errorsOut[errorKey] = '${field.label} requires a unit.';
        return;
      }
      if (field.min != null && value < field.min!) {
        errorsOut[errorKey] =
            '${field.label} must be at least ${_fmt(field.min!)}.';
        return;
      }
      if (field.max != null && value > field.max!) {
        errorsOut[errorKey] =
            '${field.label} must be at most ${_fmt(field.max!)}.';
        return;
      }
      normalizedOut[field.key] = <String, Object?>{
        'value': _jsonNumber(value),
        'unit': unit,
      };

    case LogFieldType.rating:
      if (_isEffectivelyEmpty(rawValue)) {
        if (field.required) {
          errorsOut[errorKey] = '${field.label} is required.';
        }
        return;
      }
      final parsed = _tryParseFiniteDouble(rawValue);
      if (parsed == null) {
        errorsOut[errorKey] = '${field.label} must be a valid rating.';
        return;
      }
      final minVal = field.min ?? 1;
      final maxVal = field.max ?? 5;
      if (parsed < minVal || parsed > maxVal) {
        errorsOut[errorKey] =
            '${field.label} must be between ${_fmt(minVal)} and ${_fmt(maxVal)}.';
        return;
      }
      normalizedOut[field.key] = _jsonNumber(parsed);

    case LogFieldType.text:
    case LogFieldType.longText:
      if (rawValue == null) {
        if (field.required) {
          errorsOut[errorKey] = '${field.label} is required.';
        }
        return;
      }
      if (rawValue is! String) {
        errorsOut[errorKey] = '${field.label} must be text.';
        return;
      }
      final trimmed = rawValue.trim();
      if (trimmed.isEmpty) {
        if (field.required) {
          errorsOut[errorKey] = '${field.label} is required.';
        }
        return;
      }
      normalizedOut[field.key] = trimmed;

    case LogFieldType.boolean:
      if (rawValue == null) {
        if (field.required) {
          errorsOut[errorKey] = '${field.label} is required.';
        }
        return;
      }
      if (rawValue is! bool) {
        errorsOut[errorKey] = '${field.label} must be true or false.';
        return;
      }
      normalizedOut[field.key] = rawValue;

    case LogFieldType.select:
      if (_isEffectivelyEmpty(rawValue)) {
        if (field.required) {
          errorsOut[errorKey] = '${field.label} is required.';
        }
        return;
      }
      if (rawValue is! String) {
        errorsOut[errorKey] = '${field.label} must be a text option.';
        return;
      }
      final trimmed = rawValue.trim();
      final options = field.options ?? const <String>[];
      if (!field.allowCustomOption && !options.contains(trimmed)) {
        errorsOut[errorKey] =
            '"$trimmed" is not a valid option for ${field.label}.';
        return;
      }
      normalizedOut[field.key] = trimmed;

    case LogFieldType.multiSelect:
      if (rawValue == null) {
        if (field.required) {
          errorsOut[errorKey] = 'Select at least one value for ${field.label}.';
        }
        return;
      }
      if (rawValue is! List) {
        errorsOut[errorKey] = '${field.label} must be a list of options.';
        return;
      }
      final allowed = field.options ?? const <String>[];
      final deduped = <String>[];
      final seen = <String>{};
      for (final item in rawValue) {
        if (item is! String) {
          errorsOut[errorKey] = '${field.label} entries must be text.';
          return;
        }
        final trimmed = item.trim();
        if (trimmed.isEmpty) {
          continue;
        }
        if (!field.allowCustomOption && !allowed.contains(trimmed)) {
          errorsOut[errorKey] =
              '"$trimmed" is not a valid option for ${field.label}.';
          return;
        }
        if (seen.add(trimmed)) {
          deduped.add(trimmed);
        }
      }
      if (deduped.isEmpty) {
        if (field.required) {
          errorsOut[errorKey] = 'Select at least one value for ${field.label}.';
        }
        return;
      }
      normalizedOut[field.key] = deduped;

    case LogFieldType.timeOfDay:
      if (_isEffectivelyEmpty(rawValue)) {
        if (field.required) {
          errorsOut[errorKey] = '${field.label} is required.';
        }
        return;
      }
      if (rawValue is! String || !_timeOfDayPattern.hasMatch(rawValue.trim())) {
        errorsOut[errorKey] = '${field.label} must use HH:MM (24-hour) format.';
        return;
      }
      normalizedOut[field.key] = rawValue.trim();

    case LogFieldType.date:
      if (_isEffectivelyEmpty(rawValue)) {
        if (field.required) {
          errorsOut[errorKey] = '${field.label} is required.';
        }
        return;
      }
      if (rawValue is! String) {
        errorsOut[errorKey] = '${field.label} must use YYYY-MM-DD format.';
        return;
      }
      final parsedDate = LogicalDate.tryParse(rawValue.trim());
      if (parsedDate == null) {
        errorsOut[errorKey] = '${field.label} must be a valid YYYY-MM-DD date.';
        return;
      }
      normalizedOut[field.key] = parsedDate.toIsoString();

    case LogFieldType.repeatableGroup:
      if (rawValue == null) {
        if (field.required) {
          errorsOut[errorKey] = 'Add at least one entry for ${field.label}.';
        }
        return;
      }
      if (rawValue is! List) {
        errorsOut[errorKey] = '${field.label} must be a list of rows.';
        return;
      }
      final subFields = field.subFields ?? const <LogFieldDefinition>[];
      final normalizedRows = <Map<String, Object?>>[];
      for (var rowIndex = 0; rowIndex < rawValue.length; rowIndex++) {
        final rawRow = rawValue[rowIndex];
        if (rawRow is! Map) {
          errorsOut['$errorKey[$rowIndex]'] =
              'Row ${rowIndex + 1} must be an object.';
          continue;
        }
        final rowMap = <String, Object?>{};
        for (final entry in rawRow.entries) {
          if (entry.key is String) {
            rowMap[entry.key as String] = entry.value;
          }
        }
        if (_isRowCompletelyEmpty(rowMap, subFields)) {
          continue;
        }
        final rowNormalized = <String, Object?>{};
        for (final sub in subFields) {
          if (sub.deprecated) {
            if (rowMap.containsKey(sub.key) && rowMap[sub.key] != null) {
              rowNormalized[sub.key] = rowMap[sub.key];
            }
            continue;
          }
          _validateField(
            field: sub,
            rawValue: rowMap[sub.key],
            errorKey: '$errorKey[$rowIndex].${sub.key}',
            normalizedOut: rowNormalized,
            errorsOut: errorsOut,
          );
        }
        // Preserve unknown sub-keys inside historical rows.
        final knownSubKeys = subFields.map((s) => s.key).toSet();
        for (final entry in rowMap.entries) {
          if (!knownSubKeys.contains(entry.key) && entry.value != null) {
            rowNormalized[entry.key] = entry.value;
          }
        }
        normalizedRows.add(rowNormalized);
      }

      if (normalizedRows.isEmpty) {
        if (field.required) {
          errorsOut[errorKey] = 'Add at least one entry for ${field.label}.';
        }
        return;
      }
      normalizedOut[field.key] = normalizedRows;
  }
}

bool _isEffectivelyEmpty(Object? value) {
  if (value == null) {
    return true;
  }
  if (value is String) {
    return value.trim().isEmpty;
  }
  if (value is Map && value.containsKey('value')) {
    return _isEffectivelyEmpty(value['value']);
  }
  return false;
}

bool _isRowCompletelyEmpty(
  Map<String, Object?> row,
  List<LogFieldDefinition> subFields,
) {
  if (row.isEmpty) {
    return true;
  }
  for (final sub in subFields) {
    final val = row[sub.key];
    if (val == null) {
      continue;
    }
    if (val is String && val.trim().isEmpty) {
      continue;
    }
    if (val is List && val.isEmpty) {
      continue;
    }
    if (val is Map && _isEffectivelyEmpty(val['value'])) {
      continue;
    }
    return false;
  }
  return true;
}

double? _tryParseFiniteDouble(Object? raw) {
  if (raw is num) {
    final d = raw.toDouble();
    return d.isFinite ? d : null;
  }
  if (raw is String) {
    final parsed = double.tryParse(raw.trim());
    if (parsed != null && parsed.isFinite) {
      return parsed;
    }
  }
  return null;
}

Object _jsonNumber(double value) {
  final rounded = value.roundToDouble();
  return (value - rounded).abs() < 1e-9 ? rounded.toInt() : value;
}

String _fmt(double value) {
  final rounded = value.roundToDouble();
  return (value - rounded).abs() < 1e-9
      ? rounded.toInt().toString()
      : value.toString();
}
