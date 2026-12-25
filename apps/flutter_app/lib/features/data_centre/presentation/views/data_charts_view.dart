import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers.dart';
import '../../../../app/widgets/paper_card.dart';
import '../../../../core/theme/lifeos_tokens.dart';
import '../../../../core/time/logical_date.dart';
import '../../../atlas/application/atlas_providers.dart';
import '../../../atlas/domain/goal_progress_engine.dart';
import '../../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../../journal/application/journal_providers.dart';
import '../../../log_nodes/application/log_node_providers.dart';
import '../../../log_nodes/domain/log_schema_models.dart';
import '../../application/data_centre_providers.dart';
import '../../domain/analytics_engine.dart';
import '../../domain/saved_view_models.dart';
import '../sheets/save_view_dialog.dart';
import '../widgets/chart_painters.dart';

/// Dynamic visual analytics workspace supporting Line, Bar, Calendar Heatmap,
/// and Dual-Series Correlation charts derived from any schema's fields.
class DataChartsView extends ConsumerWidget {
  const DataChartsView({super.key});

  Future<void> _saveChartView(
    BuildContext context,
    WidgetRef ref,
    LogSchemaBundle? bundleA,
    LogSchemaBundle? bundleB,
    NumericMetricOption? metricA,
    NumericMetricOption? metricB,
  ) async {
    final current = ref.read(chartViewConfigProvider);
    final cfg = current.copyWith(
      schemaId: bundleA?.schema.id,
      schemaSlug: bundleA?.schema.slug,
      metricFieldKey: metricA?.fieldKey ?? current.metricFieldKey,
      secondarySchemaId: bundleB?.schema.id,
      secondarySchemaSlug: bundleB?.schema.slug,
      secondaryMetricFieldKey:
          metricB?.fieldKey ?? current.secondaryMetricFieldKey,
    );
    final defaultName = cfg.chartKind == ChartKind.correlation
        ? '${bundleA?.schema.name ?? 'A'} vs ${bundleB?.schema.name ?? 'B'}'
        : '${bundleA?.schema.name ?? 'Metric'} ${cfg.chartKind.label}';
    final name = await SaveViewDialog.show(
      context,
      title: 'Save Chart View',
      subtitle: cfg.summaryLabel(),
      initialName: defaultName,
    );
    if (name == null || !context.mounted) return;
    final saved = await ref.read(dataCentreRepositoryProvider).createSavedView(
          name: name,
          kind: SavedViewKind.chart,
          configJson: cfg.toJsonString(),
        );
    ref.read(activeSavedViewIdProvider.notifier).setId(saved.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Saved view "$name".')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final bundles =
        ref.watch(allLogSchemaBundlesProvider).value ?? const <LogSchemaBundle>[];
    final config = ref.watch(chartViewConfigProvider);
    final bundleA = ref.watch(resolvedChartSchemaBundleProvider);
    final bundleB = ref.watch(resolvedChartSecondaryBundleProvider) ??
        (bundles.length > 1
            ? bundles.firstWhere(
                (b) => b.schema.id != bundleA?.schema.id,
                orElse: () => bundles.first,
              )
            : bundleA);

    final optionsA = ref.watch(chartMetricOptionsProvider);
    final metricA = resolveMetricOption(
      optionsA,
      fieldKey: config.metricFieldKey,
      bundle: bundleA,
    );

    final optionsB = bundleB == null
        ? const <NumericMetricOption>[]
        : discoverMetricOptions(bundleB);
    final metricB = resolveMetricOption(
      optionsB,
      fieldKey: config.secondaryMetricFieldKey,
      bundle: bundleB,
    );

    final selectFieldsA = bundleA?.definition?.activeFields
            .where((f) => f.type == LogFieldType.select)
            .toList(growable: false) ??
        const <LogFieldDefinition>[];

    void updateConfig(ChartViewConfig next) {
      ref.read(chartViewConfigProvider.notifier).update(next);
    }

    if (bundles.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(tokens.spaceLg),
          child: PaperCard(
            child: Text(
              'Create or fill log entries to unlock visual analytics.',
              style: tokens.bodySecondary,
            ),
          ),
        ),
      );
    }

    final series = ref.watch(chartTimeSeriesProvider);
    final categoryBars = ref.watch(chartCategoryBarsProvider);
    final heatmap = ref.watch(chartHeatmapProvider);
    final correlation = config.chartKind == ChartKind.correlation &&
            bundleA != null &&
            bundleB != null &&
            metricA != null &&
            metricB != null
        ? ref.watch(chartCorrelationProvider) ??
            computeDualSeriesCorrelation(
              entries: ref.watch(allLogNodeEntryViewsProvider).value ??
                  const <LogNodeEntryView>[],
              primarySchemaId: bundleA.schema.id,
              primaryFieldKey: metricA.fieldKey,
              primaryLabel: '${bundleA.schema.name} · ${metricA.label}',
              primaryUnit: metricA.unit,
              primaryAggregation: metricA.isSyntheticCount
                  ? ChartAggregation.count
                  : config.aggregation,
              secondarySchemaId: bundleB.schema.id,
              secondaryFieldKey: metricB.fieldKey,
              secondaryLabel: '${bundleB.schema.name} · ${metricB.label}',
              secondaryUnit: metricB.unit,
              secondaryAggregation: metricB.isSyntheticCount
                  ? ChartAggregation.count
                  : config.secondaryAggregation,
              dateRange: config.dateRange,
              today: LogicalDate.today(
                rolloverHour: ref.watch(dayRolloverHourProvider),
                clock: ref.watch(atlasClockProvider),
              ),
              lagDays: config.correlationLagDays,
            )
        : null;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        tokens.spaceLg,
        tokens.spaceSm,
        tokens.spaceLg,
        tokens.spaceXl,
      ),
      children: [
        // Chart type switch + Save.
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final kind in ChartKind.values)
                      Padding(
                        padding: EdgeInsets.only(right: tokens.spaceXs),
                        child: ChoiceChip(
                          label: Text(kind.label),
                          selected: config.chartKind == kind,
                          onSelected: (_) {
                            var next = config.copyWith(chartKind: kind);
                            if (kind == ChartKind.correlation &&
                                next.secondarySchemaId == null &&
                                bundleB != null) {
                              next = next.copyWith(
                                secondarySchemaId: bundleB.schema.id,
                                secondarySchemaSlug: bundleB.schema.slug,
                                secondaryMetricFieldKey:
                                    metricB?.fieldKey ?? kEntryCountMetricKey,
                              );
                            }
                            updateConfig(next);
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: 'Save Chart View',
              onPressed: () => unawaited(
                _saveChartView(context, ref, bundleA, bundleB, metricA, metricB),
              ),
              icon: Icon(Icons.bookmark_add_outlined, color: tokens.inkSecondary),
            ),
          ],
        ),
        SizedBox(height: tokens.spaceSm),
        // Controls Card.
        PaperCard(
          subtle: true,
          padding: EdgeInsets.all(tokens.spaceMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: bundleA?.schema.id,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: config.chartKind == ChartKind.correlation
                            ? 'Series A Schema'
                            : 'Schema',
                        isDense: true,
                      ),
                      items: [
                        for (final b in bundles)
                          DropdownMenuItem<String>(
                            value: b.schema.id,
                            child: Text(
                              b.schema.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (nextId) {
                        if (nextId == null) return;
                        final target =
                            bundles.firstWhere((b) => b.schema.id == nextId);
                        final nextOpts = discoverMetricOptions(target);
                        final nextMetric = resolveMetricOption(
                          nextOpts,
                          fieldKey: null,
                          bundle: target,
                        );
                        updateConfig(
                          config.copyWith(
                            schemaId: target.schema.id,
                            schemaSlug: target.schema.slug,
                            metricFieldKey: nextMetric?.fieldKey,
                            aggregation: nextMetric?.defaultAggregation ??
                                ChartAggregation.avg,
                            clearBarGroupByFieldKey: true,
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(width: tokens.spaceSm),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: metricA?.fieldKey,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: config.chartKind == ChartKind.correlation
                            ? 'Series A Metric'
                            : 'Metric',
                        isDense: true,
                      ),
                      items: [
                        for (final m in optionsA)
                          DropdownMenuItem<String>(
                            value: m.fieldKey,
                            child: Text(
                              m.unit != null ? '${m.label} (${m.unit})' : m.label,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (nextKey) {
                        if (nextKey == null) return;
                        final chosen = optionsA.firstWhere(
                          (m) => m.fieldKey == nextKey,
                          orElse: () => optionsA.first,
                        );
                        updateConfig(
                          config.copyWith(
                            metricFieldKey: nextKey,
                            aggregation: chosen.defaultAggregation,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
              if (config.chartKind == ChartKind.correlation) ...[
                SizedBox(height: tokens.spaceSm),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: bundleB?.schema.id,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Series B Schema',
                          isDense: true,
                        ),
                        items: [
                          for (final b in bundles)
                            DropdownMenuItem<String>(
                              value: b.schema.id,
                              child: Text(
                                b.schema.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (nextId) {
                          if (nextId == null) return;
                          final target =
                              bundles.firstWhere((b) => b.schema.id == nextId);
                          final nextOpts = discoverMetricOptions(target);
                          final nextMetric = resolveMetricOption(
                            nextOpts,
                            fieldKey: null,
                            bundle: target,
                          );
                          updateConfig(
                            config.copyWith(
                              secondarySchemaId: target.schema.id,
                              secondarySchemaSlug: target.schema.slug,
                              secondaryMetricFieldKey: nextMetric?.fieldKey,
                              secondaryAggregation:
                                  nextMetric?.defaultAggregation ??
                                      ChartAggregation.avg,
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(width: tokens.spaceSm),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: metricB?.fieldKey,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Series B Metric',
                          isDense: true,
                        ),
                        items: [
                          for (final m in optionsB)
                            DropdownMenuItem<String>(
                              value: m.fieldKey,
                              child: Text(
                                m.unit != null
                                    ? '${m.label} (${m.unit})'
                                    : m.label,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (nextKey) {
                          if (nextKey == null) return;
                          updateConfig(
                            config.copyWith(secondaryMetricFieldKey: nextKey),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: tokens.spaceSm),
                Row(
                  children: [
                    Text('Day lag: ', style: tokens.caption),
                    for (final lag in const <int>[0, 1, -1])
                      Padding(
                        padding: EdgeInsets.only(right: tokens.spaceXs),
                        child: ChoiceChip(
                          label: Text(lag == 0 ? 'Same day' : '${lag > 0 ? '+' : ''}${lag}d'),
                          selected: config.correlationLagDays == lag,
                          onSelected: (_) =>
                              updateConfig(config.copyWith(correlationLagDays: lag)),
                        ),
                      ),
                  ],
                ),
              ],
              SizedBox(height: tokens.spaceSm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    if (config.chartKind != ChartKind.heatmap)
                      for (final preset in const <DateRangePreset>[
                        DateRangePreset.last14Days,
                        DateRangePreset.last30Days,
                        DateRangePreset.last90Days,
                        DateRangePreset.ytd,
                        DateRangePreset.all,
                      ])
                        Padding(
                          padding: EdgeInsets.only(right: tokens.spaceXs),
                          child: ChoiceChip(
                            label: Text(preset.label),
                            selected: config.dateRange == preset,
                            onSelected: (_) =>
                                updateConfig(config.copyWith(dateRange: preset)),
                          ),
                        ),
                  ],
                ),
              ),
              if (config.chartKind == ChartKind.line ||
                  config.chartKind == ChartKind.bar) ...[
                SizedBox(height: tokens.spaceSm),
                Wrap(
                  spacing: tokens.spaceXs,
                  runSpacing: tokens.spaceXs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final agg in ChartAggregation.values)
                      ChoiceChip(
                        label: Text(agg.label),
                        selected: config.aggregation == agg,
                        onSelected: (_) =>
                            updateConfig(config.copyWith(aggregation: agg)),
                      ),
                    if (config.chartKind == ChartKind.line)
                      for (final interval in ChartBucketInterval.values)
                        ChoiceChip(
                          label: Text(interval.label),
                          selected: config.bucketInterval == interval,
                          onSelected: (_) => updateConfig(
                            config.copyWith(bucketInterval: interval),
                          ),
                        ),
                    if (config.chartKind == ChartKind.bar &&
                        selectFieldsA.isNotEmpty) ...[
                      ChoiceChip(
                        label: const Text('By Time'),
                        selected: config.barGroupByFieldKey == null,
                        onSelected: (_) => updateConfig(
                          config.copyWith(clearBarGroupByFieldKey: true),
                        ),
                      ),
                      for (final f in selectFieldsA)
                        ChoiceChip(
                          label: Text('By ${f.label}'),
                          selected: config.barGroupByFieldKey == f.key,
                          onSelected: (_) => updateConfig(
                            config.copyWith(barGroupByFieldKey: f.key),
                          ),
                        ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: tokens.spaceMd),
        // Chart Body.
        switch (config.chartKind) {
          ChartKind.line => _buildLineSection(tokens, series),
          ChartKind.bar => _buildBarSection(
              tokens,
              series: series,
              categoryBars: categoryBars,
              isGrouped: config.barGroupByFieldKey != null,
            ),
          ChartKind.heatmap => _buildHeatmapSection(
              context,
              ref,
              tokens,
              heatmap,
            ),
          ChartKind.correlation => _buildCorrelationSection(
              tokens,
              correlation,
            ),
        },
      ],
    );
  }

  Widget _buildKpiStrip(LifeOsTokens tokens, AnalyticsKpiSummary kpi) {
    final unitSuffix =
        (kpi.unit != null && kpi.unit!.isNotEmpty) ? ' ${kpi.unit}' : '';
    String fmt(double? v) => v == null ? '—' : '${formatMetricNumber(v)}$unitSuffix';

    return Wrap(
      spacing: tokens.spaceSm,
      runSpacing: tokens.spaceSm,
      children: [
        _KpiTile(label: 'Latest', value: fmt(kpi.latest)),
        _KpiTile(label: 'Average', value: fmt(kpi.average)),
        _KpiTile(label: 'Total', value: fmt(kpi.total)),
        _KpiTile(label: 'Days', value: '${kpi.activeDays}'),
      ],
    );
  }

  Widget _buildLineSection(LifeOsTokens tokens, TimeSeriesResult? series) {
    if (series == null || series.isEmpty) {
      return const _EmptyChartCard(
        message: 'No numeric logs in this range yet.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildKpiStrip(tokens, series.kpi),
        SizedBox(height: tokens.spaceMd),
        PaperCard(
          child: MetricLineChartWidget(series: series),
        ),
      ],
    );
  }

  Widget _buildBarSection(
    LifeOsTokens tokens, {
    required TimeSeriesResult? series,
    required List<CategoryBarPoint> categoryBars,
    required bool isGrouped,
  }) {
    final bars = isGrouped
        ? [
            for (final c in categoryBars)
              BarDatum(label: c.category, value: c.value, count: c.count),
          ]
        : [
            for (final p in series?.points ?? const <AnalyticsBucketPoint>[])
              BarDatum(label: p.label, value: p.value, count: p.count),
          ];

    if (bars.isEmpty) {
      return const _EmptyChartCard(
        message: 'No matching data for this bar chart.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (series != null) ...[
          _buildKpiStrip(tokens, series.kpi),
          SizedBox(height: tokens.spaceMd),
        ],
        PaperCard(
          child: MetricBarChartWidget(bars: bars, unit: series?.unit),
        ),
      ],
    );
  }

  Widget _buildHeatmapSection(
    BuildContext context,
    WidgetRef ref,
    LifeOsTokens tokens,
    HeatmapGridData? heatmap,
  ) {
    if (heatmap == null) {
      return const _EmptyChartCard(
        message: 'Select a schema to view its 16-week activity heatmap.',
      );
    }
    return PaperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('16-Week Activity Heatmap', style: tokens.cardTitle),
          SizedBox(height: tokens.spaceSm),
          CalendarHeatmapWidget(
            grid: heatmap,
            onOpenJournalDate: (iso) {
              ref.read(journalDateSelectionProvider.notifier).selectIsoDate(iso);
              ref.read(selectedTabProvider.notifier).select(LifeOsTab.today);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCorrelationSection(
    LifeOsTokens tokens,
    CorrelationResult? correlation,
  ) {
    if (correlation == null) {
      return const _EmptyChartCard(
        message: 'Choose two schemas and metrics to compare.',
      );
    }
    final rLabel = correlation.pearsonR == null
        ? 'r = —'
        : 'r = ${correlation.pearsonR!.toStringAsFixed(2)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PaperCard(
          subtle: true,
          padding: EdgeInsets.all(tokens.spaceMd),
          child: Wrap(
            spacing: tokens.spaceSm,
            runSpacing: tokens.spaceXs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AtlasBadge(
                label: rLabel,
                highlighted: correlation.pearsonR != null &&
                    correlation.pearsonR!.abs() >= 0.4,
              ),
              Text(correlation.strengthLabel, style: tokens.cardTitle),
              Text(
                '${correlation.sampleSize} paired ${correlation.sampleSize == 1 ? 'day' : 'days'}',
                style: tokens.caption,
              ),
            ],
          ),
        ),
        SizedBox(height: tokens.spaceMd),
        if (correlation.primarySeries.isEmpty &&
            correlation.secondarySeries.isEmpty)
          const _EmptyChartCard(
            message: 'No overlapping entries in this window yet.',
          )
        else ...[
          PaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Normalized Dual Trend', style: tokens.cardTitle),
                SizedBox(height: tokens.spaceSm),
                DualSeriesOverlayChartWidget(correlation: correlation),
              ],
            ),
          ),
          if (correlation.points.isNotEmpty) ...[
            SizedBox(height: tokens.spaceMd),
            PaperCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Correlation Scatter', style: tokens.cardTitle),
                  SizedBox(height: tokens.spaceXs),
                  Text(
                    'X: ${correlation.primarySeries.metricLabel} · '
                    'Y: ${correlation.secondarySeries.metricLabel}',
                    style: tokens.caption,
                  ),
                  SizedBox(height: tokens.spaceSm),
                  CorrelationScatterWidget(correlation: correlation),
                ],
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return PaperCard(
      subtle: true,
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spaceMd,
        vertical: tokens.spaceSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: tokens.caption),
          SizedBox(height: tokens.spaceXs / 2),
          Text(value, style: tokens.cardTitle),
        ],
      ),
    );
  }
}

class _EmptyChartCard extends StatelessWidget {
  const _EmptyChartCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return PaperCard(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: tokens.spaceLg),
        child: Center(
          child: Text(
            message,
            style: tokens.bodySecondary,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
