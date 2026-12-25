import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/db/app_database.dart';
import '../../../core/time/logical_date.dart';
import '../../atlas/application/atlas_providers.dart';
import '../../log_nodes/application/log_node_providers.dart';
import '../../log_nodes/domain/log_schema_models.dart';
import '../../plan/application/plan_providers.dart';
import '../../timeline/application/timeline_providers.dart';
import '../domain/analytics_engine.dart';
import '../domain/saved_view_models.dart';
import '../domain/table_engine.dart';
import 'data_centre_repository.dart';

final dataCentreRepositoryProvider = Provider<DataCentreRepository>((ref) {
  final clock = ref.watch(atlasClockProvider);
  return DataCentreRepository(
    db: ref.watch(appDatabaseProvider),
    changeLogWriter: ref.watch(changeLogWriterProvider),
    uuidV7: ref.watch(uuidV7Provider),
    nowMs: () => clock().millisecondsSinceEpoch,
    onAppointmentChanged: (node) =>
        ref.read(notificationEngineProvider).syncAppointmentReminders(node),
  );
});

class DataTabSubViewNotifier extends Notifier<DataTabSubView> {
  @override
  DataTabSubView build() => DataTabSubView.logs;

  void select(DataTabSubView view) => state = view;
}

final dataTabSubViewProvider =
    NotifierProvider<DataTabSubViewNotifier, DataTabSubView>(
  DataTabSubViewNotifier.new,
);

class ActiveSavedViewIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setId(String? id) => state = id;
}

final activeSavedViewIdProvider =
    NotifierProvider<ActiveSavedViewIdNotifier, String?>(
  ActiveSavedViewIdNotifier.new,
);

class TableViewConfigNotifier extends Notifier<TableViewConfig> {
  @override
  TableViewConfig build() => const TableViewConfig();

  void update(TableViewConfig next) => state = next;

  void reset() => state = const TableViewConfig();
}

final tableViewConfigProvider =
    NotifierProvider<TableViewConfigNotifier, TableViewConfig>(
  TableViewConfigNotifier.new,
);

class TableSelectionNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const <String>{};

  void toggle(String id) {
    final next = Set<String>.from(state);
    if (!next.add(id)) {
      next.remove(id);
    }
    state = next;
  }

  void setAll(Iterable<String> ids) => state = Set<String>.from(ids);

  void clear() => state = const <String>{};
}

final tableSelectionProvider =
    NotifierProvider<TableSelectionNotifier, Set<String>>(
  TableSelectionNotifier.new,
);

class ChartViewConfigNotifier extends Notifier<ChartViewConfig> {
  @override
  ChartViewConfig build() => const ChartViewConfig();

  void update(ChartViewConfig next) => state = next;

  void reset() => state = const ChartViewConfig();
}

final chartViewConfigProvider =
    NotifierProvider<ChartViewConfigNotifier, ChartViewConfig>(
  ChartViewConfigNotifier.new,
);

// -----------------------------------------------------------------------------
// Raw Drift Stream Providers
// -----------------------------------------------------------------------------

final savedViewsStreamProvider = StreamProvider<List<SavedView>>((ref) {
  return ref.watch(appDatabaseProvider).dataCentreDao.watchSavedViews();
});

final allLiveLogNodesStreamProvider = StreamProvider<List<LogNode>>((ref) {
  return ref.watch(appDatabaseProvider).dataCentreDao.watchAllLiveLogNodes();
});

final allLiveJournalDaysStreamProvider =
    StreamProvider<List<JournalDay>>((ref) {
  return ref.watch(appDatabaseProvider).dataCentreDao.watchAllLiveJournalDays();
});

final allLiveLogNodeGoalLinksStreamProvider =
    StreamProvider<List<EntityLink>>((ref) {
  return ref
      .watch(appDatabaseProvider)
      .dataCentreDao
      .watchAllLiveLogNodeGoalLinks();
});

// -----------------------------------------------------------------------------
// Computed View-Model Providers
// -----------------------------------------------------------------------------

final savedViewItemsProvider = Provider<AsyncValue<List<SavedViewItem>>>((ref) {
  return ref.watch(savedViewsStreamProvider).whenData(
        (rows) => rows.map(SavedViewItem.fromRow).toList(growable: false),
      );
});

final allLogNodeEntryViewsProvider =
    Provider<AsyncValue<List<LogNodeEntryView>>>((ref) {
  return buildLogNodeEntryViews(
    nodesAsync: ref.watch(allLiveLogNodesStreamProvider),
    bundlesAsync: ref.watch(allLogSchemaBundlesProvider),
  );
});

/// Resolves a schema bundle by explicit ID first, then slug, then fallback to
/// the first active bundle.
LogSchemaBundle? resolveSchemaBundle(
  List<LogSchemaBundle> bundles, {
  String? schemaId,
  String? schemaSlug,
  bool fallbackToFirst = true,
}) {
  if (bundles.isEmpty) {
    return null;
  }
  if (schemaId != null && schemaId.isNotEmpty) {
    for (final b in bundles) {
      if (b.schema.id == schemaId) {
        return b;
      }
    }
  }
  if (schemaSlug != null && schemaSlug.isNotEmpty) {
    for (final b in bundles) {
      if (b.schema.slug == schemaSlug) {
        return b;
      }
    }
  }
  if (!fallbackToFirst) {
    return null;
  }
  for (final b in bundles) {
    if (!b.isArchived) {
      return b;
    }
  }
  return bundles.first;
}

final resolvedTableSchemaBundleProvider = Provider<LogSchemaBundle?>((ref) {
  final bundles =
      ref.watch(allLogSchemaBundlesProvider).value ?? const <LogSchemaBundle>[];
  final cfg = ref.watch(tableViewConfigProvider);
  return resolveSchemaBundle(
    bundles,
    schemaId: cfg.schemaId,
    schemaSlug: cfg.schemaSlug,
  );
});

final tableColumnsProvider = Provider<List<TableColumnDef>>((ref) {
  return buildColumnsForSchema(ref.watch(resolvedTableSchemaBundleProvider));
});

final tableRowsProvider = Provider<AsyncValue<List<TableRowModel>>>((ref) {
  final bundle = ref.watch(resolvedTableSchemaBundleProvider);
  final viewsAsync = ref.watch(allLogNodeEntryViewsProvider);
  final linksAsync = ref.watch(allLiveLogNodeGoalLinksStreamProvider);

  if (viewsAsync.hasError) {
    return AsyncValue.error(viewsAsync.error!, viewsAsync.stackTrace!);
  }
  if (linksAsync.hasError) {
    return AsyncValue.error(linksAsync.error!, linksAsync.stackTrace!);
  }
  if (!viewsAsync.hasValue || !linksAsync.hasValue) {
    return const AsyncValue.loading();
  }
  if (bundle == null) {
    return const AsyncValue.data(<TableRowModel>[]);
  }

  final linksByNode = <String, Set<String>>{};
  for (final link in linksAsync.requireValue) {
    linksByNode.putIfAbsent(link.sourceId, () => <String>{}).add(link.targetId);
  }

  final rows = <TableRowModel>[];
  for (final view in viewsAsync.requireValue) {
    if (view.node.schemaId != bundle.schema.id) {
      continue;
    }
    rows.add(
      TableRowModel(
        entryView: view,
        linkedGoalIds: linksByNode[view.node.id] ?? const <String>{},
      ),
    );
  }
  return AsyncValue.data(rows);
});

final filteredTableRowsProvider =
    Provider<AsyncValue<List<TableRowModel>>>((ref) {
  final rowsAsync = ref.watch(tableRowsProvider);
  final columns = ref.watch(tableColumnsProvider);
  final config = ref.watch(tableViewConfigProvider);
  final today = LogicalDate.today(
    rolloverHour: ref.watch(dayRolloverHourProvider),
    clock: ref.watch(atlasClockProvider),
  );
  return rowsAsync.whenData(
    (rows) => filterAndSortTableRows(
      rows: rows,
      columns: columns,
      config: config,
      today: today,
    ),
  );
});

final tableMetricSummaryProvider = Provider<TableMetricSummary?>((ref) {
  final bundle = ref.watch(resolvedTableSchemaBundleProvider);
  final rows =
      ref.watch(filteredTableRowsProvider).value ?? const <TableRowModel>[];
  return computeTableNumericSummary(bundle: bundle, rows: rows);
});

// -----------------------------------------------------------------------------
// Charts & Correlation Providers
// -----------------------------------------------------------------------------

final resolvedChartSchemaBundleProvider = Provider<LogSchemaBundle?>((ref) {
  final bundles =
      ref.watch(allLogSchemaBundlesProvider).value ?? const <LogSchemaBundle>[];
  final cfg = ref.watch(chartViewConfigProvider);
  return resolveSchemaBundle(
    bundles,
    schemaId: cfg.schemaId,
    schemaSlug: cfg.schemaSlug,
  );
});

final resolvedChartSecondaryBundleProvider = Provider<LogSchemaBundle?>((ref) {
  final bundles =
      ref.watch(allLogSchemaBundlesProvider).value ?? const <LogSchemaBundle>[];
  final cfg = ref.watch(chartViewConfigProvider);
  return resolveSchemaBundle(
    bundles,
    schemaId: cfg.secondarySchemaId,
    schemaSlug: cfg.secondarySchemaSlug,
  );
});

final chartMetricOptionsProvider = Provider<List<NumericMetricOption>>((ref) {
  final bundle = ref.watch(resolvedChartSchemaBundleProvider);
  if (bundle == null) return const <NumericMetricOption>[];
  return discoverMetricOptions(bundle);
});

final chartSecondaryMetricOptionsProvider =
    Provider<List<NumericMetricOption>>((ref) {
  final bundle = ref.watch(resolvedChartSecondaryBundleProvider);
  if (bundle == null) return const <NumericMetricOption>[];
  return discoverMetricOptions(bundle);
});

NumericMetricOption? resolveMetricOption(
  List<NumericMetricOption> options, {
  required String? fieldKey,
  LogSchemaBundle? bundle,
}) {
  if (options.isEmpty) {
    return null;
  }
  if (fieldKey != null && fieldKey.isNotEmpty) {
    for (final opt in options) {
      if (opt.fieldKey == fieldKey) {
        return opt;
      }
    }
  }
  final preferred = bundle?.definition?.defaultChartMetric;
  if (preferred != null && preferred.isNotEmpty) {
    for (final opt in options) {
      if (opt.fieldKey == preferred) {
        return opt;
      }
    }
  }
  return options.first;
}

final chartTimeSeriesProvider = Provider<TimeSeriesResult?>((ref) {
  final bundle = ref.watch(resolvedChartSchemaBundleProvider);
  final entries = ref.watch(allLogNodeEntryViewsProvider).value;
  if (bundle == null || entries == null) {
    return null;
  }
  final cfg = ref.watch(chartViewConfigProvider);
  final options = ref.watch(chartMetricOptionsProvider);
  final metric = resolveMetricOption(
    options,
    fieldKey: cfg.metricFieldKey,
    bundle: bundle,
  );
  if (metric == null) {
    return null;
  }
  final today = LogicalDate.today(
    rolloverHour: ref.watch(dayRolloverHourProvider),
    clock: ref.watch(atlasClockProvider),
  );
  return computeTimeSeries(
    entries: entries,
    schemaId: bundle.schema.id,
    fieldKey: metric.fieldKey,
    metricLabel: metric.label,
    unit: metric.unit,
    aggregation: metric.isSyntheticCount
        ? ChartAggregation.count
        : cfg.aggregation,
    interval: cfg.bucketInterval,
    dateRange: cfg.dateRange,
    today: today,
    customStartIso: cfg.customStartIso,
    customEndIso: cfg.customEndIso,
  );
});

final chartCategoryBarsProvider = Provider<List<CategoryBarPoint>>((ref) {
  final bundle = ref.watch(resolvedChartSchemaBundleProvider);
  final entries = ref.watch(allLogNodeEntryViewsProvider).value;
  final cfg = ref.watch(chartViewConfigProvider);
  final groupKey = cfg.barGroupByFieldKey;
  if (bundle == null ||
      entries == null ||
      groupKey == null ||
      groupKey.isEmpty) {
    return const <CategoryBarPoint>[];
  }
  final options = ref.watch(chartMetricOptionsProvider);
  final metric = resolveMetricOption(
    options,
    fieldKey: cfg.metricFieldKey,
    bundle: bundle,
  );
  if (metric == null) {
    return const <CategoryBarPoint>[];
  }
  final today = LogicalDate.today(
    rolloverHour: ref.watch(dayRolloverHourProvider),
    clock: ref.watch(atlasClockProvider),
  );
  return computeCategoryBarSeries(
    entries: entries,
    schemaId: bundle.schema.id,
    metricFieldKey: metric.fieldKey,
    groupByFieldKey: groupKey,
    aggregation: metric.isSyntheticCount
        ? ChartAggregation.count
        : cfg.aggregation,
    dateRange: cfg.dateRange,
    today: today,
    customStartIso: cfg.customStartIso,
    customEndIso: cfg.customEndIso,
  );
});

final chartHeatmapProvider = Provider<HeatmapGridData?>((ref) {
  final bundle = ref.watch(resolvedChartSchemaBundleProvider);
  final entries = ref.watch(allLogNodeEntryViewsProvider).value;
  if (bundle == null || entries == null) {
    return null;
  }
  final cfg = ref.watch(chartViewConfigProvider);
  final options = ref.watch(chartMetricOptionsProvider);
  final metric = resolveMetricOption(
    options,
    fieldKey: cfg.metricFieldKey,
    bundle: bundle,
  );
  if (metric == null) {
    return null;
  }
  final today = LogicalDate.today(
    rolloverHour: ref.watch(dayRolloverHourProvider),
    clock: ref.watch(atlasClockProvider),
  );
  return computeCalendarHeatmap(
    entries: entries,
    schemaId: bundle.schema.id,
    fieldKey: metric.fieldKey,
    unit: metric.unit,
    aggregation: metric.isSyntheticCount
        ? ChartAggregation.count
        : cfg.aggregation,
    today: today,
    weeks: 16,
  );
});

final chartCorrelationProvider = Provider<CorrelationResult?>((ref) {
  final bundleA = ref.watch(resolvedChartSchemaBundleProvider);
  final bundleB = ref.watch(resolvedChartSecondaryBundleProvider);
  final entries = ref.watch(allLogNodeEntryViewsProvider).value;
  if (bundleA == null || bundleB == null || entries == null) {
    return null;
  }
  final cfg = ref.watch(chartViewConfigProvider);
  final optionsA = ref.watch(chartMetricOptionsProvider);
  final optionsB = ref.watch(chartSecondaryMetricOptionsProvider);
  final metricA = resolveMetricOption(
    optionsA,
    fieldKey: cfg.metricFieldKey,
    bundle: bundleA,
  );
  final metricB = resolveMetricOption(
    optionsB,
    fieldKey: cfg.secondaryMetricFieldKey,
    bundle: bundleB,
  );
  if (metricA == null || metricB == null) {
    return null;
  }
  final today = LogicalDate.today(
    rolloverHour: ref.watch(dayRolloverHourProvider),
    clock: ref.watch(atlasClockProvider),
  );
  return computeDualSeriesCorrelation(
    entries: entries,
    primarySchemaId: bundleA.schema.id,
    primaryFieldKey: metricA.fieldKey,
    primaryLabel: '${bundleA.schema.name} · ${metricA.label}',
    primaryUnit: metricA.unit,
    primaryAggregation: metricA.isSyntheticCount
        ? ChartAggregation.count
        : cfg.aggregation,
    secondarySchemaId: bundleB.schema.id,
    secondaryFieldKey: metricB.fieldKey,
    secondaryLabel: '${bundleB.schema.name} · ${metricB.label}',
    secondaryUnit: metricB.unit,
    secondaryAggregation: metricB.isSyntheticCount
        ? ChartAggregation.count
        : cfg.secondaryAggregation,
    dateRange: cfg.dateRange,
    today: today,
    lagDays: cfg.correlationLagDays,
    customStartIso: cfg.customStartIso,
    customEndIso: cfg.customEndIso,
  );
});

/// Applies a persisted [SavedViewItem] to its matching config notifier, clears
/// any active table selection, marks it active, and navigates to its tab and
/// sub-view.
void applySavedViewToProviders(WidgetRef ref, SavedViewItem item) {
  ref.read(tableSelectionProvider.notifier).clear();
  ref.read(activeSavedViewIdProvider.notifier).setId(item.id);
  switch (item.kind) {
    case SavedViewKind.table:
      if (item.tableConfig != null) {
        ref.read(tableViewConfigProvider.notifier).update(item.tableConfig!);
      }
      ref.read(dataTabSubViewProvider.notifier).select(DataTabSubView.logs);
      ref.read(selectedTabProvider.notifier).select(LifeOsTab.data);
    case SavedViewKind.chart:
      if (item.chartConfig != null) {
        ref.read(chartViewConfigProvider.notifier).update(item.chartConfig!);
      }
      ref.read(dataTabSubViewProvider.notifier).select(DataTabSubView.charts);
      ref.read(selectedTabProvider.notifier).select(LifeOsTab.data);
    case SavedViewKind.timeline:
      if (item.timelineConfig != null) {
        ref
            .read(timelineViewConfigProvider.notifier)
            .update(item.timelineConfig!);
      }
      ref.read(timelineViewportRequestProvider.notifier).bump();
      ref.read(atlasSubViewProvider.notifier).select(AtlasSubView.timeline);
      ref.read(selectedTabProvider.notifier).select(LifeOsTab.atlas);
  }
}
