import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/core/db/app_database.dart';
import 'package:lifeos_app/core/sync/uuid_v7.dart';
import 'package:lifeos_app/core/time/logical_date.dart';
import 'package:lifeos_app/features/atlas/domain/atlas_models.dart';
import 'package:lifeos_app/features/atlas/domain/goal_progress_engine.dart';

AtlasGoal _makeGoal({
  required String id,
  String status = 'active',
  String progressMode = 'manual',
  double manualProgressPct = 0,
  String? metricRuleJson,
  String updatedHlc = '2026-12-24T12:00:00.000Z-0000-test',
}) {
  return AtlasGoal(
    id: id,
    regionId: 'region-1',
    title: 'Test Goal',
    descriptionMd: '',
    status: status,
    targetDate: null,
    achievedAtUtc: null,
    progressMode: progressMode,
    manualProgressPct: manualProgressPct,
    metricRuleJson: metricRuleJson,
    isPrivate: false,
    source: 'flutter-android',
    updatedHlc: updatedHlc,
    deletedAtUtc: null,
  );
}

AtlasMilestone _makeMilestone({
  required String id,
  int? completedAtUtc,
  int? deletedAtUtc,
}) {
  return AtlasMilestone(
    id: id,
    goalId: 'goal-1',
    title: id,
    description: '',
    targetDate: null,
    completedAtUtc: completedAtUtc,
    sortOrder: 0,
    source: 'flutter-android',
    updatedHlc: '2026-12-24T12:00:00.000Z-0000-test',
    deletedAtUtc: deletedAtUtc,
  );
}

LogNode _makeLogNode({
  required String id,
  String schemaId = 'schema-run',
  String logicalDate = '2026-12-20',
  int occurredAtUtc = 1000,
  String status = 'logged',
  String payloadJson = '{}',
  String? encryptedPayload,
  int? deletedAtUtc,
}) {
  return LogNode(
    id: id,
    schemaId: schemaId,
    schemaVersion: 1,
    nodeKind: 'log',
    logicalDate: logicalDate,
    occurredAtUtc: occurredAtUtc,
    endAtUtc: null,
    isAllDay: false,
    timezoneOffsetMin: 0,
    status: status,
    title: id,
    payloadJson: payloadJson,
    notesMd: '',
    reminderOffsetsJson: null,
    isPrivate: false,
    encryptedPayload: encryptedPayload,
    source: 'flutter-android',
    createdAtUtc: occurredAtUtc,
    updatedHlc: '2026-12-24T12:00:00.000Z-0000-test',
    deletedAtUtc: deletedAtUtc,
  );
}

void main() {
  group('MetricRule contract validation & serialization', () {
    test('round-trips valid MetricRule JSON conforming to metric_rule.schema.json', () {
      const rule = MetricRule(
        schemaId: 'workout',
        fieldKey: 'distance_km',
        aggregation: MetricAggregation.sum,
        targetValue: 500,
        windowStart: '2026-01-01',
        windowEnd: '2026-12-31',
        onlyLinked: true,
      );
      final jsonStr = rule.toJsonString();
      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
      expect(decoded['schemaId'], 'workout');
      expect(decoded['fieldKey'], 'distance_km');
      expect(decoded['aggregation'], 'sum');
      expect(decoded['targetValue'], 500);
      expect(decoded['windowStart'], '2026-01-01');
      expect(decoded['windowEnd'], '2026-12-31');
      expect(decoded['onlyLinked'], isTrue);

      final parsed = MetricRule.tryParseJson(jsonStr);
      expect(parsed, rule);
    });

    test('defaults onlyLinked to false and rejects invalid fields', () {
      final minimal = MetricRule.tryParseJson(
        '{"schemaId":"sleep","fieldKey":"duration_hrs","aggregation":"avg","targetValue":8}',
      );
      expect(minimal, isNotNull);
      expect(minimal!.onlyLinked, isFalse);

      // Unexpected property (additionalProperties: false).
      expect(
        MetricRule.tryParseJson(
          '{"schemaId":"sleep","fieldKey":"duration_hrs","aggregation":"avg","targetValue":8,"extra":1}',
        ),
        isNull,
      );
      // Invalid snake_case fieldKey.
      expect(
        MetricRule.tryParseJson(
          '{"schemaId":"sleep","fieldKey":"DurationHrs","aggregation":"avg","targetValue":8}',
        ),
        isNull,
      );
      // Non-positive targetValue.
      expect(
        MetricRule.tryParseJson(
          '{"schemaId":"sleep","fieldKey":"duration_hrs","aggregation":"avg","targetValue":0}',
        ),
        isNull,
      );
      // Invalid date and reversed window.
      expect(
        const MetricRule(
          schemaId: 'sleep',
          fieldKey: 'duration_hrs',
          aggregation: MetricAggregation.avg,
          targetValue: 8,
          windowStart: '2026-02-30',
        ).validate(),
        isNotNull,
      );
      expect(
        const MetricRule(
          schemaId: 'sleep',
          fieldKey: 'duration_hrs',
          aggregation: MetricAggregation.avg,
          targetValue: 8,
          windowStart: '2026-12-31',
          windowEnd: '2026-01-01',
        ).validate(),
        isNotNull,
      );
    });
  });

  group('computeGoalProgress', () {
    test('manual mode clamps values and formats cleanly', () {
      final normal = computeGoalProgress(
        goal: _makeGoal(id: 'g1', manualProgressPct: 45),
        milestones: const [],
        logNodes: const [],
        slugToSchemaId: const {},
        linkedLogNodeIds: const {},
      );
      expect(normal.clampedFraction, 0.45);
      expect(normal.primaryLabel, '45%');

      final decimal = computeGoalProgress(
        goal: _makeGoal(id: 'g2', manualProgressPct: 12.5),
        milestones: const [],
        logNodes: const [],
        slugToSchemaId: const {},
        linkedLogNodeIds: const {},
      );
      expect(decimal.primaryLabel, '12.5%');

      final negative = computeGoalProgress(
        goal: _makeGoal(id: 'g3', manualProgressPct: -20),
        milestones: const [],
        logNodes: const [],
        slugToSchemaId: const {},
        linkedLogNodeIds: const {},
      );
      expect(negative.clampedFraction, 0.0);
      expect(negative.primaryLabel, '0%');

      final over = computeGoalProgress(
        goal: _makeGoal(id: 'g4', manualProgressPct: 140),
        milestones: const [],
        logNodes: const [],
        slugToSchemaId: const {},
        linkedLogNodeIds: const {},
      );
      expect(over.clampedFraction, 1.0);
      expect(over.primaryLabel, '100%');
    });

    test('milestones mode handles empty, partial, complete, and soft-deleted rows', () {
      final empty = computeGoalProgress(
        goal: _makeGoal(id: 'g1', progressMode: 'milestones'),
        milestones: const [],
        logNodes: const [],
        slugToSchemaId: const {},
        linkedLogNodeIds: const {},
      );
      expect(empty.clampedFraction, 0.0);
      expect(empty.primaryLabel, '0 / 0 milestones');
      expect(empty.secondaryLabel, 'Add milestones to track progress');

      final partial = computeGoalProgress(
        goal: _makeGoal(id: 'g1', progressMode: 'milestones'),
        milestones: [
          _makeMilestone(id: 'm1', completedAtUtc: 100),
          _makeMilestone(id: 'm2'),
          _makeMilestone(id: 'm3', completedAtUtc: 200, deletedAtUtc: 300),
        ],
        logNodes: const [],
        slugToSchemaId: const {},
        linkedLogNodeIds: const {},
      );
      expect(partial.completedMilestones, 1);
      expect(partial.totalMilestones, 2);
      expect(partial.clampedFraction, 0.5);
      expect(partial.primaryLabel, '1 / 2 milestones');

      final complete = computeGoalProgress(
        goal: _makeGoal(id: 'g1', progressMode: 'milestones'),
        milestones: [
          _makeMilestone(id: 'm1', completedAtUtc: 100),
          _makeMilestone(id: 'm2', completedAtUtc: 200),
        ],
        logNodes: const [],
        slugToSchemaId: const {},
        linkedLogNodeIds: const {},
      );
      expect(complete.clampedFraction, 1.0);
      expect(complete.secondaryLabel, 'All milestones complete');
    });

    test('log_metric handles sum, avg, latest, count, slugs, unit_number, windows, and filters', () {
      final slugMap = <String, String>{'running': 'schema-run'};
      final logs = <LogNode>[
        _makeLogNode(
          id: 'n1',
          logicalDate: '2026-12-01',
          occurredAtUtc: 1000,
          payloadJson: '{"distance":{"value":10.5,"unit":"km"}}',
        ),
        _makeLogNode(
          id: 'n2',
          logicalDate: '2026-12-10',
          occurredAtUtc: 2000,
          payloadJson: '{"distance":{"value":20,"unit":"km"}}',
        ),
        // Same day, later occurredAtUtc -> wins for latest.
        _makeLogNode(
          id: 'n3',
          logicalDate: '2026-12-10',
          occurredAtUtc: 5000,
          payloadJson: '{"distance":{"value":15.5,"unit":"km"}}',
        ),
        // Ignored: canceled, scheduled, deleted, encrypted, malformed, out-of-window.
        _makeLogNode(
          id: 'n-canceled',
          logicalDate: '2026-12-11',
          status: 'canceled',
          payloadJson: '{"distance":100}',
        ),
        _makeLogNode(
          id: 'n-scheduled',
          logicalDate: '2026-12-12',
          status: 'scheduled',
          payloadJson: '{"distance":100}',
        ),
        _makeLogNode(
          id: 'n-deleted',
          logicalDate: '2026-12-13',
          deletedAtUtc: 9999,
          payloadJson: '{"distance":100}',
        ),
        _makeLogNode(
          id: 'n-enc',
          logicalDate: '2026-12-14',
          encryptedPayload: 'ciphertext',
          payloadJson: '{"distance":100}',
        ),
        _makeLogNode(
          id: 'n-bad-json',
          logicalDate: '2026-12-15',
          payloadJson: '{not-json',
        ),
        _makeLogNode(
          id: 'n-before-window',
          logicalDate: '2026-11-30',
          payloadJson: '{"distance":50}',
        ),
        _makeLogNode(
          id: 'n-after-window',
          logicalDate: '2027-01-01',
          payloadJson: '{"distance":50}',
        ),
      ];

      // sum by slug with inclusive window.
      const sumRule = MetricRule(
        schemaId: 'running',
        fieldKey: 'distance',
        aggregation: MetricAggregation.sum,
        targetValue: 100,
        windowStart: '2026-12-01',
        windowEnd: '2026-12-31',
      );
      final sumSnap = computeGoalProgress(
        goal: _makeGoal(
          id: 'g-sum',
          progressMode: 'log_metric',
          metricRuleJson: sumRule.toJsonString(),
        ),
        milestones: const [],
        logNodes: logs,
        slugToSchemaId: slugMap,
        linkedLogNodeIds: const {},
      );
      expect(sumSnap.currentMetricValue, 46.0);
      expect(sumSnap.clampedFraction, closeTo(0.46, 1e-6));
      expect(sumSnap.primaryLabel, '46 / 100 km');
      expect(sumSnap.matchingLogCount, 3);

      // onlyLinked = true filters to linked IDs only.
      const linkedRule = MetricRule(
        schemaId: 'schema-run',
        fieldKey: 'distance',
        aggregation: MetricAggregation.sum,
        targetValue: 50,
        onlyLinked: true,
      );
      final linkedSnap = computeGoalProgress(
        goal: _makeGoal(
          id: 'g-linked',
          progressMode: 'log_metric',
          metricRuleJson: linkedRule.toJsonString(),
        ),
        milestones: const [],
        logNodes: logs,
        slugToSchemaId: slugMap,
        linkedLogNodeIds: const {'n2'},
      );
      expect(linkedSnap.currentMetricValue, 20.0);
      expect(linkedSnap.matchingLogCount, 1);

      // avg
      const avgRule = MetricRule(
        schemaId: 'running',
        fieldKey: 'distance',
        aggregation: MetricAggregation.avg,
        targetValue: 20,
        windowStart: '2026-12-01',
        windowEnd: '2026-12-31',
      );
      final avgSnap = computeGoalProgress(
        goal: _makeGoal(
          id: 'g-avg',
          progressMode: 'log_metric',
          metricRuleJson: avgRule.toJsonString(),
        ),
        milestones: const [],
        logNodes: logs,
        slugToSchemaId: slugMap,
        linkedLogNodeIds: const {},
      );
      expect(avgSnap.currentMetricValue, closeTo(46.0 / 3.0, 1e-6));
      expect(avgSnap.primaryLabel, 'Avg 15.33 / 20 km');

      // latest
      const latestRule = MetricRule(
        schemaId: 'running',
        fieldKey: 'distance',
        aggregation: MetricAggregation.latest,
        targetValue: 30,
        windowStart: '2026-12-01',
        windowEnd: '2026-12-31',
      );
      final latestSnap = computeGoalProgress(
        goal: _makeGoal(
          id: 'g-latest',
          progressMode: 'log_metric',
          metricRuleJson: latestRule.toJsonString(),
        ),
        milestones: const [],
        logNodes: logs,
        slugToSchemaId: slugMap,
        linkedLogNodeIds: const {},
      );
      expect(latestSnap.currentMetricValue, 15.5);
      expect(latestSnap.primaryLabel, 'Latest 15.5 / 30 km');

      // count
      const countRule = MetricRule(
        schemaId: 'running',
        fieldKey: 'distance',
        aggregation: MetricAggregation.count,
        targetValue: 5,
        windowStart: '2026-12-01',
        windowEnd: '2026-12-31',
      );
      final countSnap = computeGoalProgress(
        goal: _makeGoal(
          id: 'g-count',
          progressMode: 'log_metric',
          metricRuleJson: countRule.toJsonString(),
        ),
        milestones: const [],
        logNodes: logs,
        slugToSchemaId: slugMap,
        linkedLogNodeIds: const {},
      );
      expect(countSnap.currentMetricValue, 3.0);
      expect(countSnap.primaryLabel, '3 / 5');

      // Invalid rule gracefully reports invalid state.
      final invalidSnap = computeGoalProgress(
        goal: _makeGoal(
          id: 'g-bad',
          progressMode: 'log_metric',
          metricRuleJson: '{"bad":true}',
        ),
        milestones: const [],
        logNodes: logs,
        slugToSchemaId: slugMap,
        linkedLogNodeIds: const {},
      );
      expect(invalidSnap.isRuleValid, isFalse);
      expect(invalidSnap.primaryLabel, 'Metric rule needed');
      expect(invalidSnap.clampedFraction, 0.0);
    });
  });

  group('computeGoalDrift', () {
    final today = LogicalDate(2026, 12, 24);

    test('triggers drifting only at or past 14 untouched days on active goals', () {
      final at13 = computeGoalDrift(
        goal: _makeGoal(id: 'g1'),
        today: today,
        activityDates: [LogicalDate(2026, 12, 11)],
      )!;
      expect(at13.untouchedDays, 13);
      expect(at13.isDrifting, isFalse);

      final at14 = computeGoalDrift(
        goal: _makeGoal(id: 'g1'),
        today: today,
        activityDates: [LogicalDate(2026, 12, 10)],
      )!;
      expect(at14.untouchedDays, 14);
      expect(at14.isDrifting, isTrue);
      expect(at14.label, 'Untouched 14d');

      final at20 = computeGoalDrift(
        goal: _makeGoal(id: 'g1'),
        today: today,
        activityDates: [LogicalDate(2026, 12, 4)],
      )!;
      expect(at20.untouchedDays, 20);
      expect(at20.isDrifting, isTrue);
      expect(at20.label, 'Untouched 20d');
    });

    test('returns null for non-active goals', () {
      for (final status in const ['paused', 'achieved', 'abandoned']) {
        expect(
          computeGoalDrift(
            goal: _makeGoal(id: 'g1', status: status),
            today: today,
            activityDates: [LogicalDate(2026, 1, 1)],
          ),
          isNull,
        );
      }
    });

    test('uses UUIDv7 creation date as baseline when zero activity exists', () {
      final freshId =
          UuidV7(nowMs: () => DateTime(2026, 12, 24, 12).millisecondsSinceEpoch)
              .generate();
      final fresh = computeGoalDrift(
        goal: _makeGoal(id: freshId),
        today: today,
        activityDates: const [],
      )!;
      expect(fresh.untouchedDays, 0);
      expect(fresh.isDrifting, isFalse);

      final oldId =
          UuidV7(nowMs: () => DateTime(2026, 12, 1, 12).millisecondsSinceEpoch)
              .generate();
      final old = computeGoalDrift(
        goal: _makeGoal(id: oldId),
        today: today,
        activityDates: const [],
      )!;
      expect(old.untouchedDays, 23);
      expect(old.isDrifting, isTrue);

      // Activity date overrides old UUIDv7 creation baseline.
      final overridden = computeGoalDrift(
        goal: _makeGoal(id: oldId),
        today: today,
        activityDates: [LogicalDate(2026, 12, 22)],
      )!;
      expect(overridden.untouchedDays, 2);
      expect(overridden.isDrifting, isFalse);
    });
  });

  group('parseSchemaMetricCatalog', () {
    test('extracts non-deprecated numeric fields cleanly', () {
      const schema = LogSchema(
        id: 'schema-1',
        slug: 'sleep',
        name: 'Sleep',
        iconKey: 'bedtime',
        nodeKind: 'log',
        currentVersion: 1,
        pinnedQuickAdd: true,
        quickAddOrder: 1,
        prefillLastValues: false,
        archivedAtUtc: null,
        source: 'flutter-android',
        updatedHlc: '2026-12-24T12:00:00.000Z-0000-test',
        deletedAtUtc: null,
      );
      const definition = '''
{
  "fields": [
    {"key": "duration_hrs", "label": "Duration", "type": "number", "unit": "hrs"},
    {"key": "quality", "label": "Quality", "type": "rating", "min": 1, "max": 5},
    {"key": "old_score", "label": "Old", "type": "number", "deprecated": true},
    {"key": "notes", "label": "Notes", "type": "long_text"}
  ]
}
''';
      final catalog = parseSchemaMetricCatalog(schema, definition);
      expect(catalog.numericFields.map((f) => f.key), ['duration_hrs', 'quality']);
      expect(catalog.allFields.map((f) => f.key), ['duration_hrs', 'quality', 'notes']);
      expect(catalog.numericFields.first.unit, 'hrs');
    });
  });
}
