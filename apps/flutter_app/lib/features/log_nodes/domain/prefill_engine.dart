import 'package:meta/meta.dart';

import '../../../core/db/app_database.dart';
import 'log_schema_models.dart';
import 'log_summary_formatter.dart';

/// Ghost prefill payload built from the latest entry for a schema opted into
/// `prefill_last_values`.
@immutable
class PrefillDraftResult {
  const PrefillDraftResult({
    required this.payload,
    required this.prefilledKeys,
    required this.sourceLogicalDate,
    required this.sourceNodeId,
  });

  final Map<String, Object?> payload;
  final Set<String> prefilledKeys;
  final String sourceLogicalDate;
  final String sourceNodeId;
}

/// Deep-copies compatible non-deprecated values from [previousNode] against
/// [currentDefinition] so users can log repeat sessions in seconds.
PrefillDraftResult? buildRepeatLastPrefill({
  required LogSchemaDefinition currentDefinition,
  required LogNode previousNode,
}) {
  if (previousNode.encryptedPayload != null) {
    return null;
  }
  final decoded = decodeLogPayloadJson(previousNode.payloadJson);
  if (decoded.isEmpty) {
    return null;
  }

  final draft = <String, Object?>{};
  final keys = <String>{};

  for (final field in currentDefinition.activeFields) {
    final raw = decoded[field.key];
    if (raw == null) {
      continue;
    }
    final copied = _copyCompatibleValue(field, raw);
    if (copied != null) {
      draft[field.key] = copied;
      keys.add(field.key);
    }
  }

  if (draft.isEmpty) {
    return null;
  }

  return PrefillDraftResult(
    payload: draft,
    prefilledKeys: keys,
    sourceLogicalDate: previousNode.logicalDate,
    sourceNodeId: previousNode.id,
  );
}

/// Extracts distinct recent values for text sub-fields inside repeatable groups
/// (keyed by `'${groupKey}.${subKey}'`) for fast autocomplete suggestion chips.
Map<String, List<String>> extractRepeatableSuggestions({
  required LogSchemaDefinition definition,
  required List<String> recentPayloadJsons,
  int maxPerField = 12,
}) {
  final seenByField = <String, Set<String>>{};
  final orderedByField = <String, List<String>>{};

  final groups = definition.activeFields
      .where((f) => f.type == LogFieldType.repeatableGroup && f.subFields != null)
      .toList(growable: false);
  if (groups.isEmpty || recentPayloadJsons.isEmpty) {
    return const <String, List<String>>{};
  }

  for (final jsonStr in recentPayloadJsons) {
    final payload = decodeLogPayloadJson(jsonStr);
    if (payload.isEmpty) {
      continue;
    }
    for (final group in groups) {
      final rawRows = payload[group.key];
      if (rawRows is! List) {
        continue;
      }
      for (final rawRow in rawRows) {
        if (rawRow is! Map) {
          continue;
        }
        for (final sub in group.subFields!) {
          if (sub.deprecated || sub.type != LogFieldType.text) {
            continue;
          }
          final val = rawRow[sub.key];
          if (val is! String) {
            continue;
          }
          final trimmed = val.trim();
          if (trimmed.isEmpty) {
            continue;
          }
          final suggestionKey = '${group.key}.${sub.key}';
          final list = orderedByField.putIfAbsent(suggestionKey, () => <String>[]);
          if (list.length >= maxPerField) {
            continue;
          }
          final seen = seenByField.putIfAbsent(suggestionKey, () => <String>{});
          if (seen.add(trimmed.toLowerCase())) {
            list.add(trimmed);
          }
        }
      }
    }
  }

  return orderedByField;
}

Object? _copyCompatibleValue(LogFieldDefinition field, Object? raw) {
  switch (field.type) {
    case LogFieldType.number:
    case LogFieldType.durationMin:
    case LogFieldType.rating:
      if (raw is num && raw.isFinite) {
        return raw;
      }
      return null;
    case LogFieldType.unitNumber:
      if (raw is Map) {
        final value = raw['value'];
        final unit = raw['unit'];
        if (value is num && value.isFinite) {
          return <String, Object?>{
            'value': value,
            'unit': unit is String && unit.trim().isNotEmpty
                ? unit.trim()
                : (field.unit ??
                    (field.units?.isNotEmpty == true ? field.units!.first : '')),
          };
        }
      }
      return null;
    case LogFieldType.text:
    case LogFieldType.longText:
    case LogFieldType.select:
    case LogFieldType.timeOfDay:
    case LogFieldType.date:
      return raw is String && raw.trim().isNotEmpty ? raw.trim() : null;
    case LogFieldType.boolean:
      return raw is bool ? raw : null;
    case LogFieldType.multiSelect:
      if (raw is List) {
        final items = raw
            .whereType<String>()
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(growable: false);
        return items.isEmpty ? null : List<String>.from(items);
      }
      return null;
    case LogFieldType.repeatableGroup:
      if (raw is! List || field.subFields == null) {
        return null;
      }
      final copiedRows = <Map<String, Object?>>[];
      for (final item in raw) {
        if (item is! Map) {
          continue;
        }
        final copiedRow = <String, Object?>{};
        for (final sub in field.subFields!) {
          if (sub.deprecated) {
            continue;
          }
          final subVal = _copyCompatibleValue(sub, item[sub.key]);
          if (subVal != null) {
            copiedRow[sub.key] = subVal;
          }
        }
        if (copiedRow.isNotEmpty) {
          copiedRows.add(copiedRow);
        }
      }
      return copiedRows.isEmpty ? null : copiedRows;
  }
}
