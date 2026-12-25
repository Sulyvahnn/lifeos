import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/core/db/app_database.dart';
import 'package:lifeos_app/core/time/logical_date.dart';
import 'package:lifeos_app/features/data_centre/domain/analytics_engine.dart';
import 'package:lifeos_app/features/data_centre/domain/saved_view_models.dart';
import 'package:lifeos_app/features/data_centre/domain/table_engine.dart';
import 'package:lifeos_app/features/log_nodes/domain/log_schema_models.dart';
import 'package:lifeos_app/features/log_nodes/domain/starter_log_schemas.dart';
import 'package:lifeos_app/features/timeline/domain/timeline_engine.dart';
import 'package:lifeos_app/features/timeline/domain/timeline_models.dart';

void main() {
  test('10,000 synthetic log nodes across 30 years filter, slice, and chart cleanly inside latency budgets', () {
    final today = LogicalDate(2026, 12, 24);
    final start = LogicalDate(1996, 12, 24);
    const hlc = '2026-12-24T12:00:00.000Z-0000-perf';

    const sleepSchema = LogSchema(
      id: 's-sleep',
      slug: 'sleep',
      name: 'Sleep',
      iconKey: 'bedtime',
      nodeKind: 'log',
      currentVersion: 1,
      pinnedQuickAdd: true,
      quickAddOrder: 0,
      prefillLastValues: false,
      source: 'perf',
      updatedHlc: hlc,
    );
    const workoutSchema = LogSchema(
      id: 's-workout',
      slug: 'workout',
      name: 'Workout',
      iconKey: 'fitness_center',
      nodeKind: 'log',
      currentVersion: 1,
      pinnedQuickAdd: true,
      quickAddOrder: 1,
      prefillLastValues: false,
      source: 'perf',
      updatedHlc: hlc,
    );
    const sleepBundle = LogSchemaBundle(
      schema: sleepSchema,
      currentVersion: null,
      definition: kStarterSleepDefinition,
    );

    final entryViews = <LogNodeEntryView>[];
    final tableRows = <TableRowModel>[];

    for (var i = 0; i < 10000; i++) {
      final date = start.addDays((i * 10957) ~/ 10000);
      final iso = date.toIsoString();
      final isSleep = i.isEven;
      final schema = isSleep ? sleepSchema : workoutSchema;
      final def = isSleep ? kStarterSleepDefinition : kStarterWorkoutDefinition;
      final payload = isSleep
          ? <String, Object?>{
              'duration_hrs': 6.0 + (i % 7) * 0.4,
              'quality': (i % 5) + 1,
            }
          : <String, Object?>{
              'session_type': i % 3 == 0 ? 'Running' : 'Strength',
              'duration_min': 30 + (i % 60),
              'distance_km': i % 3 == 0 ? 5.0 + (i % 15) : null,
            };
      final view = LogNodeEntryView(
        node: LogNode(
          id: 'perf-$i',
          schemaId: schema.id,
          schemaVersion: 1,
          nodeKind: 'log',
          logicalDate: iso,
          occurredAtUtc: 1700000000000 + i * 1000,
          isAllDay: false,
          timezoneOffsetMin: 0,
          status: 'logged',
          title: isSleep ? 'Sleep #$i' : 'Workout #$i',
          payloadJson: '{}',
          notesMd: '',
          isPrivate: false,
          source: 'perf',
          createdAtUtc: 1700000000000 + i * 1000,
          updatedHlc: hlc,
        ),
        schema: schema,
        definition: def,
        payload: payload,
        summaryText: '',
      );
      entryViews.add(view);
      if (isSleep) {
        tableRows.add(TableRowModel(entryView: view));
      }
    }

    // 1. Table filtering & sorting on 5,000 Sleep rows.
    final cols = buildColumnsForSchema(sleepBundle);
    final tableSw = Stopwatch()..start();
    final filtered = filterAndSortTableRows(
      rows: tableRows,
      columns: cols,
      config: const TableViewConfig(
        fieldFilter: TableFieldFilter(
          fieldKey: 'duration_hrs',
          operator: TableFilterOperator.gte,
          value: '7.2',
        ),
        sortColumnKey: 'duration_hrs',
        sortAscending: false,
      ),
      today: today,
    );
    tableSw.stop();
    expect(filtered, isNotEmpty);
    expect(tableSw.elapsedMilliseconds, lessThan(500));

    // 2. Timeline indexing & binary-search 1-year window slicing on 10,000 items.
    final dataset = buildTimelineDataset(
      birthDate: LogicalDate(1991, 6, 14),
      today: today,
      eras: const [],
      regions: const [],
      goals: const [],
      milestones: const [],
      logNodeViews: entryViews,
      journalDays: const [],
      tasks: const [],
      config: const TimelineViewConfig(),
    );
    expect(dataset.ledgerItems.length, 10000);

    final sliceSw = Stopwatch()..start();
    final yearSlice = queryVisibleLedgerItems(
      dataset,
      startDay: logicalDateToDayIndex(LogicalDate(2025, 1, 1)),
      endDay: logicalDateToDayIndex(LogicalDate(2025, 12, 31)),
      syncToViewport: true,
      newestFirst: true,
    );
    sliceSw.stop();
    expect(yearSlice, isNotEmpty);
    expect(yearSlice.length, lessThan(500));
    expect(sliceSw.elapsedMilliseconds, lessThan(25));

    // 3. Analytics engines produce valid finite numbers with zero NaNs.
    final series = computeTimeSeries(
      entries: entryViews,
      schemaId: 's-sleep',
      fieldKey: 'duration_hrs',
      metricLabel: 'Duration',
      unit: 'hrs',
      aggregation: ChartAggregation.avg,
      interval: ChartBucketInterval.month,
      dateRange: DateRangePreset.all,
      today: today,
    );
    expect(series.points.length, greaterThan(300));
    expect(series.kpi.average!.isFinite, isTrue);

    final heatmap = computeCalendarHeatmap(
      entries: entryViews,
      schemaId: 's-sleep',
      fieldKey: 'duration_hrs',
      unit: 'hrs',
      aggregation: ChartAggregation.avg,
      today: today,
      weeks: 16,
    );
    expect(heatmap.cells.length, 112);

    final correlation = computeDualSeriesCorrelation(
      entries: entryViews,
      primarySchemaId: 's-sleep',
      primaryFieldKey: 'duration_hrs',
      primaryLabel: 'Sleep',
      primaryAggregation: ChartAggregation.avg,
      secondarySchemaId: 's-workout',
      secondaryFieldKey: 'duration_min',
      secondaryLabel: 'Workout',
      secondaryAggregation: ChartAggregation.sum,
      dateRange: DateRangePreset.last1Year,
      today: today,
    );
    expect(correlation.sampleSize, greaterThanOrEqualTo(0));
    if (correlation.pearsonR != null) {
      expect(correlation.pearsonR!.isFinite, isTrue);
    }
  });
}
