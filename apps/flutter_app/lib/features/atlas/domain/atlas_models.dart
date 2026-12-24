import 'dart:convert';

import 'package:meta/meta.dart';

import '../../../core/db/app_database.dart';
import '../../../core/time/logical_date.dart';

/// Lifecycle status for an Atlas goal (`atlas_goals.status`).
enum GoalStatus {
  active('active', 'Active'),
  paused('paused', 'Paused'),
  achieved('achieved', 'Achieved'),
  abandoned('abandoned', 'Abandoned');

  const GoalStatus(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static GoalStatus fromDb(String raw) {
    return switch (raw) {
      'paused' => GoalStatus.paused,
      'achieved' => GoalStatus.achieved,
      'abandoned' => GoalStatus.abandoned,
      _ => GoalStatus.active,
    };
  }
}

/// Progress tracking mode for an Atlas goal (`atlas_goals.progress_mode`).
enum GoalProgressMode {
  manual('manual', 'Manual'),
  milestones('milestones', 'Milestones'),
  logMetric('log_metric', 'Log Metric');

  const GoalProgressMode(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static GoalProgressMode fromDb(String raw) {
    return switch (raw) {
      'milestones' => GoalProgressMode.milestones,
      'log_metric' => GoalProgressMode.logMetric,
      _ => GoalProgressMode.manual,
    };
  }
}

/// Supported aggregation modes in `metric_rule.schema.json`.
enum MetricAggregation {
  sum('sum', 'Sum'),
  avg('avg', 'Avg'),
  latest('latest', 'Latest'),
  count('count', 'Count');

  const MetricAggregation(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static MetricAggregation? tryFromDb(String raw) {
    return switch (raw) {
      'sum' => MetricAggregation.sum,
      'avg' => MetricAggregation.avg,
      'latest' => MetricAggregation.latest,
      'count' => MetricAggregation.count,
      _ => null,
    };
  }

  static MetricAggregation fromDb(String raw) =>
      tryFromDb(raw) ?? MetricAggregation.sum;
}

/// Structured configuration for `atlas_goals.metric_rule_json`, strictly
/// matching `packages/shared_contracts/schemas/metric_rule.schema.json`.
@immutable
class MetricRule {
  const MetricRule({
    required this.schemaId,
    required this.fieldKey,
    required this.aggregation,
    required this.targetValue,
    this.windowStart,
    this.windowEnd,
    this.onlyLinked = false,
  });

  factory MetricRule.fromJson(Map<String, Object?> json) {
    const allowedKeys = <String>{
      'schemaId',
      'fieldKey',
      'aggregation',
      'targetValue',
      'windowStart',
      'windowEnd',
      'onlyLinked',
    };
    for (final key in json.keys) {
      if (!allowedKeys.contains(key)) {
        throw FormatException('Unexpected metric rule property: $key');
      }
    }

    final schemaId = json['schemaId'];
    final fieldKey = json['fieldKey'];
    final aggRaw = json['aggregation'];
    final targetRaw = json['targetValue'];
    final windowStart = json['windowStart'];
    final windowEnd = json['windowEnd'];
    final onlyLinked = json['onlyLinked'];

    if (schemaId is! String || fieldKey is! String || aggRaw is! String) {
      throw const FormatException(
        'MetricRule requires string schemaId, fieldKey, and aggregation.',
      );
    }
    final aggregation = MetricAggregation.tryFromDb(aggRaw);
    if (aggregation == null) {
      throw FormatException('Unsupported metric aggregation: $aggRaw');
    }
    if (targetRaw is! num || !targetRaw.isFinite) {
      throw const FormatException('MetricRule targetValue must be a finite number.');
    }
    if (windowStart != null && windowStart is! String) {
      throw const FormatException('MetricRule windowStart must be a string or null.');
    }
    if (windowEnd != null && windowEnd is! String) {
      throw const FormatException('MetricRule windowEnd must be a string or null.');
    }
    if (onlyLinked != null && onlyLinked is! bool) {
      throw const FormatException('MetricRule onlyLinked must be a boolean.');
    }

    final rule = MetricRule(
      schemaId: schemaId,
      fieldKey: fieldKey,
      aggregation: aggregation,
      targetValue: targetRaw.toDouble(),
      windowStart: windowStart as String?,
      windowEnd: windowEnd as String?,
      onlyLinked: (onlyLinked as bool?) ?? false,
    );
    final error = rule.validate();
    if (error != null) {
      throw FormatException(error);
    }
    return rule;
  }

  static final RegExp fieldKeyPattern = RegExp(r'^[a-z][a-z0-9_]*$');

  final String schemaId;
  final String fieldKey;
  final MetricAggregation aggregation;
  final double targetValue;
  final String? windowStart;
  final String? windowEnd;
  final bool onlyLinked;

  /// Attempts to parse and validate a JSON-encoded metric rule. Returns `null`
  /// when [rawJson] is null, blank, malformed, or violates the contract.
  static MetricRule? tryParseJson(String? rawJson) {
    if (rawJson == null || rawJson.trim().isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map) {
        return null;
      }
      final map = <String, Object?>{};
      for (final entry in decoded.entries) {
        if (entry.key is! String) {
          return null;
        }
        map[entry.key as String] = entry.value;
      }
      return MetricRule.fromJson(map);
    } on FormatException {
      return null;
    }
  }

  /// Returns a human-readable validation error, or `null` if valid.
  String? validate() {
    if (schemaId.trim().isEmpty) {
      return 'Schema ID or slug is required.';
    }
    if (!fieldKeyPattern.hasMatch(fieldKey)) {
      return 'Field key must be lowercase snake_case (e.g. distance_km).';
    }
    if (!targetValue.isFinite || targetValue <= 0) {
      return 'Target value must be greater than 0.';
    }

    LogicalDate? start;
    if (windowStart != null) {
      start = LogicalDate.tryParse(windowStart!);
      if (start == null) {
        return 'Window start must be a valid YYYY-MM-DD date.';
      }
    }

    LogicalDate? end;
    if (windowEnd != null) {
      end = LogicalDate.tryParse(windowEnd!);
      if (end == null) {
        return 'Window end must be a valid YYYY-MM-DD date.';
      }
    }

    if (start != null && end != null && start > end) {
      return 'Window start date cannot be after window end date.';
    }

    return null;
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'schemaId': schemaId.trim(),
      'fieldKey': fieldKey.trim(),
      'aggregation': aggregation.dbValue,
      'targetValue': targetValue,
      if (windowStart != null) 'windowStart': windowStart,
      if (windowEnd != null) 'windowEnd': windowEnd,
      'onlyLinked': onlyLinked,
    };
  }

  String toJsonString() => jsonEncode(toJson());

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is MetricRule &&
            other.schemaId == schemaId &&
            other.fieldKey == fieldKey &&
            other.aggregation == aggregation &&
            other.targetValue == targetValue &&
            other.windowStart == windowStart &&
            other.windowEnd == windowEnd &&
            other.onlyLinked == onlyLinked;
  }

  @override
  int get hashCode => Object.hash(
        schemaId,
        fieldKey,
        aggregation,
        targetValue,
        windowStart,
        windowEnd,
        onlyLinked,
      );
}

/// Computed progress readout for any Atlas goal across all 3 tracking modes.
@immutable
class GoalProgressSnapshot {
  const GoalProgressSnapshot({
    required this.mode,
    required this.rawPercent,
    required this.clampedFraction,
    required this.primaryLabel,
    this.secondaryLabel,
    this.completedMilestones,
    this.totalMilestones,
    this.currentMetricValue,
    this.targetMetricValue,
    this.matchingLogCount,
    this.isRuleValid = true,
  });

  final GoalProgressMode mode;
  final double rawPercent;
  final double clampedFraction;
  final String primaryLabel;
  final String? secondaryLabel;
  final int? completedMilestones;
  final int? totalMilestones;
  final double? currentMetricValue;
  final double? targetMetricValue;
  final int? matchingLogCount;
  final bool isRuleValid;

  int get displayPercent => (clampedFraction * 100).round();
}

/// Gentle drift indicator for active goals untouched beyond the threshold.
@immutable
class GoalDriftStatus {
  const GoalDriftStatus({
    required this.untouchedDays,
    required this.isDrifting,
    this.lastTouchedDate,
  });

  final int untouchedDays;
  final bool isDrifting;
  final LogicalDate? lastTouchedDate;

  String get label => 'Untouched ${untouchedDays}d';
}

/// Lightweight touch signal used to compute drift across all active goals
/// without issuing N+1 queries.
@immutable
class GoalTouchSignal {
  const GoalTouchSignal({
    required this.goalId,
    required this.logicalDate,
  });

  final String goalId;
  final String logicalDate;
}

/// A single reverse-chronological activity item linked to an Atlas goal
/// directly or through one of its milestones.
@immutable
class GoalActivityItem {
  const GoalActivityItem({
    required this.id,
    required this.sourceType,
    required this.sourceId,
    required this.linkKind,
    required this.logicalDate,
    required this.sortTimestampUtc,
    required this.title,
    required this.preview,
    this.subtitle,
    this.viaMilestoneTitle,
    this.isPrivate = false,
    this.isEncrypted = false,
  });

  final String id;
  final String sourceType;
  final String sourceId;
  final String linkKind;
  final String logicalDate;
  final int sortTimestampUtc;
  final String title;
  final String preview;
  final String? subtitle;
  final String? viaMilestoneTitle;
  final bool isPrivate;
  final bool isEncrypted;
}

/// Selectable field option extracted from a `log_schema_versions.definition_json`.
@immutable
class MetricFieldOption {
  const MetricFieldOption({
    required this.key,
    required this.label,
    required this.type,
    this.unit,
  });

  final String key;
  final String label;
  final String type;
  final String? unit;
}

/// Catalog of active log schema fields available when building a [MetricRule].
@immutable
class SchemaMetricCatalog {
  const SchemaMetricCatalog({
    required this.schemaId,
    required this.slug,
    required this.name,
    required this.numericFields,
    required this.allFields,
  });

  final String schemaId;
  final String slug;
  final String name;
  final List<MetricFieldOption> numericFields;
  final List<MetricFieldOption> allFields;
}

/// Computed goal card view model used in the Atlas Regions & Goals overview.
@immutable
class AtlasGoalSummary {
  const AtlasGoalSummary({
    required this.goal,
    required this.region,
    required this.progress,
    this.drift,
    this.parsedMetricRule,
  });

  final AtlasGoal goal;
  final AtlasRegion region;
  final GoalProgressSnapshot progress;
  final GoalDriftStatus? drift;
  final MetricRule? parsedMetricRule;

  GoalStatus get status => GoalStatus.fromDb(goal.status);
  GoalProgressMode get progressMode => GoalProgressMode.fromDb(goal.progressMode);
}

/// Region grouping with its computed goal summaries.
@immutable
class AtlasRegionSummary {
  const AtlasRegionSummary({
    required this.region,
    required this.goals,
    required this.totalGoalCount,
    required this.activeGoalCount,
    required this.achievedGoalCount,
  });

  final AtlasRegion region;
  final List<AtlasGoalSummary> goals;
  final int totalGoalCount;
  final int activeGoalCount;
  final int achievedGoalCount;

  bool get isArchived => region.archivedAtUtc != null;
}

/// Life chapter/era view model paired with its optional linked region.
@immutable
class AtlasEraSummary {
  const AtlasEraSummary({
    required this.era,
    this.region,
  });

  final AtlasEra era;
  final AtlasRegion? region;

  bool get isOngoing => era.endDate == null || era.endDate!.isEmpty;
}

/// Full reactive bundle driving `GoalDetailPage`.
@immutable
class AtlasGoalDetailData {
  const AtlasGoalDetailData({
    required this.goal,
    required this.region,
    required this.milestones,
    required this.progress,
    required this.activity,
    this.drift,
    this.parsedMetricRule,
    this.metricSchemaLabel,
    this.metricUnit,
  });

  final AtlasGoal goal;
  final AtlasRegion region;
  final List<AtlasMilestone> milestones;
  final GoalProgressSnapshot progress;
  final List<GoalActivityItem> activity;
  final GoalDriftStatus? drift;
  final MetricRule? parsedMetricRule;
  final String? metricSchemaLabel;
  final String? metricUnit;

  GoalStatus get status => GoalStatus.fromDb(goal.status);
  GoalProgressMode get progressMode => GoalProgressMode.fromDb(goal.progressMode);
}
