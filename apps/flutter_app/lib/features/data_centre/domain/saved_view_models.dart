import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:meta/meta.dart';

import '../../../core/db/app_database.dart';
import '../../../core/time/logical_date.dart';

/// Primary segments inside the `Data` tab.
enum DataTabSubView {
  timeline('Timeline'),
  tables('Tables'),
  charts('Charts'),
  views('Views');

  const DataTabSubView(this.label);

  final String label;
}

/// Persisted `saved_views.view_kind` enum.
enum SavedViewKind {
  table('table', 'Table'),
  chart('chart', 'Chart'),
  timeline('timeline', 'Timeline');

  const SavedViewKind(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static SavedViewKind fromDb(String raw) {
    return switch (raw) {
      'chart' => SavedViewKind.chart,
      'timeline' => SavedViewKind.timeline,
      _ => SavedViewKind.table,
    };
  }
}

/// Preset date range windows shared across Tables and Charts.
enum DateRangePreset {
  all('all', 'All Time'),
  last14Days('14d', '14 Days'),
  last30Days('30d', '30 Days'),
  last90Days('90d', '90 Days'),
  ytd('ytd', 'YTD'),
  last1Year('1y', '1 Year'),
  custom('custom', 'Custom');

  const DateRangePreset(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static DateRangePreset fromDb(String? raw) {
    for (final value in DateRangePreset.values) {
      if (value.dbValue == raw) {
        return value;
      }
    }
    return DateRangePreset.all;
  }

  /// Resolves inclusive `[startIso, endIso]` logical date bounds relative to
  /// [today]. Returns `null` bounds when unconstrained.
  ({String? startIso, String? endIso}) resolveBounds(
    LogicalDate today, {
    String? customStartIso,
    String? customEndIso,
  }) {
    return switch (this) {
      DateRangePreset.all => (startIso: null, endIso: null),
      DateRangePreset.last14Days => (
          startIso: today.addDays(-13).toIsoString(),
          endIso: today.toIsoString(),
        ),
      DateRangePreset.last30Days => (
          startIso: today.addDays(-29).toIsoString(),
          endIso: today.toIsoString(),
        ),
      DateRangePreset.last90Days => (
          startIso: today.addDays(-89).toIsoString(),
          endIso: today.toIsoString(),
        ),
      DateRangePreset.ytd => (
          startIso: LogicalDate(today.year, 1, 1).toIsoString(),
          endIso: today.toIsoString(),
        ),
      DateRangePreset.last1Year => (
          startIso: today.addDays(-364).toIsoString(),
          endIso: today.toIsoString(),
        ),
      DateRangePreset.custom => (
          startIso: _normalizeIso(customStartIso),
          endIso: _normalizeIso(customEndIso),
        ),
    };
  }
}

/// Privacy visibility filter for Data Centre tables.
enum PrivacyFilter {
  all('all', 'All'),
  publicOnly('public', 'Public'),
  privateOnly('private', 'Private');

  const PrivacyFilter(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static PrivacyFilter fromDb(String? raw) {
    return switch (raw) {
      'public' => PrivacyFilter.publicOnly,
      'private' => PrivacyFilter.privateOnly,
      _ => PrivacyFilter.all,
    };
  }
}

/// Comparison operators supported by dynamic per-field table filters.
enum TableFilterOperator {
  contains('contains', 'contains'),
  equals('equals', '='),
  gte('gte', '>='),
  lte('lte', '<='),
  isTrue('is_true', 'is true'),
  isFalse('is_false', 'is false');

  const TableFilterOperator(this.dbValue, this.label);

  final String dbValue;
  final String label;

  bool get requiresValue =>
      this != TableFilterOperator.isTrue && this != TableFilterOperator.isFalse;

  static TableFilterOperator fromDb(String? raw) {
    for (final value in TableFilterOperator.values) {
      if (value.dbValue == raw) {
        return value;
      }
    }
    return TableFilterOperator.contains;
  }
}

/// Visual analytics chart types in `Data -> Charts`.
enum ChartKind {
  line('line', 'Line'),
  bar('bar', 'Bar'),
  heatmap('heatmap', 'Heatmap'),
  correlation('correlation', 'Compare');

  const ChartKind(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static ChartKind fromDb(String? raw) {
    for (final value in ChartKind.values) {
      if (value.dbValue == raw) {
        return value;
      }
    }
    return ChartKind.line;
  }
}

/// Bucket interval for time-series charts.
enum ChartBucketInterval {
  day('day', 'Day'),
  week('week', 'Week'),
  month('month', 'Month');

  const ChartBucketInterval(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static ChartBucketInterval fromDb(String? raw) {
    for (final value in ChartBucketInterval.values) {
      if (value.dbValue == raw) {
        return value;
      }
    }
    return ChartBucketInterval.day;
  }
}

/// Aggregation modes supported by Data Centre charts.
enum ChartAggregation {
  avg('avg', 'Average'),
  sum('sum', 'Sum'),
  min('min', 'Min'),
  max('max', 'Max'),
  latest('latest', 'Latest'),
  count('count', 'Count');

  const ChartAggregation(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static ChartAggregation fromDb(String? raw) {
    for (final value in ChartAggregation.values) {
      if (value.dbValue == raw) {
        return value;
      }
    }
    return ChartAggregation.avg;
  }
}

/// Canonical zoom presets for the Birth-to-Future Life Timeline.
enum TimelineZoomLevel {
  decades('decades', 'Decades'),
  years('years', 'Years'),
  months('months', 'Months'),
  weeks('weeks', 'Weeks');

  const TimelineZoomLevel(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static TimelineZoomLevel fromDb(String? raw) {
    for (final value in TimelineZoomLevel.values) {
      if (value.dbValue == raw) {
        return value;
      }
    }
    return TimelineZoomLevel.decades;
  }
}

/// Toggleable entity layers rendered across the Timeline canvas and ledger.
enum TimelineLayer {
  chapters('chapters', 'Chapters'),
  milestones('milestones', 'Milestones'),
  appointments('appointments', 'Appts'),
  logs('logs', 'Logs'),
  journal('journal', 'Journal'),
  tasks('tasks', 'Tasks');

  const TimelineLayer(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static TimelineLayer? tryFromDb(String raw) {
    for (final value in TimelineLayer.values) {
      if (value.dbValue == raw) {
        return value;
      }
    }
    return null;
  }
}

/// Dynamic single-field predicate persisted inside [TableViewConfig].
@immutable
class TableFieldFilter {
  const TableFieldFilter({
    required this.fieldKey,
    required this.operator,
    this.value = '',
  });

  final String fieldKey;
  final TableFilterOperator operator;
  final String value;

  Map<String, Object?> toJson() => <String, Object?>{
        'fieldKey': fieldKey,
        'operator': operator.dbValue,
        if (operator.requiresValue) 'value': value,
      };

  static TableFieldFilter? tryFromJson(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final key = raw['fieldKey'];
    if (key is! String || key.trim().isEmpty) {
      return null;
    }
    final op = TableFilterOperator.fromDb(raw['operator'] as String?);
    final value = raw['value'] is String ? raw['value'] as String : '';
    return TableFieldFilter(
      fieldKey: key.trim(),
      operator: op,
      value: value,
    );
  }

  String toSummaryLabel() {
    if (!operator.requiresValue) {
      return '$fieldKey ${operator.label}';
    }
    return '$fieldKey ${operator.label} $value';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TableFieldFilter &&
            other.fieldKey == fieldKey &&
            other.operator == operator &&
            other.value == value;
  }

  @override
  int get hashCode => Object.hash(fieldKey, operator, value);
}

/// Persisted configuration for a `Data -> Tables` Saved View.
@immutable
class TableViewConfig {
  const TableViewConfig({
    this.schemaId,
    this.schemaSlug,
    this.searchQuery = '',
    this.dateRange = DateRangePreset.all,
    this.customStartIso,
    this.customEndIso,
    this.statusFilter,
    this.privacyFilter = PrivacyFilter.all,
    this.fieldFilter,
    this.sortColumnKey = 'logical_date',
    this.sortAscending = false,
  });

  final String? schemaId;
  final String? schemaSlug;
  final String searchQuery;
  final DateRangePreset dateRange;
  final String? customStartIso;
  final String? customEndIso;
  final String? statusFilter;
  final PrivacyFilter privacyFilter;
  final TableFieldFilter? fieldFilter;
  final String sortColumnKey;
  final bool sortAscending;

  int get activeFilterCount {
    var count = 0;
    if (searchQuery.trim().isNotEmpty) count += 1;
    if (dateRange != DateRangePreset.all) count += 1;
    if (statusFilter != null && statusFilter!.isNotEmpty) count += 1;
    if (privacyFilter != PrivacyFilter.all) count += 1;
    if (fieldFilter != null) count += 1;
    return count;
  }

  TableViewConfig copyWith({
    String? schemaId,
    bool clearSchemaId = false,
    String? schemaSlug,
    bool clearSchemaSlug = false,
    String? searchQuery,
    DateRangePreset? dateRange,
    String? customStartIso,
    bool clearCustomStartIso = false,
    String? customEndIso,
    bool clearCustomEndIso = false,
    String? statusFilter,
    bool clearStatusFilter = false,
    PrivacyFilter? privacyFilter,
    TableFieldFilter? fieldFilter,
    bool clearFieldFilter = false,
    String? sortColumnKey,
    bool? sortAscending,
  }) {
    return TableViewConfig(
      schemaId: clearSchemaId ? null : (schemaId ?? this.schemaId),
      schemaSlug: clearSchemaSlug ? null : (schemaSlug ?? this.schemaSlug),
      searchQuery: searchQuery ?? this.searchQuery,
      dateRange: dateRange ?? this.dateRange,
      customStartIso:
          clearCustomStartIso ? null : (customStartIso ?? this.customStartIso),
      customEndIso:
          clearCustomEndIso ? null : (customEndIso ?? this.customEndIso),
      statusFilter:
          clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      privacyFilter: privacyFilter ?? this.privacyFilter,
      fieldFilter: clearFieldFilter ? null : (fieldFilter ?? this.fieldFilter),
      sortColumnKey: sortColumnKey ?? this.sortColumnKey,
      sortAscending: sortAscending ?? this.sortAscending,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        if (schemaId != null) 'schemaId': schemaId,
        if (schemaSlug != null) 'schemaSlug': schemaSlug,
        if (searchQuery.trim().isNotEmpty) 'searchQuery': searchQuery.trim(),
        'dateRange': dateRange.dbValue,
        if (customStartIso != null) 'customStartIso': customStartIso,
        if (customEndIso != null) 'customEndIso': customEndIso,
        if (statusFilter != null && statusFilter!.isNotEmpty)
          'statusFilter': statusFilter,
        'privacyFilter': privacyFilter.dbValue,
        if (fieldFilter != null) 'fieldFilter': fieldFilter!.toJson(),
        'sortColumnKey': sortColumnKey,
        'sortAscending': sortAscending,
      };

  String toJsonString() => jsonEncode(toJson());

  String summaryLabel() {
    final parts = <String>[];
    if (schemaSlug != null && schemaSlug!.isNotEmpty) {
      parts.add(schemaSlug!);
    }
    if (dateRange != DateRangePreset.all) {
      parts.add(dateRange.label);
    }
    if (fieldFilter != null) {
      parts.add(fieldFilter!.toSummaryLabel());
    }
    if (statusFilter != null && statusFilter!.isNotEmpty) {
      parts.add(statusFilter!);
    }
    if (privacyFilter != PrivacyFilter.all) {
      parts.add(privacyFilter.label);
    }
    if (searchQuery.trim().isNotEmpty) {
      parts.add('"${searchQuery.trim()}"');
    }
    if (parts.isEmpty) {
      return 'All entries';
    }
    return parts.join(' · ');
  }

  static TableViewConfig? tryParseJson(String? rawJson) {
    final map = _decodeJsonMap(rawJson);
    if (map == null) {
      return null;
    }
    return TableViewConfig(
      schemaId: _asNonEmptyString(map['schemaId']),
      schemaSlug: _asNonEmptyString(map['schemaSlug']),
      searchQuery: map['searchQuery'] is String ? map['searchQuery'] as String : '',
      dateRange: DateRangePreset.fromDb(map['dateRange'] as String?),
      customStartIso: _normalizeIso(map['customStartIso'] as String?),
      customEndIso: _normalizeIso(map['customEndIso'] as String?),
      statusFilter: _asNonEmptyString(map['statusFilter']),
      privacyFilter: PrivacyFilter.fromDb(map['privacyFilter'] as String?),
      fieldFilter: TableFieldFilter.tryFromJson(map['fieldFilter']),
      sortColumnKey: _asNonEmptyString(map['sortColumnKey']) ?? 'logical_date',
      sortAscending: map['sortAscending'] is bool ? map['sortAscending'] as bool : false,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TableViewConfig &&
            other.schemaId == schemaId &&
            other.schemaSlug == schemaSlug &&
            other.searchQuery == searchQuery &&
            other.dateRange == dateRange &&
            other.customStartIso == customStartIso &&
            other.customEndIso == customEndIso &&
            other.statusFilter == statusFilter &&
            other.privacyFilter == privacyFilter &&
            other.fieldFilter == fieldFilter &&
            other.sortColumnKey == sortColumnKey &&
            other.sortAscending == sortAscending;
  }

  @override
  int get hashCode => Object.hash(
        schemaId,
        schemaSlug,
        searchQuery,
        dateRange,
        customStartIso,
        customEndIso,
        statusFilter,
        privacyFilter,
        fieldFilter,
        sortColumnKey,
        sortAscending,
      );
}

/// Persisted configuration for a `Data -> Charts` Saved View.
@immutable
class ChartViewConfig {
  const ChartViewConfig({
    this.chartKind = ChartKind.line,
    this.schemaId,
    this.schemaSlug,
    this.metricFieldKey,
    this.aggregation = ChartAggregation.avg,
    this.bucketInterval = ChartBucketInterval.day,
    this.dateRange = DateRangePreset.last30Days,
    this.customStartIso,
    this.customEndIso,
    this.barGroupByFieldKey,
    this.secondarySchemaId,
    this.secondarySchemaSlug,
    this.secondaryMetricFieldKey,
    this.secondaryAggregation = ChartAggregation.avg,
    this.correlationLagDays = 0,
  });

  final ChartKind chartKind;
  final String? schemaId;
  final String? schemaSlug;
  final String? metricFieldKey;
  final ChartAggregation aggregation;
  final ChartBucketInterval bucketInterval;
  final DateRangePreset dateRange;
  final String? customStartIso;
  final String? customEndIso;
  final String? barGroupByFieldKey;
  final String? secondarySchemaId;
  final String? secondarySchemaSlug;
  final String? secondaryMetricFieldKey;
  final ChartAggregation secondaryAggregation;
  final int correlationLagDays;

  ChartViewConfig copyWith({
    ChartKind? chartKind,
    String? schemaId,
    bool clearSchemaId = false,
    String? schemaSlug,
    bool clearSchemaSlug = false,
    String? metricFieldKey,
    bool clearMetricFieldKey = false,
    ChartAggregation? aggregation,
    ChartBucketInterval? bucketInterval,
    DateRangePreset? dateRange,
    String? customStartIso,
    bool clearCustomStartIso = false,
    String? customEndIso,
    bool clearCustomEndIso = false,
    String? barGroupByFieldKey,
    bool clearBarGroupByFieldKey = false,
    String? secondarySchemaId,
    bool clearSecondarySchemaId = false,
    String? secondarySchemaSlug,
    bool clearSecondarySchemaSlug = false,
    String? secondaryMetricFieldKey,
    bool clearSecondaryMetricFieldKey = false,
    ChartAggregation? secondaryAggregation,
    int? correlationLagDays,
  }) {
    return ChartViewConfig(
      chartKind: chartKind ?? this.chartKind,
      schemaId: clearSchemaId ? null : (schemaId ?? this.schemaId),
      schemaSlug: clearSchemaSlug ? null : (schemaSlug ?? this.schemaSlug),
      metricFieldKey:
          clearMetricFieldKey ? null : (metricFieldKey ?? this.metricFieldKey),
      aggregation: aggregation ?? this.aggregation,
      bucketInterval: bucketInterval ?? this.bucketInterval,
      dateRange: dateRange ?? this.dateRange,
      customStartIso:
          clearCustomStartIso ? null : (customStartIso ?? this.customStartIso),
      customEndIso:
          clearCustomEndIso ? null : (customEndIso ?? this.customEndIso),
      barGroupByFieldKey: clearBarGroupByFieldKey
          ? null
          : (barGroupByFieldKey ?? this.barGroupByFieldKey),
      secondarySchemaId: clearSecondarySchemaId
          ? null
          : (secondarySchemaId ?? this.secondarySchemaId),
      secondarySchemaSlug: clearSecondarySchemaSlug
          ? null
          : (secondarySchemaSlug ?? this.secondarySchemaSlug),
      secondaryMetricFieldKey: clearSecondaryMetricFieldKey
          ? null
          : (secondaryMetricFieldKey ?? this.secondaryMetricFieldKey),
      secondaryAggregation: secondaryAggregation ?? this.secondaryAggregation,
      correlationLagDays: correlationLagDays ?? this.correlationLagDays,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'chartKind': chartKind.dbValue,
        if (schemaId != null) 'schemaId': schemaId,
        if (schemaSlug != null) 'schemaSlug': schemaSlug,
        if (metricFieldKey != null) 'metricFieldKey': metricFieldKey,
        'aggregation': aggregation.dbValue,
        'bucketInterval': bucketInterval.dbValue,
        'dateRange': dateRange.dbValue,
        if (customStartIso != null) 'customStartIso': customStartIso,
        if (customEndIso != null) 'customEndIso': customEndIso,
        if (barGroupByFieldKey != null)
          'barGroupByFieldKey': barGroupByFieldKey,
        if (secondarySchemaId != null) 'secondarySchemaId': secondarySchemaId,
        if (secondarySchemaSlug != null)
          'secondarySchemaSlug': secondarySchemaSlug,
        if (secondaryMetricFieldKey != null)
          'secondaryMetricFieldKey': secondaryMetricFieldKey,
        'secondaryAggregation': secondaryAggregation.dbValue,
        if (correlationLagDays != 0) 'correlationLagDays': correlationLagDays,
      };

  String toJsonString() => jsonEncode(toJson());

  String summaryLabel() {
    if (chartKind == ChartKind.correlation) {
      final a = '${schemaSlug ?? 'Series A'}.${metricFieldKey ?? 'value'}';
      final b =
          '${secondarySchemaSlug ?? 'Series B'}.${secondaryMetricFieldKey ?? 'value'}';
      final lag = correlationLagDays == 0 ? '' : ' · lag ${correlationLagDays}d';
      return 'Compare · $a vs $b (${dateRange.label})$lag';
    }
    final parts = <String>[chartKind.label];
    if (schemaSlug != null && schemaSlug!.isNotEmpty) {
      final metric = metricFieldKey != null ? '.$metricFieldKey' : '';
      parts.add('$schemaSlug$metric');
    }
    parts.add(aggregation.label);
    parts.add(dateRange.label);
    return parts.join(' · ');
  }

  static ChartViewConfig? tryParseJson(String? rawJson) {
    final map = _decodeJsonMap(rawJson);
    if (map == null) {
      return null;
    }
    final lagRaw = map['correlationLagDays'];
    final lag = lagRaw is num && lagRaw.isFinite ? lagRaw.round() : 0;
    return ChartViewConfig(
      chartKind: ChartKind.fromDb(map['chartKind'] as String?),
      schemaId: _asNonEmptyString(map['schemaId']),
      schemaSlug: _asNonEmptyString(map['schemaSlug']),
      metricFieldKey: _asNonEmptyString(map['metricFieldKey']),
      aggregation: ChartAggregation.fromDb(map['aggregation'] as String?),
      bucketInterval:
          ChartBucketInterval.fromDb(map['bucketInterval'] as String?),
      dateRange: DateRangePreset.fromDb(map['dateRange'] as String?),
      customStartIso: _normalizeIso(map['customStartIso'] as String?),
      customEndIso: _normalizeIso(map['customEndIso'] as String?),
      barGroupByFieldKey: _asNonEmptyString(map['barGroupByFieldKey']),
      secondarySchemaId: _asNonEmptyString(map['secondarySchemaId']),
      secondarySchemaSlug: _asNonEmptyString(map['secondarySchemaSlug']),
      secondaryMetricFieldKey: _asNonEmptyString(map['secondaryMetricFieldKey']),
      secondaryAggregation:
          ChartAggregation.fromDb(map['secondaryAggregation'] as String?),
      correlationLagDays: lag.clamp(-14, 14),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ChartViewConfig &&
            other.chartKind == chartKind &&
            other.schemaId == schemaId &&
            other.schemaSlug == schemaSlug &&
            other.metricFieldKey == metricFieldKey &&
            other.aggregation == aggregation &&
            other.bucketInterval == bucketInterval &&
            other.dateRange == dateRange &&
            other.customStartIso == customStartIso &&
            other.customEndIso == customEndIso &&
            other.barGroupByFieldKey == barGroupByFieldKey &&
            other.secondarySchemaId == secondarySchemaId &&
            other.secondarySchemaSlug == secondarySchemaSlug &&
            other.secondaryMetricFieldKey == secondaryMetricFieldKey &&
            other.secondaryAggregation == secondaryAggregation &&
            other.correlationLagDays == correlationLagDays;
  }

  @override
  int get hashCode => Object.hash(
        chartKind,
        schemaId,
        schemaSlug,
        metricFieldKey,
        aggregation,
        bucketInterval,
        dateRange,
        customStartIso,
        customEndIso,
        barGroupByFieldKey,
        secondarySchemaId,
        secondarySchemaSlug,
        secondaryMetricFieldKey,
        secondaryAggregation,
        correlationLagDays,
      );
}

/// Default set of enabled layers on the Birth-to-Future Life Timeline.
const Set<TimelineLayer> kDefaultTimelineLayers = <TimelineLayer>{
  TimelineLayer.chapters,
  TimelineLayer.milestones,
  TimelineLayer.appointments,
  TimelineLayer.logs,
  TimelineLayer.journal,
  TimelineLayer.tasks,
};

/// Persisted configuration for a `Data -> Timeline` Saved View.
@immutable
class TimelineViewConfig {
  const TimelineViewConfig({
    this.zoomLevel = TimelineZoomLevel.decades,
    this.enabledLayers = kDefaultTimelineLayers,
    this.schemaFilterId,
    this.schemaFilterSlug,
    this.searchQuery = '',
    this.syncLedgerToViewport = true,
    this.newestFirst = true,
    this.focusDateIso,
  });

  final TimelineZoomLevel zoomLevel;
  final Set<TimelineLayer> enabledLayers;
  final String? schemaFilterId;
  final String? schemaFilterSlug;
  final String searchQuery;
  final bool syncLedgerToViewport;
  final bool newestFirst;
  final String? focusDateIso;

  TimelineViewConfig copyWith({
    TimelineZoomLevel? zoomLevel,
    Set<TimelineLayer>? enabledLayers,
    String? schemaFilterId,
    bool clearSchemaFilterId = false,
    String? schemaFilterSlug,
    bool clearSchemaFilterSlug = false,
    String? searchQuery,
    bool? syncLedgerToViewport,
    bool? newestFirst,
    String? focusDateIso,
    bool clearFocusDateIso = false,
  }) {
    return TimelineViewConfig(
      zoomLevel: zoomLevel ?? this.zoomLevel,
      enabledLayers: enabledLayers ?? this.enabledLayers,
      schemaFilterId:
          clearSchemaFilterId ? null : (schemaFilterId ?? this.schemaFilterId),
      schemaFilterSlug: clearSchemaFilterSlug
          ? null
          : (schemaFilterSlug ?? this.schemaFilterSlug),
      searchQuery: searchQuery ?? this.searchQuery,
      syncLedgerToViewport: syncLedgerToViewport ?? this.syncLedgerToViewport,
      newestFirst: newestFirst ?? this.newestFirst,
      focusDateIso:
          clearFocusDateIso ? null : (focusDateIso ?? this.focusDateIso),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'zoomLevel': zoomLevel.dbValue,
        'enabledLayers': enabledLayers.map((l) => l.dbValue).toList()..sort(),
        if (schemaFilterId != null) 'schemaFilterId': schemaFilterId,
        if (schemaFilterSlug != null) 'schemaFilterSlug': schemaFilterSlug,
        if (searchQuery.trim().isNotEmpty) 'searchQuery': searchQuery.trim(),
        'syncLedgerToViewport': syncLedgerToViewport,
        'newestFirst': newestFirst,
        if (focusDateIso != null) 'focusDateIso': focusDateIso,
      };

  String toJsonString() => jsonEncode(toJson());

  String summaryLabel() {
    final parts = <String>[
      zoomLevel.label,
      '${enabledLayers.length} layers',
    ];
    if (schemaFilterSlug != null && schemaFilterSlug!.isNotEmpty) {
      parts.add(schemaFilterSlug!);
    }
    if (searchQuery.trim().isNotEmpty) {
      parts.add('"${searchQuery.trim()}"');
    }
    if (!syncLedgerToViewport) {
      parts.add('Full feed');
    }
    return parts.join(' · ');
  }

  static TimelineViewConfig? tryParseJson(String? rawJson) {
    final map = _decodeJsonMap(rawJson);
    if (map == null) {
      return null;
    }
    Set<TimelineLayer> layers = kDefaultTimelineLayers;
    final rawLayers = map['enabledLayers'];
    if (rawLayers is List) {
      final parsed = <TimelineLayer>{};
      for (final item in rawLayers) {
        if (item is String) {
          final layer = TimelineLayer.tryFromDb(item);
          if (layer != null) {
            parsed.add(layer);
          }
        }
      }
      if (parsed.isNotEmpty) {
        layers = parsed;
      }
    }
    return TimelineViewConfig(
      zoomLevel: TimelineZoomLevel.fromDb(map['zoomLevel'] as String?),
      enabledLayers: layers,
      schemaFilterId: _asNonEmptyString(map['schemaFilterId']),
      schemaFilterSlug: _asNonEmptyString(map['schemaFilterSlug']),
      searchQuery: map['searchQuery'] is String ? map['searchQuery'] as String : '',
      syncLedgerToViewport: map['syncLedgerToViewport'] is bool
          ? map['syncLedgerToViewport'] as bool
          : true,
      newestFirst:
          map['newestFirst'] is bool ? map['newestFirst'] as bool : true,
      focusDateIso: _normalizeIso(map['focusDateIso'] as String?),
    );
  }

  @override
  bool operator ==(Object other) {
    const setEq = SetEquality<TimelineLayer>();
    return identical(this, other) ||
        other is TimelineViewConfig &&
            other.zoomLevel == zoomLevel &&
            setEq.equals(other.enabledLayers, enabledLayers) &&
            other.schemaFilterId == schemaFilterId &&
            other.schemaFilterSlug == schemaFilterSlug &&
            other.searchQuery == searchQuery &&
            other.syncLedgerToViewport == syncLedgerToViewport &&
            other.newestFirst == newestFirst &&
            other.focusDateIso == focusDateIso;
  }

  @override
  int get hashCode {
    const setEq = SetEquality<TimelineLayer>();
    return Object.hash(
      zoomLevel,
      setEq.hash(enabledLayers),
      schemaFilterId,
      schemaFilterSlug,
      searchQuery,
      syncLedgerToViewport,
      newestFirst,
      focusDateIso,
    );
  }
}

/// Decoded presentation wrapper around a persisted [SavedView] row.
@immutable
class SavedViewItem {
  const SavedViewItem({
    required this.row,
    required this.kind,
    required this.summary,
    this.tableConfig,
    this.chartConfig,
    this.timelineConfig,
  });

  factory SavedViewItem.fromRow(SavedView row) {
    final kind = SavedViewKind.fromDb(row.viewKind);
    return switch (kind) {
      SavedViewKind.table => () {
          final cfg =
              TableViewConfig.tryParseJson(row.configJson) ?? const TableViewConfig();
          return SavedViewItem(
            row: row,
            kind: kind,
            tableConfig: cfg,
            summary: cfg.summaryLabel(),
          );
        }(),
      SavedViewKind.chart => () {
          final cfg =
              ChartViewConfig.tryParseJson(row.configJson) ?? const ChartViewConfig();
          return SavedViewItem(
            row: row,
            kind: kind,
            chartConfig: cfg,
            summary: cfg.summaryLabel(),
          );
        }(),
      SavedViewKind.timeline => () {
          final cfg = TimelineViewConfig.tryParseJson(row.configJson) ??
              const TimelineViewConfig();
          return SavedViewItem(
            row: row,
            kind: kind,
            timelineConfig: cfg,
            summary: cfg.summaryLabel(),
          );
        }(),
    };
  }

  final SavedView row;
  final SavedViewKind kind;
  final TableViewConfig? tableConfig;
  final ChartViewConfig? chartConfig;
  final TimelineViewConfig? timelineConfig;
  final String summary;

  String get id => row.id;
  String get name => row.name;
}

Map<String, Object?>? _decodeJsonMap(String? rawJson) {
  if (rawJson == null || rawJson.trim().isEmpty) {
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

String? _asNonEmptyString(Object? raw) {
  if (raw is! String) {
    return null;
  }
  final trimmed = raw.trim();
  return trimmed.isEmpty ? null : trimmed;
}

String? _normalizeIso(String? raw) {
  final value = _asNonEmptyString(raw);
  if (value == null) {
    return null;
  }
  return LogicalDate.tryParse(value)?.toIsoString();
}
