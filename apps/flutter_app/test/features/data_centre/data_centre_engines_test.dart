import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/core/db/app_database.dart';
import 'package:lifeos_app/core/time/logical_date.dart';
import 'package:lifeos_app/features/data_centre/domain/analytics_engine.dart';
import 'package:lifeos_app/features/data_centre/domain/saved_view_models.dart';
import 'package:lifeos_app/features/data_centre/domain/table_engine.dart';
import 'package:lifeos_app/features/log_nodes/domain/log_schema_models.dart';
import 'package:lifeos_app/features/log_nodes/domain/starter_log_schemas.dart';

void main() {
  final today = LogicalDate(2026, 12, 24);
  const hlc = '2026-12-24T12:00:00.000Z-0000-test';

  LogSchemaBundle buildBundle(
    String id,
    String slug,
    String name,
    LogSchemaDefinition def, {
    LogNodeKind kind = LogNodeKind.log,
  }) {
    final schema = LogSchema(
      id: id,
      slug: slug,
      name: name,
      iconKey: 'notes',
      nodeKind: kind.dbValue,
      currentVersion: 1,
      pinnedQuickAdd: true,
      quickAddOrder: 0,
      prefillLastValues: false,
      source: 'test',
      updatedHlc: hlc,
    );
    return LogSchemaBundle(
      schema: schema,
      currentVersion: null,
      definition: def,
    );
  }

  LogNodeEntryView buildEntry({
    required String id,
    required LogSchemaBundle bundle,
    required String date,
    required Map<String, Object?> payload,
    String? title,
    String notes = '',
    String status = 'logged',
    bool isPrivate = false,
    String? encryptedPayload,
    int ts = 1766581200000,
  }) {
    return LogNodeEntryView(
      node: LogNode(
        id: id,
        schemaId: bundle.schema.id,
        schemaVersion: 1,
        nodeKind: bundle.schema.nodeKind,
        logicalDate: date,
        occurredAtUtc: ts,
        isAllDay: false,
        timezoneOffsetMin: 0,
        status: status,
        title: title,
        payloadJson: '{}',
        notesMd: notes,
        isPrivate: isPrivate,
        encryptedPayload: encryptedPayload,
        source: 'test',
        createdAtUtc: ts,
        updatedHlc: hlc,
      ),
      schema: bundle.schema,
      definition: bundle.definition,
      payload: payload,
      summaryText: '',
    );
  }

  group('SavedView configs JSON round-trips', () {
    test('TableViewConfig round-trips cleanly', () {
      const cfg = TableViewConfig(
        schemaId: 's1',
        schemaSlug: 'workout',
        searchQuery: 'river',
        dateRange: DateRangePreset.last30Days,
        statusFilter: 'logged',
        privacyFilter: PrivacyFilter.publicOnly,
        fieldFilter: TableFieldFilter(
          fieldKey: 'distance_km',
          operator: TableFilterOperator.gte,
          value: '10',
        ),
        sortColumnKey: 'distance_km',
        sortAscending: true,
      );
      final decoded = TableViewConfig.tryParseJson(cfg.toJsonString());
      expect(decoded, cfg);
      expect(cfg.activeFilterCount, 5);
    });

    test('ChartViewConfig and TimelineViewConfig round-trip cleanly', () {
      const chartCfg = ChartViewConfig(
        chartKind: ChartKind.correlation,
        schemaId: 's-caffeine',
        schemaSlug: 'caffeine',
        metricFieldKey: 'cups',
        aggregation: ChartAggregation.sum,
        bucketInterval: ChartBucketInterval.week,
        dateRange: DateRangePreset.last90Days,
        secondarySchemaId: 's-sleep',
        secondarySchemaSlug: 'sleep',
        secondaryMetricFieldKey: 'duration_hrs',
        secondaryAggregation: ChartAggregation.avg,
        correlationLagDays: 1,
      );
      expect(ChartViewConfig.tryParseJson(chartCfg.toJsonString()), chartCfg);

      const timelineCfg = TimelineViewConfig(
        zoomLevel: TimelineZoomLevel.years,
        enabledLayers: <TimelineLayer>{
          TimelineLayer.chapters,
          TimelineLayer.milestones,
        },
        schemaFilterId: 's-life',
        schemaFilterSlug: 'life_event',
        searchQuery: 'studio',
        syncLedgerToViewport: false,
        newestFirst: false,
        focusDateIso: '2022-04-01',
      );
      expect(
        TimelineViewConfig.tryParseJson(timelineCfg.toJsonString()),
        timelineCfg,
      );
    });
  });

  group('table_engine', () {
    final workoutBundle = buildBundle(
      's-workout',
      'workout',
      'Workout',
      kStarterWorkoutDefinition,
    );
    const boolDef = LogSchemaDefinition(
      fields: <LogFieldDefinition>[
        LogFieldDefinition(key: 'done', label: 'Done', type: LogFieldType.boolean),
        LogFieldDefinition(key: 'score', label: 'Score', type: LogFieldType.rating, min: 1, max: 5),
        LogFieldDefinition(key: 'weight', label: 'Weight', type: LogFieldType.unitNumber, unit: 'lb'),
        LogFieldDefinition(key: 'tags', label: 'Tags', type: LogFieldType.multiSelect, options: ['a', 'b']),
      ],
    );
    final customBundle = buildBundle('s-custom', 'custom', 'Custom', boolDef);

    test('formats cells across field types and escapes RFC-4180 CSV', () {
      expect(formatTableCellValue(boolDef.fieldByKey('done'), true), 'Yes');
      expect(formatTableCellValue(boolDef.fieldByKey('score'), 4), '4/5');
      expect(
        formatTableCellValue(
          boolDef.fieldByKey('weight'),
          const {'value': 185, 'unit': 'lb'},
        ),
        '185 lb',
      );
      expect(
        formatTableCellValue(boolDef.fieldByKey('tags'), const ['a', 'b']),
        'a, b',
      );
      expect(
        formatTableCellValue(
          kStarterWorkoutDefinition.fieldByKey('exercises'),
          const [
            {'exercise_name': 'Press'},
            {'exercise_name': 'Squat'},
          ],
        ),
        '2 exercises',
      );
      expect(
        formatTableCellValue(boolDef.fieldByKey('score'), 4, isEncrypted: true),
        'Encrypted',
      );

      final cols = buildColumnsForSchema(workoutBundle);
      final rows = <TableRowModel>[
        TableRowModel(
          entryView: buildEntry(
            id: 'w1',
            bundle: workoutBundle,
            date: '2026-12-20',
            title: 'Run, "fast"',
            notes: 'Line 1\nLine 2',
            payload: const {'session_type': 'Running', 'distance_km': 12.5},
          ),
        ),
      ];
      final csv = exportTableToCsv(columns: cols, rows: rows);
      expect(csv, contains('"Run, ""fast"""'));
      expect(csv, contains('"Line 1\nLine 2"'));
    });

    test('filters by operators, privacy, status, search and sorts numerically', () {
      final cols = buildColumnsForSchema(workoutBundle);
      final rows = <TableRowModel>[
        TableRowModel(
          entryView: buildEntry(
            id: 'w1',
            bundle: workoutBundle,
            date: '2026-12-20',
            title: 'Easy Run',
            payload: const {'session_type': 'Running', 'distance_km': 5, 'duration_min': 30},
          ),
        ),
        TableRowModel(
          entryView: buildEntry(
            id: 'w2',
            bundle: workoutBundle,
            date: '2026-12-22',
            title: 'Long Trail',
            isPrivate: true,
            payload: const {'session_type': 'Running', 'distance_km': 21, 'duration_min': 120},
          ),
        ),
        TableRowModel(
          entryView: buildEntry(
            id: 'w3',
            bundle: workoutBundle,
            date: '2026-12-23',
            title: 'Kettlebells',
            status: 'completed',
            payload: const {'session_type': 'Strength', 'duration_min': 45},
          ),
        ),
      ];

      final gte = filterAndSortTableRows(
        rows: rows,
        columns: cols,
        config: const TableViewConfig(
          fieldFilter: TableFieldFilter(
            fieldKey: 'distance_km',
            operator: TableFilterOperator.gte,
            value: '10',
          ),
        ),
        today: today,
      );
      expect(gte.map((r) => r.id), ['w2']);

      final pub = filterAndSortTableRows(
        rows: rows,
        columns: cols,
        config: const TableViewConfig(
          privacyFilter: PrivacyFilter.publicOnly,
          sortColumnKey: 'duration_min',
          sortAscending: true,
        ),
        today: today,
      );
      expect(pub.map((r) => r.id), ['w1', 'w3']);

      final summary = computeTableNumericSummary(bundle: workoutBundle, rows: rows)!;
      expect(summary.fieldKey, 'duration_min');
      expect(summary.sum, 195);
      expect(summary.avg, 65);

      // Boolean isTrue/isFalse operators.
      final bCols = buildColumnsForSchema(customBundle);
      final bRows = <TableRowModel>[
        TableRowModel(
          entryView: buildEntry(id: 'b1', bundle: customBundle, date: '2026-12-24', payload: const {'done': true}),
        ),
        TableRowModel(
          entryView: buildEntry(id: 'b2', bundle: customBundle, date: '2026-12-23', payload: const {'done': false}),
        ),
      ];
      expect(
        filterAndSortTableRows(
          rows: bRows,
          columns: bCols,
          config: const TableViewConfig(
            fieldFilter: TableFieldFilter(fieldKey: 'done', operator: TableFilterOperator.isTrue),
          ),
          today: today,
        ).map((r) => r.id),
        ['b1'],
      );
      expect(
        filterAndSortTableRows(
          rows: bRows,
          columns: bCols,
          config: const TableViewConfig(
            fieldFilter: TableFieldFilter(fieldKey: 'done', operator: TableFilterOperator.isFalse),
          ),
          today: today,
        ).map((r) => r.id),
        ['b2'],
      );
    });
  });

  group('analytics_engine', () {
    final sleepBundle = buildBundle('s-sleep', 'sleep', 'Sleep', kStarterSleepDefinition);
    final coffeeBundle = buildBundle(
      's-coffee',
      'caffeine',
      'Coffee',
      const LogSchemaDefinition(
        fields: <LogFieldDefinition>[
          LogFieldDefinition(key: 'cups', label: 'Cups', type: LogFieldType.number),
          LogFieldDefinition(key: 'drink', label: 'Drink', type: LogFieldType.select, options: ['Tea', 'Espresso']),
        ],
      ),
    );
    final apptBundle = buildBundle(
      's-appt',
      'appointment',
      'Appointment',
      kStarterAppointmentDefinition,
      kind: LogNodeKind.appointment,
    );

    test('discoverMetricOptions includes Entry Count for non-numeric schemas', () {
      final opts = discoverMetricOptions(apptBundle);
      expect(opts.any((o) => o.fieldKey == kEntryCountMetricKey && o.isSyntheticCount), isTrue);
    });

    test('buckets by day/week/month across aggregations and skips canceled/encrypted entries', () {
      final entries = <LogNodeEntryView>[
        buildEntry(id: '1', bundle: sleepBundle, date: '2026-12-01', payload: const {'duration_hrs': 7.0}, ts: 1),
        buildEntry(id: '2', bundle: sleepBundle, date: '2026-12-02', payload: const {'duration_hrs': 8.0}, ts: 2),
        buildEntry(id: '3', bundle: sleepBundle, date: '2026-12-02', payload: const {'duration_hrs': 6.0}, ts: 3),
        buildEntry(id: '4', bundle: sleepBundle, date: '2026-12-03', payload: const {'duration_hrs': 1.0}, status: 'canceled', ts: 4),
        buildEntry(id: '5', bundle: sleepBundle, date: '2026-12-03', payload: const {'duration_hrs': 99.0}, encryptedPayload: 'cipher', ts: 5),
      ];

      final dayAvg = computeTimeSeries(
        entries: entries,
        schemaId: 's-sleep',
        fieldKey: 'duration_hrs',
        metricLabel: 'Duration',
        unit: 'hrs',
        aggregation: ChartAggregation.avg,
        interval: ChartBucketInterval.day,
        dateRange: DateRangePreset.all,
        today: today,
      );
      expect(dayAvg.points.length, 2);
      expect(dayAvg.points[0].value, 7.0);
      expect(dayAvg.points[1].value, 7.0);
      expect(dayAvg.kpi.entryCount, 3);

      final dayLatest = computeTimeSeries(
        entries: entries,
        schemaId: 's-sleep',
        fieldKey: 'duration_hrs',
        metricLabel: 'Duration',
        aggregation: ChartAggregation.latest,
        interval: ChartBucketInterval.day,
        dateRange: DateRangePreset.all,
        today: today,
      );
      expect(dayLatest.points[1].value, 6.0);

      final weekSum = computeTimeSeries(
        entries: entries,
        schemaId: 's-sleep',
        fieldKey: 'duration_hrs',
        metricLabel: 'Duration',
        aggregation: ChartAggregation.sum,
        interval: ChartBucketInterval.week,
        dateRange: DateRangePreset.all,
        today: today,
      );
      expect(weekSum.points.length, 1);
      expect(weekSum.points.first.value, 21.0);

      final monthMax = computeTimeSeries(
        entries: entries,
        schemaId: 's-sleep',
        fieldKey: 'duration_hrs',
        metricLabel: 'Duration',
        aggregation: ChartAggregation.max,
        interval: ChartBucketInterval.month,
        dateRange: DateRangePreset.all,
        today: today,
      );
      expect(monthMax.points.single.value, 8.0);
    });

    test('computes category bars and Monday-aligned heatmap levels', () {
      final entries = <LogNodeEntryView>[
        buildEntry(id: 'c1', bundle: coffeeBundle, date: '2026-12-22', payload: const {'cups': 2, 'drink': 'Tea'}),
        buildEntry(id: 'c2', bundle: coffeeBundle, date: '2026-12-23', payload: const {'cups': 4, 'drink': 'Espresso'}),
        buildEntry(id: 'c3', bundle: coffeeBundle, date: '2026-12-24', payload: const {'cups': 1, 'drink': 'Tea'}),
      ];
      final bars = computeCategoryBarSeries(
        entries: entries,
        schemaId: 's-coffee',
        metricFieldKey: 'cups',
        groupByFieldKey: 'drink',
        aggregation: ChartAggregation.sum,
        dateRange: DateRangePreset.all,
        today: today,
      );
      expect(bars.first.category, 'Espresso');
      expect(bars.first.value, 4.0);
      expect(bars.last.category, 'Tea');
      expect(bars.last.value, 3.0);

      final grid = computeCalendarHeatmap(
        entries: entries,
        schemaId: 's-coffee',
        fieldKey: 'cups',
        aggregation: ChartAggregation.sum,
        today: today,
        weeks: 8,
      );
      expect(grid.startDate.weekday, 1); // Monday aligned.
      expect(grid.cells.length, 56);
      expect(grid.totalActiveDays, 3);
      expect(grid.maxValue, 4.0);
    });

    test('computes exact Pearson r, OLS slope, day lag, and handles edge cases', () {
      final entries = <LogNodeEntryView>[
        buildEntry(id: 'c1', bundle: coffeeBundle, date: '2026-12-20', payload: const {'cups': 1}),
        buildEntry(id: 'c2', bundle: coffeeBundle, date: '2026-12-21', payload: const {'cups': 2}),
        buildEntry(id: 'c3', bundle: coffeeBundle, date: '2026-12-22', payload: const {'cups': 3}),
        buildEntry(id: 'c4', bundle: coffeeBundle, date: '2026-12-23', payload: const {'cups': 4}),
        buildEntry(id: 's1', bundle: sleepBundle, date: '2026-12-20', payload: const {'duration_hrs': 8.0}),
        buildEntry(id: 's2', bundle: sleepBundle, date: '2026-12-21', payload: const {'duration_hrs': 7.5}),
        buildEntry(id: 's3', bundle: sleepBundle, date: '2026-12-22', payload: const {'duration_hrs': 7.0}),
        buildEntry(id: 's4', bundle: sleepBundle, date: '2026-12-23', payload: const {'duration_hrs': 6.5}),
      ];

      final corr = computeDualSeriesCorrelation(
        entries: entries,
        primarySchemaId: 's-coffee',
        primaryFieldKey: 'cups',
        primaryLabel: 'Coffee',
        primaryAggregation: ChartAggregation.sum,
        secondarySchemaId: 's-sleep',
        secondaryFieldKey: 'duration_hrs',
        secondaryLabel: 'Sleep',
        secondaryAggregation: ChartAggregation.avg,
        dateRange: DateRangePreset.all,
        today: today,
      );
      expect(corr.sampleSize, 4);
      expect(corr.pearsonR, closeTo(-1.0, 1e-6));
      expect(corr.slope, closeTo(-0.5, 1e-6));
      expect(corr.intercept, closeTo(8.5, 1e-6));
      expect(corr.strengthLabel, 'Strong negative');

      // Lag +1 drops the last coffee day (2026-12-24 has no sleep row).
      final lagged = computeDualSeriesCorrelation(
        entries: entries,
        primarySchemaId: 's-coffee',
        primaryFieldKey: 'cups',
        primaryLabel: 'Coffee',
        primaryAggregation: ChartAggregation.sum,
        secondarySchemaId: 's-sleep',
        secondaryFieldKey: 'duration_hrs',
        secondaryLabel: 'Sleep',
        secondaryAggregation: ChartAggregation.avg,
        dateRange: DateRangePreset.all,
        today: today,
        lagDays: 1,
      );
      expect(lagged.sampleSize, 3);

      // Zero variance returns null pearsonR cleanly.
      final flat = computeDualSeriesCorrelation(
        entries: [
          buildEntry(id: 'f1', bundle: coffeeBundle, date: '2026-12-20', payload: const {'cups': 2}),
          buildEntry(id: 'f2', bundle: coffeeBundle, date: '2026-12-21', payload: const {'cups': 2}),
          buildEntry(id: 'f3', bundle: sleepBundle, date: '2026-12-20', payload: const {'duration_hrs': 7}),
          buildEntry(id: 'f4', bundle: sleepBundle, date: '2026-12-21', payload: const {'duration_hrs': 8}),
        ],
        primarySchemaId: 's-coffee',
        primaryFieldKey: 'cups',
        primaryLabel: 'Coffee',
        primaryAggregation: ChartAggregation.sum,
        secondarySchemaId: 's-sleep',
        secondaryFieldKey: 'duration_hrs',
        secondaryLabel: 'Sleep',
        secondaryAggregation: ChartAggregation.avg,
        dateRange: DateRangePreset.all,
        today: today,
      );
      expect(flat.pearsonR, isNull);
    });
  });
}
