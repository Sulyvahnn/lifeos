import 'dart:math' as math;

import 'package:meta/meta.dart';

import '../../../core/time/logical_date.dart';
import '../../atlas/domain/atlas_models.dart';
import '../../log_nodes/domain/log_schema_models.dart';
import 'saved_view_models.dart';

/// Synthetic metric key counting matching entries so non-numeric schemas
/// (such as Appointment) remain chartable.
const String kEntryCountMetricKey = '__count__';

const List<String> _monthShort = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Selectable numeric or synthetic count metric derived from a [LogSchemaBundle].
@immutable
class NumericMetricOption {
  const NumericMetricOption({
    required this.schemaId,
    required this.schemaSlug,
    required this.schemaName,
    required this.fieldKey,
    required this.label,
    this.unit,
    required this.fieldType,
    required this.defaultAggregation,
    this.isSyntheticCount = false,
  });

  final String schemaId;
  final String schemaSlug;
  final String schemaName;
  final String fieldKey;
  final String label;
  final String? unit;
  final LogFieldType fieldType;
  final ChartAggregation defaultAggregation;
  final bool isSyntheticCount;

  String get qualifiedKey => '$schemaId:$fieldKey';
}

/// Aggregated bucket along a time-series axis.
@immutable
class AnalyticsBucketPoint {
  const AnalyticsBucketPoint({
    required this.bucketKey,
    required this.label,
    required this.startIso,
    required this.endIso,
    required this.value,
    required this.count,
    required this.min,
    required this.max,
  });

  final String bucketKey;
  final String label;
  final String startIso;
  final String endIso;
  final double value;
  final int count;
  final double min;
  final double max;
}

/// Summary KPI strip computed over matched chart entries.
@immutable
class AnalyticsKpiSummary {
  const AnalyticsKpiSummary({
    required this.latest,
    required this.average,
    required this.total,
    required this.min,
    required this.max,
    required this.entryCount,
    required this.activeDays,
    this.unit,
  });

  final double? latest;
  final double? average;
  final double? total;
  final double? min;
  final double? max;
  final int entryCount;
  final int activeDays;
  final String? unit;

  static const AnalyticsKpiSummary empty = AnalyticsKpiSummary(
    latest: null,
    average: null,
    total: null,
    min: null,
    max: null,
    entryCount: 0,
    activeDays: 0,
  );
}

/// Complete time-series dataset for line/bar/overlay charts.
@immutable
class TimeSeriesResult {
  const TimeSeriesResult({
    required this.points,
    required this.movingAverage,
    required this.kpi,
    this.unit,
    required this.metricLabel,
  });

  final List<AnalyticsBucketPoint> points;
  final List<double?> movingAverage;
  final AnalyticsKpiSummary kpi;
  final String? unit;
  final String metricLabel;

  bool get isEmpty => points.isEmpty;
}

/// Aggregated category bar datum grouped by a `select` field.
@immutable
class CategoryBarPoint {
  const CategoryBarPoint({
    required this.category,
    required this.value,
    required this.count,
  });

  final String category;
  final double value;
  final int count;
}

/// One day cell inside a Monday-aligned calendar heatmap.
@immutable
class HeatmapCell {
  const HeatmapCell({
    required this.date,
    required this.isoDate,
    required this.value,
    required this.count,
    required this.intensityLevel,
  });

  final LogicalDate date;
  final String isoDate;
  final double? value;
  final int count;

  /// Discrete intensity bucket `0..4`.
  final int intensityLevel;
}

/// Complete calendar heatmap matrix (`weekCount` columns × 7 Monday–Sunday rows).
@immutable
class HeatmapGridData {
  const HeatmapGridData({
    required this.startDate,
    required this.endDate,
    required this.weekCount,
    required this.cells,
    required this.minNonZero,
    required this.maxValue,
    required this.totalActiveDays,
    this.unit,
  });

  final LogicalDate startDate;
  final LogicalDate endDate;
  final int weekCount;
  final List<HeatmapCell> cells;
  final double minNonZero;
  final double maxValue;
  final int totalActiveDays;
  final String? unit;
}

/// Paired `(x, y)` daily values for dual-series correlation analysis.
@immutable
class CorrelationPairPoint {
  const CorrelationPairPoint({
    required this.primaryDateIso,
    required this.secondaryDateIso,
    required this.xValue,
    required this.yValue,
  });

  final String primaryDateIso;
  final String secondaryDateIso;
  final double xValue;
  final double yValue;
}

/// Result of correlating two daily metric series with optional day lag.
@immutable
class CorrelationResult {
  const CorrelationResult({
    required this.points,
    required this.pearsonR,
    required this.slope,
    required this.intercept,
    required this.sampleSize,
    required this.strengthLabel,
    required this.primaryKpi,
    required this.secondaryKpi,
    required this.primarySeries,
    required this.secondarySeries,
    this.primaryUnit,
    this.secondaryUnit,
  });

  final List<CorrelationPairPoint> points;
  final double? pearsonR;
  final double? slope;
  final double? intercept;
  final int sampleSize;
  final String strengthLabel;
  final AnalyticsKpiSummary primaryKpi;
  final AnalyticsKpiSummary secondaryKpi;
  final TimeSeriesResult primarySeries;
  final TimeSeriesResult secondarySeries;
  final String? primaryUnit;
  final String? secondaryUnit;
}

/// Discovers all chartable numeric fields on [bundle] plus trailing synthetic
/// `Entry Count` (`__count__`).
List<NumericMetricOption> discoverMetricOptions(LogSchemaBundle bundle) {
  final options = <NumericMetricOption>[];
  final def = bundle.definition;
  final defaultAgg = _mapSchemaDefaultAggregation(def?.aggregation);

  if (def != null) {
    for (final field in def.activeFields) {
      if (!field.type.isNumericCompatible) {
        continue;
      }
      final preferredAgg = field.key == def.defaultChartMetric
          ? defaultAgg
          : _defaultAggForFieldType(field.type);
      options.add(
        NumericMetricOption(
          schemaId: bundle.schema.id,
          schemaSlug: bundle.schema.slug,
          schemaName: bundle.schema.name,
          fieldKey: field.key,
          label: field.label,
          unit: field.unit,
          fieldType: field.type,
          defaultAggregation: preferredAgg,
        ),
      );
    }
  }

  options.add(
    NumericMetricOption(
      schemaId: bundle.schema.id,
      schemaSlug: bundle.schema.slug,
      schemaName: bundle.schema.name,
      fieldKey: kEntryCountMetricKey,
      label: 'Entry Count',
      fieldType: LogFieldType.number,
      defaultAggregation: ChartAggregation.count,
      isSyntheticCount: true,
    ),
  );
  return options;
}

/// Extracts a finite numeric value for [fieldKey] from [payload], returning
/// `1.0` for [kEntryCountMetricKey].
double? extractNumericMetricValue(
  Map<String, Object?> payload,
  String fieldKey,
) {
  if (fieldKey == kEntryCountMetricKey) {
    return 1.0;
  }
  final raw = payload[fieldKey];
  if (raw == null) {
    return null;
  }
  if (raw is num) {
    final d = raw.toDouble();
    return d.isFinite ? d : null;
  }
  if (raw is bool) {
    return raw ? 1.0 : 0.0;
  }
  if (raw is Map) {
    final inner = raw['value'];
    if (inner is num) {
      final d = inner.toDouble();
      return d.isFinite ? d : null;
    }
    if (inner is String) {
      final parsed = double.tryParse(inner.trim());
      return (parsed != null && parsed.isFinite) ? parsed : null;
    }
    return null;
  }
  if (raw is String) {
    final parsed = double.tryParse(raw.trim());
    return (parsed != null && parsed.isFinite) ? parsed : null;
  }
  return null;
}

/// Computes bucketed time-series analytics excluding soft-deleted, canceled,
/// and encrypted entries.
TimeSeriesResult computeTimeSeries({
  required List<LogNodeEntryView> entries,
  required String schemaId,
  required String fieldKey,
  required String metricLabel,
  String? unit,
  required ChartAggregation aggregation,
  required ChartBucketInterval interval,
  required DateRangePreset dateRange,
  required LogicalDate today,
  String? customStartIso,
  String? customEndIso,
}) {
  final bounds = dateRange.resolveBounds(
    today,
    customStartIso: customStartIso,
    customEndIso: customEndIso,
  );
  final startIso = bounds.startIso;
  final endIso = bounds.endIso;

  final buckets = <String, _BucketAccumulator>{};
  final rawSamples = <({String iso, int ts, String id, double value})>[];
  final activeDays = <String>{};
  String? resolvedUnit = unit;

  for (final entry in entries) {
    final node = entry.node;
    if (node.deletedAtUtc != null ||
        node.status == 'canceled' ||
        entry.isEncrypted ||
        node.schemaId != schemaId) {
      continue;
    }
    if (startIso != null && node.logicalDate.compareTo(startIso) < 0) {
      continue;
    }
    if (endIso != null && node.logicalDate.compareTo(endIso) > 0) {
      continue;
    }
    final value = extractNumericMetricValue(entry.payload, fieldKey);
    if (value == null) {
      continue;
    }
    if (resolvedUnit == null && fieldKey != kEntryCountMetricKey) {
      final raw = entry.payload[fieldKey];
      if (raw is Map && raw['unit'] is String) {
        final candidate = (raw['unit'] as String).trim();
        if (candidate.isNotEmpty) {
          resolvedUnit = candidate;
        }
      }
    }

    final logicalDate = LogicalDate.tryParse(node.logicalDate);
    if (logicalDate == null) {
      continue;
    }
    activeDays.add(node.logicalDate);
    rawSamples.add(
      (iso: node.logicalDate, ts: node.occurredAtUtc, id: node.id, value: value),
    );

    final bucketMeta = _bucketMetaFor(logicalDate, interval);
    final acc = buckets.putIfAbsent(
      bucketMeta.key,
      () => _BucketAccumulator(
        key: bucketMeta.key,
        label: bucketMeta.label,
        startIso: bucketMeta.startIso,
        endIso: bucketMeta.endIso,
      ),
    );
    acc.add(value: value, ts: node.occurredAtUtc, id: node.id);
  }

  final sortedKeys = buckets.keys.toList()..sort();
  final points = <AnalyticsBucketPoint>[
    for (final key in sortedKeys) buckets[key]!.toPoint(aggregation),
  ];

  // 3-bucket trailing moving average.
  final movingAverage = <double?>[];
  for (var i = 0; i < points.length; i++) {
    final startIdx = math.max(0, i - 2);
    var sum = 0.0;
    var count = 0;
    for (var j = startIdx; j <= i; j++) {
      sum += points[j].value;
      count += 1;
    }
    movingAverage.add(count == 0 ? null : sum / count);
  }

  if (rawSamples.isEmpty) {
    return TimeSeriesResult(
      points: const <AnalyticsBucketPoint>[],
      movingAverage: const <double?>[],
      kpi: AnalyticsKpiSummary.empty,
      unit: fieldKey == kEntryCountMetricKey ? null : resolvedUnit,
      metricLabel: metricLabel,
    );
  }

  rawSamples.sort((a, b) {
    final isoCmp = a.iso.compareTo(b.iso);
    if (isoCmp != 0) return isoCmp;
    final tsCmp = a.ts.compareTo(b.ts);
    if (tsCmp != 0) return tsCmp;
    return a.id.compareTo(b.id);
  });

  var total = 0.0;
  var minVal = double.infinity;
  var maxVal = double.negativeInfinity;
  for (final s in rawSamples) {
    total += s.value;
    if (s.value < minVal) minVal = s.value;
    if (s.value > maxVal) maxVal = s.value;
  }

  final kpi = AnalyticsKpiSummary(
    latest: rawSamples.last.value,
    average: total / rawSamples.length,
    total: total,
    min: minVal,
    max: maxVal,
    entryCount: rawSamples.length,
    activeDays: activeDays.length,
    unit: fieldKey == kEntryCountMetricKey ? null : resolvedUnit,
  );

  return TimeSeriesResult(
    points: points,
    movingAverage: movingAverage,
    kpi: kpi,
    unit: fieldKey == kEntryCountMetricKey ? null : resolvedUnit,
    metricLabel: metricLabel,
  );
}

/// Computes category totals/averages grouped by a `select` field.
List<CategoryBarPoint> computeCategoryBarSeries({
  required List<LogNodeEntryView> entries,
  required String schemaId,
  required String metricFieldKey,
  required String groupByFieldKey,
  required ChartAggregation aggregation,
  required DateRangePreset dateRange,
  required LogicalDate today,
  String? customStartIso,
  String? customEndIso,
}) {
  final bounds = dateRange.resolveBounds(
    today,
    customStartIso: customStartIso,
    customEndIso: customEndIso,
  );
  final startIso = bounds.startIso;
  final endIso = bounds.endIso;

  final groups = <String, _BucketAccumulator>{};
  for (final entry in entries) {
    final node = entry.node;
    if (node.deletedAtUtc != null ||
        node.status == 'canceled' ||
        entry.isEncrypted ||
        node.schemaId != schemaId) {
      continue;
    }
    if (startIso != null && node.logicalDate.compareTo(startIso) < 0) {
      continue;
    }
    if (endIso != null && node.logicalDate.compareTo(endIso) > 0) {
      continue;
    }
    final value = extractNumericMetricValue(entry.payload, metricFieldKey);
    if (value == null) {
      continue;
    }
    final rawGroup = entry.payload[groupByFieldKey];
    final category = (rawGroup is String && rawGroup.trim().isNotEmpty)
        ? rawGroup.trim()
        : 'Unspecified';
    final acc = groups.putIfAbsent(
      category,
      () => _BucketAccumulator(
        key: category,
        label: category,
        startIso: node.logicalDate,
        endIso: node.logicalDate,
      ),
    );
    acc.add(value: value, ts: node.occurredAtUtc, id: node.id);
  }

  final results = <CategoryBarPoint>[
    for (final entry in groups.entries)
      CategoryBarPoint(
        category: entry.key,
        value: entry.value.aggregate(aggregation),
        count: entry.value.count,
      ),
  ];
  results.sort((a, b) {
    final valCmp = b.value.compareTo(a.value);
    if (valCmp != 0) return valCmp;
    return a.category.toLowerCase().compareTo(b.category.toLowerCase());
  });
  return results;
}

/// Builds a Monday-aligned calendar heatmap covering [weeks] ending on the
/// week containing [today].
HeatmapGridData computeCalendarHeatmap({
  required List<LogNodeEntryView> entries,
  required String schemaId,
  required String fieldKey,
  String? unit,
  required ChartAggregation aggregation,
  required LogicalDate today,
  int weeks = 16,
}) {
  final effectiveWeeks = weeks.clamp(4, 52);
  // Monday-aligned start week.
  final daysFromMonday = today.weekday - 1;
  final currentWeekMonday = today.addDays(-daysFromMonday);
  final startDate = currentWeekMonday.addDays(-(effectiveWeeks - 1) * 7);
  final endDate = currentWeekMonday.addDays(6);
  final startIso = startDate.toIsoString();
  final endIso = endDate.toIsoString();

  final byDay = <String, _BucketAccumulator>{};
  String? resolvedUnit = unit;
  for (final entry in entries) {
    final node = entry.node;
    if (node.deletedAtUtc != null ||
        node.status == 'canceled' ||
        entry.isEncrypted ||
        node.schemaId != schemaId) {
      continue;
    }
    if (node.logicalDate.compareTo(startIso) < 0 ||
        node.logicalDate.compareTo(endIso) > 0) {
      continue;
    }
    final value = extractNumericMetricValue(entry.payload, fieldKey);
    if (value == null) {
      continue;
    }
    if (resolvedUnit == null && fieldKey != kEntryCountMetricKey) {
      final raw = entry.payload[fieldKey];
      if (raw is Map && raw['unit'] is String) {
        final candidate = (raw['unit'] as String).trim();
        if (candidate.isNotEmpty) {
          resolvedUnit = candidate;
        }
      }
    }
    final acc = byDay.putIfAbsent(
      node.logicalDate,
      () => _BucketAccumulator(
        key: node.logicalDate,
        label: node.logicalDate,
        startIso: node.logicalDate,
        endIso: node.logicalDate,
      ),
    );
    acc.add(value: value, ts: node.occurredAtUtc, id: node.id);
  }

  final rawValues = <double>[];
  for (final acc in byDay.values) {
    final v = acc.aggregate(aggregation);
    if (v > 0) {
      rawValues.add(v);
    }
  }
  rawValues.sort();

  final minNonZero = rawValues.isEmpty ? 0.0 : rawValues.first;
  final maxValue = rawValues.isEmpty ? 0.0 : rawValues.last;

  final cells = <HeatmapCell>[];
  var totalActiveDays = 0;
  final totalCells = effectiveWeeks * 7;
  for (var i = 0; i < totalCells; i++) {
    final date = startDate.addDays(i);
    final iso = date.toIsoString();
    final acc = byDay[iso];
    if (acc == null) {
      cells.add(
        HeatmapCell(
          date: date,
          isoDate: iso,
          value: null,
          count: 0,
          intensityLevel: 0,
        ),
      );
      continue;
    }
    totalActiveDays += 1;
    final val = acc.aggregate(aggregation);
    final level = _intensityLevel(val, rawValues);
    cells.add(
      HeatmapCell(
        date: date,
        isoDate: iso,
        value: val,
        count: acc.count,
        intensityLevel: level,
      ),
    );
  }

  return HeatmapGridData(
    startDate: startDate,
    endDate: endDate,
    weekCount: effectiveWeeks,
    cells: cells,
    minNonZero: minNonZero,
    maxValue: maxValue,
    totalActiveDays: totalActiveDays,
    unit: fieldKey == kEntryCountMetricKey ? null : resolvedUnit,
  );
}

/// Computes dual-series daily alignment, Pearson `r`, and OLS regression line.
/// Positive [lagDays] aligns Series A on day `D` with Series B on `D + lagDays`.
CorrelationResult computeDualSeriesCorrelation({
  required List<LogNodeEntryView> entries,
  required String primarySchemaId,
  required String primaryFieldKey,
  required String primaryLabel,
  String? primaryUnit,
  required ChartAggregation primaryAggregation,
  required String secondarySchemaId,
  required String secondaryFieldKey,
  required String secondaryLabel,
  String? secondaryUnit,
  required ChartAggregation secondaryAggregation,
  required DateRangePreset dateRange,
  required LogicalDate today,
  int lagDays = 0,
  String? customStartIso,
  String? customEndIso,
}) {
  final primarySeries = computeTimeSeries(
    entries: entries,
    schemaId: primarySchemaId,
    fieldKey: primaryFieldKey,
    metricLabel: primaryLabel,
    unit: primaryUnit,
    aggregation: primaryAggregation,
    interval: ChartBucketInterval.day,
    dateRange: dateRange,
    today: today,
    customStartIso: customStartIso,
    customEndIso: customEndIso,
  );
  final secondarySeries = computeTimeSeries(
    entries: entries,
    schemaId: secondarySchemaId,
    fieldKey: secondaryFieldKey,
    metricLabel: secondaryLabel,
    unit: secondaryUnit,
    aggregation: secondaryAggregation,
    interval: ChartBucketInterval.day,
    dateRange: dateRange,
    today: today,
    customStartIso: customStartIso,
    customEndIso: customEndIso,
  );

  final secondaryByIso = <String, AnalyticsBucketPoint>{
    for (final pt in secondarySeries.points) pt.startIso: pt,
  };

  final pairs = <CorrelationPairPoint>[];
  for (final ptA in primarySeries.points) {
    final dateA = LogicalDate.tryParse(ptA.startIso);
    if (dateA == null) {
      continue;
    }
    final targetIsoB =
        lagDays == 0 ? ptA.startIso : dateA.addDays(lagDays).toIsoString();
    final ptB = secondaryByIso[targetIsoB];
    if (ptB != null) {
      pairs.add(
        CorrelationPairPoint(
          primaryDateIso: ptA.startIso,
          secondaryDateIso: ptB.startIso,
          xValue: ptA.value,
          yValue: ptB.value,
        ),
      );
    }
  }

  double? pearsonR;
  double? slope;
  double? intercept;

  if (pairs.length >= 2) {
    final n = pairs.length;
    var sumX = 0.0;
    var sumY = 0.0;
    for (final p in pairs) {
      sumX += p.xValue;
      sumY += p.yValue;
    }
    final meanX = sumX / n;
    final meanY = sumY / n;

    var cov = 0.0;
    var varX = 0.0;
    var varY = 0.0;
    for (final p in pairs) {
      final dx = p.xValue - meanX;
      final dy = p.yValue - meanY;
      cov += dx * dy;
      varX += dx * dx;
      varY += dy * dy;
    }

    if (varX > 1e-12 && varY > 1e-12) {
      final r = cov / math.sqrt(varX * varY);
      if (r.isFinite) {
        pearsonR = r.clamp(-1.0, 1.0);
        slope = cov / varX;
        intercept = meanY - slope * meanX;
      }
    }
  }

  return CorrelationResult(
    points: pairs,
    pearsonR: pearsonR,
    slope: slope,
    intercept: intercept,
    sampleSize: pairs.length,
    strengthLabel: _correlationStrengthLabel(pairs.length, pearsonR),
    primaryKpi: primarySeries.kpi,
    secondaryKpi: secondarySeries.kpi,
    primarySeries: primarySeries,
    secondarySeries: secondarySeries,
    primaryUnit: primarySeries.unit,
    secondaryUnit: secondarySeries.unit,
  );
}

String _correlationStrengthLabel(int n, double? r) {
  if (n < 3) {
    return 'Need 3+ paired days';
  }
  if (r == null || !r.isFinite) {
    return 'No variance yet';
  }
  final absR = r.abs();
  final dir = r >= 0 ? 'positive' : 'negative';
  if (absR >= 0.7) return 'Strong $dir';
  if (absR >= 0.4) return 'Moderate $dir';
  if (absR >= 0.2) return 'Weak $dir';
  return 'Minimal correlation';
}

int _intensityLevel(double value, List<double> sortedNonZero) {
  if (value <= 0 || sortedNonZero.isEmpty) {
    return 0;
  }
  if (sortedNonZero.length == 1) {
    return 4;
  }
  final q1 = _quantile(sortedNonZero, 0.25);
  final q2 = _quantile(sortedNonZero, 0.50);
  final q3 = _quantile(sortedNonZero, 0.75);
  if (value <= q1) return 1;
  if (value <= q2) return 2;
  if (value <= q3) return 3;
  return 4;
}

double _quantile(List<double> sorted, double q) {
  if (sorted.isEmpty) return 0;
  final pos = (sorted.length - 1) * q;
  final base = pos.floor();
  final rest = pos - base;
  if (base + 1 < sorted.length) {
    return sorted[base] + rest * (sorted[base + 1] - sorted[base]);
  }
  return sorted[base];
}

ChartAggregation _mapSchemaDefaultAggregation(MetricAggregation? agg) {
  return switch (agg) {
    MetricAggregation.sum => ChartAggregation.sum,
    MetricAggregation.avg => ChartAggregation.avg,
    MetricAggregation.latest => ChartAggregation.latest,
    MetricAggregation.count => ChartAggregation.count,
    null => ChartAggregation.avg,
  };
}

ChartAggregation _defaultAggForFieldType(LogFieldType type) {
  return switch (type) {
    LogFieldType.rating => ChartAggregation.avg,
    LogFieldType.boolean => ChartAggregation.sum,
    LogFieldType.durationMin => ChartAggregation.sum,
    _ => ChartAggregation.avg,
  };
}

({String key, String label, String startIso, String endIso}) _bucketMetaFor(
  LogicalDate date,
  ChartBucketInterval interval,
) {
  switch (interval) {
    case ChartBucketInterval.day:
      final iso = date.toIsoString();
      return (
        key: iso,
        label: '${_monthShort[date.month - 1]} ${date.day}',
        startIso: iso,
        endIso: iso,
      );
    case ChartBucketInterval.week:
      final monday = date.addDays(-(date.weekday - 1));
      final sunday = monday.addDays(6);
      final iso = monday.toIsoString();
      return (
        key: iso,
        label: '${_monthShort[monday.month - 1]} ${monday.day}',
        startIso: iso,
        endIso: sunday.toIsoString(),
      );
    case ChartBucketInterval.month:
      final first = LogicalDate(date.year, date.month, 1);
      final last = LogicalDate(date.year, date.month, date.daysInMonth);
      final ym =
          '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}';
      return (
        key: ym,
        label: '${_monthShort[date.month - 1]} ${date.year % 100}',
        startIso: first.toIsoString(),
        endIso: last.toIsoString(),
      );
  }
}

class _BucketAccumulator {
  _BucketAccumulator({
    required this.key,
    required this.label,
    required this.startIso,
    required this.endIso,
  });

  final String key;
  final String label;
  final String startIso;
  final String endIso;

  int count = 0;
  double sum = 0;
  double min = double.infinity;
  double max = double.negativeInfinity;
  double latest = 0;
  int _latestTs = -1;
  String _latestId = '';

  void add({required double value, required int ts, required String id}) {
    count += 1;
    sum += value;
    if (value < min) min = value;
    if (value > max) max = value;
    if (count == 1 || ts > _latestTs || (ts == _latestTs && id.compareTo(_latestId) >= 0)) {
      _latestTs = ts;
      _latestId = id;
      latest = value;
    }
  }

  double aggregate(ChartAggregation aggregation) {
    if (count == 0) {
      return 0;
    }
    return switch (aggregation) {
      ChartAggregation.sum => sum,
      ChartAggregation.avg => sum / count,
      ChartAggregation.min => min,
      ChartAggregation.max => max,
      ChartAggregation.latest => latest,
      ChartAggregation.count => count.toDouble(),
    };
  }

  AnalyticsBucketPoint toPoint(ChartAggregation aggregation) {
    return AnalyticsBucketPoint(
      bucketKey: key,
      label: label,
      startIso: startIso,
      endIso: endIso,
      value: aggregate(aggregation),
      count: count,
      min: count == 0 ? 0 : min,
      max: count == 0 ? 0 : max,
    );
  }
}
