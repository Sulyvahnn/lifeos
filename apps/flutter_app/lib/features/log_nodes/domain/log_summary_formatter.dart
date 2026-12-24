import 'dart:convert';

import '../../atlas/domain/goal_progress_engine.dart';
import 'log_schema_models.dart';

final RegExp _templateTokenPattern = RegExp(r'\{\{([a-z][a-z0-9_]*)\}\}');

/// Safely decodes a `log_nodes.payload_json` string into a map.
Map<String, Object?> decodeLogPayloadJson(String rawJson) {
  if (rawJson.trim().isEmpty) {
    return const <String, Object?>{};
  }
  try {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map) {
      return const <String, Object?>{};
    }
    final result = <String, Object?>{};
    for (final entry in decoded.entries) {
      if (entry.key is String) {
        result[entry.key as String] = entry.value;
      }
    }
    return result;
  } on FormatException {
    return const <String, Object?>{};
  }
}

/// Formats a compact single-line summary for a `LogNode` card by interpolating
/// `definition.displaySummaryTemplate` and stripping unresolved segments.
String formatLogNodeSummary({
  required LogSchemaDefinition? definition,
  required Map<String, Object?> payload,
  String? fallbackNotes,
}) {
  final template = definition?.displaySummaryTemplate?.trim();
  if (template != null && template.isNotEmpty) {
    final segments = template.split('·');
    final renderedSegments = <String>[];

    for (final rawSegment in segments) {
      final segment = rawSegment.trim();
      if (segment.isEmpty) {
        continue;
      }
      final matches = _templateTokenPattern.allMatches(segment).toList();
      if (matches.isEmpty) {
        renderedSegments.add(segment);
        continue;
      }
      var resolvedCount = 0;
      final replaced = segment.replaceAllMapped(_templateTokenPattern, (match) {
        final key = match.group(1)!;
        final fieldDef = definition?.fieldByKey(key);
        final formatted = _formatFieldValue(
          fieldDef: fieldDef,
          rawValue: payload[key],
          forTemplate: true,
        );
        if (formatted != null && formatted.isNotEmpty) {
          resolvedCount += 1;
          return formatted;
        }
        return '';
      });
      if (resolvedCount > 0) {
        final cleaned = replaced.replaceAll(RegExp(r'\s+'), ' ').trim();
        if (cleaned.isNotEmpty) {
          renderedSegments.add(cleaned);
        }
      }
    }

    if (renderedSegments.isNotEmpty) {
      return renderedSegments.join(' · ');
    }
  }

  // Fallback: summarize up to 3 populated active fields.
  final parts = <String>[];
  if (definition != null) {
    for (final field in definition.activeFields) {
      final formatted = _formatFieldValue(
        fieldDef: field,
        rawValue: payload[field.key],
        forTemplate: false,
      );
      if (formatted != null && formatted.isNotEmpty) {
        parts.add(formatted);
      }
      if (parts.length == 3) {
        break;
      }
    }
  } else {
    for (final entry in payload.entries) {
      final formatted = _formatFieldValue(
        fieldDef: null,
        rawValue: entry.value,
        forTemplate: false,
      );
      if (formatted != null && formatted.isNotEmpty) {
        parts.add('${entry.key}: $formatted');
      }
      if (parts.length == 3) {
        break;
      }
    }
  }

  if (parts.isNotEmpty) {
    return parts.join(' · ');
  }

  final notes = fallbackNotes?.replaceAll(RegExp(r'\s+'), ' ').trim() ?? '';
  if (notes.isEmpty) {
    return '';
  }
  return notes.length <= 120 ? notes : '${notes.substring(0, 117)}…';
}

String? _formatFieldValue({
  required LogFieldDefinition? fieldDef,
  required Object? rawValue,
  required bool forTemplate,
}) {
  if (rawValue == null) {
    return null;
  }
  if (rawValue is num) {
    if (!rawValue.isFinite) {
      return null;
    }
    final numStr = formatMetricNumber(rawValue.toDouble());
    if (!forTemplate && fieldDef?.unit != null && fieldDef!.unit!.isNotEmpty) {
      return '$numStr ${fieldDef.unit}';
    }
    return numStr;
  }
  if (rawValue is bool) {
    if (!forTemplate && fieldDef != null) {
      return '${fieldDef.label}: ${rawValue ? 'Yes' : 'No'}';
    }
    return rawValue ? 'Yes' : 'No';
  }
  if (rawValue is String) {
    final trimmed = rawValue.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    return trimmed.length <= 48 ? trimmed : '${trimmed.substring(0, 45)}…';
  }
  if (rawValue is Map) {
    final val = rawValue['value'];
    final unit = rawValue['unit'];
    if (val is num && val.isFinite) {
      final numStr = formatMetricNumber(val.toDouble());
      final unitStr = unit is String ? unit.trim() : (fieldDef?.unit ?? '');
      return unitStr.isEmpty ? numStr : '$numStr $unitStr';
    }
    return null;
  }
  if (rawValue is List) {
    if (rawValue.isEmpty) {
      return null;
    }
    if (rawValue.first is Map) {
      final count = rawValue.length;
      final label = fieldDef?.label.toLowerCase() ?? 'items';
      if (label == 'exercises') {
        return '$count ${count == 1 ? 'exercise' : 'exercises'}';
      }
      return '$count ${count == 1 ? 'item' : 'items'}';
    }
    final strings = rawValue
        .whereType<String>()
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
    if (strings.isEmpty) {
      return null;
    }
    return strings.join(', ');
  }
  return null;
}
