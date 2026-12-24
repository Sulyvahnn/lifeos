import 'dart:convert';
import 'dart:math';

import '../../../core/db/app_database.dart';
import '../../../core/sync/hlc.dart';
import '../../../core/sync/uuid_v7.dart';
import '../../../core/time/logical_date.dart';
import 'atlas_models.dart';

/// Default threshold for surfacing a quiet Atlas drift indicator on active goals.
const int kAtlasDriftThresholdDays = 14;

const Set<String> _numericCompatibleFieldTypes = <String>{
  'number',
  'unit_number',
  'duration_min',
  'rating',
  'boolean',
};

/// Formats a numeric value cleanly (`12` instead of `12.0`, `7.25` preserved).
String formatMetricNumber(double value) {
  if (!value.isFinite) {
    return '0';
  }
  final roundedInt = value.roundToDouble();
  if ((value - roundedInt).abs() < 1e-6) {
    return roundedInt.toInt().toString();
  }
  final fixed = value.toStringAsFixed(2);
  return fixed.replaceFirst(RegExp(r'\.?0+$'), '');
}

/// Computes live progress for [goal] across `manual`, `milestones`, and
/// `log_metric` modes.
GoalProgressSnapshot computeGoalProgress({
  required AtlasGoal goal,
  required List<AtlasMilestone> milestones,
  required List<LogNode> logNodes,
  required Map<String, String> slugToSchemaId,
  required Set<String> linkedLogNodeIds,
  Map<String, String>? fieldUnitsBySchemaAndKey,
}) {
  final mode = GoalProgressMode.fromDb(goal.progressMode);

  switch (mode) {
    case GoalProgressMode.manual:
      final raw = goal.manualProgressPct.isFinite ? goal.manualProgressPct : 0.0;
      final clampedPct = raw.clamp(0.0, 100.0);
      return GoalProgressSnapshot(
        mode: GoalProgressMode.manual,
        rawPercent: clampedPct,
        clampedFraction: clampedPct / 100.0,
        primaryLabel: '${formatMetricNumber(clampedPct)}%',
        secondaryLabel: 'Manual progress',
      );

    case GoalProgressMode.milestones:
      final activeMilestones =
          milestones.where((m) => m.deletedAtUtc == null).toList(growable: false);
      final total = activeMilestones.length;
      final completed =
          activeMilestones.where((m) => m.completedAtUtc != null).length;
      if (total == 0) {
        return const GoalProgressSnapshot(
          mode: GoalProgressMode.milestones,
          rawPercent: 0,
          clampedFraction: 0,
          primaryLabel: '0 / 0 milestones',
          secondaryLabel: 'Add milestones to track progress',
          completedMilestones: 0,
          totalMilestones: 0,
        );
      }
      final fraction = (completed / total).clamp(0.0, 1.0);
      return GoalProgressSnapshot(
        mode: GoalProgressMode.milestones,
        rawPercent: fraction * 100.0,
        clampedFraction: fraction,
        primaryLabel: '$completed / $total milestones',
        secondaryLabel: completed == total ? 'All milestones complete' : null,
        completedMilestones: completed,
        totalMilestones: total,
      );

    case GoalProgressMode.logMetric:
      final rule = MetricRule.tryParseJson(goal.metricRuleJson);
      if (rule == null) {
        return const GoalProgressSnapshot(
          mode: GoalProgressMode.logMetric,
          rawPercent: 0,
          clampedFraction: 0,
          primaryLabel: 'Metric rule needed',
          secondaryLabel: 'Edit goal to configure log metric tracking',
          isRuleValid: false,
        );
      }

      final resolvedSchemaId = slugToSchemaId[rule.schemaId] ?? rule.schemaId;
      final matching = matchingLogNodesForRule(
        rule: rule,
        logNodes: logNodes,
        slugToSchemaId: slugToSchemaId,
        linkedLogNodeIds: linkedLogNodeIds,
      );

      final extractedValues = <double>[];
      String? inferredUnit;
      var countWithField = 0;

      for (final node in matching) {
        final payload = _decodePayloadMap(node.payloadJson);
        if (payload == null) {
          continue;
        }
        final hasKey = payload.containsKey(rule.fieldKey);
        final rawField = payload[rule.fieldKey];

        if (rule.aggregation == MetricAggregation.count) {
          if (rule.fieldKey == 'count' || (hasKey && rawField != null)) {
            countWithField += 1;
          }
          continue;
        }

        final extracted = _extractNumericValue(rawField);
        if (extracted != null) {
          extractedValues.add(extracted.value);
          inferredUnit ??= extracted.unit;
        }
      }

      final double currentValue;
      final int matchedCount;
      switch (rule.aggregation) {
        case MetricAggregation.sum:
          currentValue = extractedValues.fold<double>(0.0, (a, b) => a + b);
          matchedCount = extractedValues.length;
        case MetricAggregation.avg:
          currentValue = extractedValues.isEmpty
              ? 0.0
              : extractedValues.fold<double>(0.0, (a, b) => a + b) /
                  extractedValues.length;
          matchedCount = extractedValues.length;
        case MetricAggregation.latest:
          currentValue = extractedValues.isEmpty ? 0.0 : extractedValues.first;
          matchedCount = extractedValues.length;
        case MetricAggregation.count:
          currentValue = countWithField.toDouble();
          matchedCount = countWithField;
      }

      final unitKey = '$resolvedSchemaId:${rule.fieldKey}';
      final unit = rule.aggregation == MetricAggregation.count
          ? null
          : (inferredUnit ?? fieldUnitsBySchemaAndKey?[unitKey]);
      final unitSuffix = (unit != null && unit.isNotEmpty) ? ' $unit' : '';

      final currentStr = formatMetricNumber(currentValue);
      final targetStr = formatMetricNumber(rule.targetValue);
      final primaryLabel = switch (rule.aggregation) {
        MetricAggregation.avg => 'Avg $currentStr / $targetStr$unitSuffix',
        MetricAggregation.latest => 'Latest $currentStr / $targetStr$unitSuffix',
        MetricAggregation.sum || MetricAggregation.count =>
          '$currentStr / $targetStr$unitSuffix',
      };

      final secondaryLabel = matchedCount == 0
          ? 'No matching logs yet'
          : '$matchedCount matching ${matchedCount == 1 ? 'log' : 'logs'}';

      final rawPercent = (currentValue / rule.targetValue) * 100.0;
      final clampedFraction = (rawPercent / 100.0).clamp(0.0, 1.0);

      return GoalProgressSnapshot(
        mode: GoalProgressMode.logMetric,
        rawPercent: rawPercent.isFinite ? rawPercent : 0.0,
        clampedFraction: clampedFraction.isFinite ? clampedFraction : 0.0,
        primaryLabel: primaryLabel,
        secondaryLabel: secondaryLabel,
        currentMetricValue: currentValue,
        targetMetricValue: rule.targetValue,
        matchingLogCount: matchedCount,
        isRuleValid: true,
      );
  }
}

/// Returns active, unencrypted, logged/completed [LogNode]s matching [rule],
/// sorted latest-first by `(logicalDate DESC, occurredAtUtc DESC, id DESC)`.
List<LogNode> matchingLogNodesForRule({
  required MetricRule rule,
  required List<LogNode> logNodes,
  required Map<String, String> slugToSchemaId,
  required Set<String> linkedLogNodeIds,
}) {
  final targetSchemaId = slugToSchemaId[rule.schemaId];

  final matches = logNodes.where((node) {
    if (node.deletedAtUtc != null) {
      return false;
    }
    if (node.status != 'logged' && node.status != 'completed') {
      return false;
    }
    if (node.encryptedPayload != null) {
      return false;
    }
    final schemaMatches =
        node.schemaId == rule.schemaId || (targetSchemaId != null && node.schemaId == targetSchemaId);
    if (!schemaMatches) {
      return false;
    }
    if (rule.windowStart != null &&
        node.logicalDate.compareTo(rule.windowStart!) < 0) {
      return false;
    }
    if (rule.windowEnd != null &&
        node.logicalDate.compareTo(rule.windowEnd!) > 0) {
      return false;
    }
    if (rule.onlyLinked && !linkedLogNodeIds.contains(node.id)) {
      return false;
    }
    return true;
  }).toList(growable: false);

  matches.sort((a, b) {
    final dateCmp = b.logicalDate.compareTo(a.logicalDate);
    if (dateCmp != 0) {
      return dateCmp;
    }
    final utcCmp = b.occurredAtUtc.compareTo(a.occurredAtUtc);
    if (utcCmp != 0) {
      return utcCmp;
    }
    return b.id.compareTo(a.id);
  });

  return matches;
}

/// Computes the gentle drift status for an active goal. Returns `null` when
/// the goal is not `active`.
GoalDriftStatus? computeGoalDrift({
  required AtlasGoal goal,
  required LogicalDate today,
  required Iterable<LogicalDate> activityDates,
  int rolloverHour = 0,
  int thresholdDays = kAtlasDriftThresholdDays,
}) {
  if (GoalStatus.fromDb(goal.status) != GoalStatus.active) {
    return null;
  }

  LogicalDate? latest;
  for (final date in activityDates) {
    if (latest == null || date > latest) {
      latest = date;
    }
  }

  if (latest == null) {
    final baselineMs = UuidV7.isValid(goal.id)
        ? UuidV7.extractTimestampMs(goal.id)
        : HlcTimestamp.tryParse(goal.updatedHlc)?.physicalMs;
    if (baselineMs != null) {
      latest = LogicalDate.fromDateTime(
        DateTime.fromMillisecondsSinceEpoch(baselineMs),
        rolloverHour: rolloverHour,
      );
    }
  }

  if (latest == null) {
    return const GoalDriftStatus(
      untouchedDays: 0,
      isDrifting: false,
    );
  }

  final untouchedDays = max(0, latest.daysUntil(today));
  return GoalDriftStatus(
    untouchedDays: untouchedDays,
    isDrifting: untouchedDays >= thresholdDays,
    lastTouchedDate: latest,
  );
}

/// Parses a `log_schema_versions.definition_json` payload into selectable
/// metric fields for the Goal Editor.
SchemaMetricCatalog parseSchemaMetricCatalog(
  LogSchema schema,
  String? definitionJson,
) {
  final numericFields = <MetricFieldOption>[];
  final allFields = <MetricFieldOption>[];

  if (definitionJson != null && definitionJson.trim().isNotEmpty) {
    try {
      final decoded = jsonDecode(definitionJson);
      if (decoded is Map && decoded['fields'] is List) {
        final rawFields = decoded['fields'] as List<dynamic>;
        for (final raw in rawFields) {
          if (raw is! Map) {
            continue;
          }
          if (raw['deprecated'] == true) {
            continue;
          }
          final key = raw['key'];
          final label = raw['label'];
          final type = raw['type'];
          final unit = raw['unit'];
          if (key is! String || label is! String || type is! String) {
            continue;
          }
          if (!MetricRule.fieldKeyPattern.hasMatch(key)) {
            continue;
          }
          final option = MetricFieldOption(
            key: key,
            label: label,
            type: type,
            unit: unit is String && unit.trim().isNotEmpty ? unit.trim() : null,
          );
          allFields.add(option);
          if (_numericCompatibleFieldTypes.contains(type)) {
            numericFields.add(option);
          }
        }
      }
    } on FormatException {
      // Ignore malformed schema definitions cleanly.
    }
  }

  return SchemaMetricCatalog(
    schemaId: schema.id,
    slug: schema.slug,
    name: schema.name,
    numericFields: numericFields,
    allFields: allFields,
  );
}

class _ExtractedNumeric {
  const _ExtractedNumeric(this.value, {this.unit});

  final double value;
  final String? unit;
}

Map<String, Object?>? _decodePayloadMap(String rawJson) {
  if (rawJson.trim().isEmpty) {
    return null;
  }
  try {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map) {
      return null;
    }
    final result = <String, Object?>{};
    for (final entry in decoded.entries) {
      if (entry.key is String) {
        result[entry.key as String] = entry.value;
      }
    }
    return result;
  } on FormatException {
    return null;
  }
}

_ExtractedNumeric? _extractNumericValue(Object? raw) {
  if (raw is num) {
    final d = raw.toDouble();
    return d.isFinite ? _ExtractedNumeric(d) : null;
  }
  if (raw is bool) {
    return _ExtractedNumeric(raw ? 1.0 : 0.0);
  }
  if (raw is String) {
    final parsed = double.tryParse(raw.trim());
    if (parsed != null && parsed.isFinite) {
      return _ExtractedNumeric(parsed);
    }
    return null;
  }
  if (raw is Map) {
    final value = raw['value'];
    final unitRaw = raw['unit'];
    final unit =
        unitRaw is String && unitRaw.trim().isNotEmpty ? unitRaw.trim() : null;
    if (value is num && value.isFinite) {
      return _ExtractedNumeric(value.toDouble(), unit: unit);
    }
    if (value is String) {
      final parsed = double.tryParse(value.trim());
      if (parsed != null && parsed.isFinite) {
        return _ExtractedNumeric(parsed, unit: unit);
      }
    }
  }
  return null;
}
