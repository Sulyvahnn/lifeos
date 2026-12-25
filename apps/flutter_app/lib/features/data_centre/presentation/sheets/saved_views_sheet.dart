import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers.dart';
import '../../../../app/widgets/paper_card.dart';
import '../../../../core/theme/lifeos_tokens.dart';
import '../../../atlas/application/atlas_providers.dart';
import '../../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../../timeline/application/timeline_providers.dart';
import '../../application/data_centre_providers.dart';
import '../../domain/saved_view_models.dart';
import 'save_view_dialog.dart';

/// Global Saved Views bottom sheet accessible from every top-level screen.
/// Lists reusable Logs, Charts, and Timeline presets, lets users jump to any
/// view in one tap, and offers contextual "Save current" persistence when
/// viewing Logs, Charts, or Timeline.
class SavedViewsSheet extends ConsumerStatefulWidget {
  const SavedViewsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const SavedViewsSheet(),
    );
  }

  @override
  ConsumerState<SavedViewsSheet> createState() => _SavedViewsSheetState();
}

class _SavedViewsSheetState extends ConsumerState<SavedViewsSheet> {
  SavedViewKind? _kindFilter;

  IconData _iconFor(SavedViewKind kind) {
    return switch (kind) {
      SavedViewKind.table => Icons.table_chart_outlined,
      SavedViewKind.chart => Icons.show_chart_outlined,
      SavedViewKind.timeline => Icons.timeline_outlined,
    };
  }

  SavedViewKind? _saveableKindForCurrentView() {
    final tab = ref.read(selectedTabProvider);
    if (tab == LifeOsTab.data) {
      final sub = ref.read(dataTabSubViewProvider);
      if (sub == DataTabSubView.logs) {
        return SavedViewKind.table;
      }
      if (sub == DataTabSubView.charts) {
        return SavedViewKind.chart;
      }
    }
    if (tab == LifeOsTab.atlas &&
        ref.read(atlasSubViewProvider) == AtlasSubView.timeline) {
      return SavedViewKind.timeline;
    }
    return null;
  }

  Future<void> _saveCurrentView(SavedViewKind kind) async {
    final messenger = ScaffoldMessenger.of(context);
    late final String dialogTitle;
    late final String subtitle;
    late final String initialName;
    late final String configJson;

    switch (kind) {
      case SavedViewKind.table:
        final bundle = ref.read(resolvedTableSchemaBundleProvider);
        final cfg = ref.read(tableViewConfigProvider).copyWith(
              schemaId: bundle?.schema.id,
              schemaSlug: bundle?.schema.slug,
            );
        dialogTitle = 'Save Logs View';
        subtitle = cfg.summaryLabel();
        initialName = bundle == null ? 'Logs View' : '${bundle.schema.name} Logs';
        configJson = cfg.toJsonString();
      case SavedViewKind.chart:
        final bundleA = ref.read(resolvedChartSchemaBundleProvider);
        final bundleB = ref.read(resolvedChartSecondaryBundleProvider);
        final optionsA = ref.read(chartMetricOptionsProvider);
        final optionsB = ref.read(chartSecondaryMetricOptionsProvider);
        final current = ref.read(chartViewConfigProvider);
        final metricA = resolveMetricOption(
          optionsA,
          fieldKey: current.metricFieldKey,
          bundle: bundleA,
        );
        final metricB = resolveMetricOption(
          optionsB,
          fieldKey: current.secondaryMetricFieldKey,
          bundle: bundleB,
        );
        final cfg = current.copyWith(
          schemaId: bundleA?.schema.id,
          schemaSlug: bundleA?.schema.slug,
          metricFieldKey: metricA?.fieldKey ?? current.metricFieldKey,
          secondarySchemaId: bundleB?.schema.id,
          secondarySchemaSlug: bundleB?.schema.slug,
          secondaryMetricFieldKey:
              metricB?.fieldKey ?? current.secondaryMetricFieldKey,
        );
        dialogTitle = 'Save Chart View';
        subtitle = cfg.summaryLabel();
        initialName = cfg.chartKind == ChartKind.correlation
            ? '${bundleA?.schema.name ?? 'A'} vs ${bundleB?.schema.name ?? 'B'}'
            : '${bundleA?.schema.name ?? 'Metric'} ${cfg.chartKind.label}';
        configJson = cfg.toJsonString();
      case SavedViewKind.timeline:
        final snapshot = ref.read(activeTimelineSnapshotProvider);
        final current = ref.read(timelineViewConfigProvider);
        final cfg = snapshot == null
            ? current
            : current.copyWith(
                zoomLevel: snapshot.zoomLevel,
                focusDateIso: snapshot.focusDateIso,
              );
        dialogTitle = 'Save Timeline View';
        subtitle = cfg.summaryLabel();
        initialName = '${cfg.zoomLevel.label} Timeline';
        configJson = cfg.toJsonString();
    }

    final name = await SaveViewDialog.show(
      context,
      title: dialogTitle,
      subtitle: subtitle,
      initialName: initialName,
    );
    if (name == null || !mounted) {
      return;
    }
    final saved = await ref.read(dataCentreRepositoryProvider).createSavedView(
          name: name,
          kind: kind,
          configJson: configJson,
        );
    ref.read(activeSavedViewIdProvider.notifier).setId(saved.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Saved view "$name".')));
  }

  Future<void> _renameView(SavedViewItem item) async {
    final nextName = await SaveViewDialog.show(
      context,
      title: 'Rename Saved View',
      initialName: item.name,
      confirmLabel: 'Rename',
    );
    if (nextName == null || nextName == item.name || !mounted) {
      return;
    }
    await ref
        .read(dataCentreRepositoryProvider)
        .updateSavedView(id: item.id, name: nextName);
  }

  Future<void> _deleteView(SavedViewItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete saved view?'),
        content: Text('Removes "${item.name}". Your underlying logs stay safe.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    if (ref.read(activeSavedViewIdProvider) == item.id) {
      ref.read(activeSavedViewIdProvider.notifier).setId(null);
    }
    await ref.read(dataCentreRepositoryProvider).softDeleteSavedView(item.id);
  }

  Future<void> _moveView(
    List<SavedViewItem> allItems,
    SavedViewItem target,
    int delta,
  ) async {
    final ids = allItems.map((i) => i.id).toList();
    final idx = ids.indexOf(target.id);
    final nextIdx = idx + delta;
    if (idx < 0 || nextIdx < 0 || nextIdx >= ids.length) {
      return;
    }
    final moved = ids.removeAt(idx);
    ids.insert(nextIdx, moved);
    await ref.read(dataCentreRepositoryProvider).reorderSavedViews(ids);
  }

  void _openView(SavedViewItem item) {
    applySavedViewToProviders(ref, item);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final viewsAsync = ref.watch(savedViewItemsProvider);
    final allItems = viewsAsync.value ?? const <SavedViewItem>[];
    final activeId = ref.watch(activeSavedViewIdProvider);
    final saveableKind = _saveableKindForCurrentView();

    final filtered = _kindFilter == null
        ? allItems
        : allItems.where((v) => v.kind == _kindFilter).toList(growable: false);

    return FractionallySizedBox(
      heightFactor: 0.78,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          tokens.spaceLg,
          tokens.spaceMd,
          tokens.spaceLg,
          tokens.spaceLg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AtlasSheetHandle(),
            SizedBox(height: tokens.spaceLg),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Saved Views', style: tokens.sectionTitle),
                      SizedBox(height: tokens.spaceXs / 2),
                      Text(
                        'Jump back to any Logs, Charts, or Timeline preset.',
                        style: tokens.caption,
                      ),
                    ],
                  ),
                ),
                if (saveableKind != null) ...[
                  SizedBox(width: tokens.spaceSm),
                  FilledButton.icon(
                    key: const Key('save_current_view_button'),
                    style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () => unawaited(_saveCurrentView(saveableKind)),
                    icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                    label: const Text('Save current'),
                  ),
                ],
              ],
            ),
            SizedBox(height: tokens.spaceMd),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Padding(
                    padding: EdgeInsets.only(right: tokens.spaceXs),
                    child: ChoiceChip(
                      label: Text('All (${allItems.length})'),
                      selected: _kindFilter == null,
                      onSelected: (_) => setState(() => _kindFilter = null),
                    ),
                  ),
                  for (final kind in SavedViewKind.values)
                    Padding(
                      padding: EdgeInsets.only(right: tokens.spaceXs),
                      child: ChoiceChip(
                        label: Text(kind.label),
                        selected: _kindFilter == kind,
                        onSelected: (_) => setState(() => _kindFilter = kind),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: tokens.spaceMd),
            Expanded(
              child: filtered.isEmpty
                  ? ListView(
                      children: [
                        PaperCard(
                          subtle: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('No saved views yet', style: tokens.cardTitle),
                              SizedBox(height: tokens.spaceXs),
                              Text(
                                'Save any filtered Logs table, Chart, or Timeline '
                                'preset to reopen it from any screen in one tap.',
                                style: tokens.bodySecondary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (context, index) =>
                          SizedBox(height: tokens.spaceSm),
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        final isActive = activeId == item.id;
                        final globalIdx =
                            allItems.indexWhere((e) => e.id == item.id);
                        return PaperCard(
                          subtle: !isActive,
                          onTap: () => _openView(item),
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(tokens.spaceSm),
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? tokens.accentSoft
                                      : tokens.canvas,
                                  borderRadius:
                                      BorderRadius.circular(tokens.radiusSm),
                                  border: Border.all(
                                    color: isActive
                                        ? tokens.accent
                                        : tokens.hairline,
                                    width: tokens.borderWidth,
                                  ),
                                ),
                                child: Icon(
                                  _iconFor(item.kind),
                                  size: 18,
                                  color: isActive
                                      ? tokens.accent
                                      : tokens.inkSecondary,
                                ),
                              ),
                              SizedBox(width: tokens.spaceMd),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.name, style: tokens.cardTitle),
                                    SizedBox(height: tokens.spaceXs / 2),
                                    Text(
                                      item.summary,
                                      style: tokens.caption,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    SizedBox(height: tokens.spaceXs),
                                    AtlasBadge(
                                      label: item.kind.label,
                                      highlighted: isActive,
                                      muted: !isActive,
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                tooltip: 'View actions',
                                onSelected: (action) {
                                  switch (action) {
                                    case 'open':
                                      _openView(item);
                                    case 'rename':
                                      unawaited(_renameView(item));
                                    case 'up':
                                      unawaited(_moveView(allItems, item, -1));
                                    case 'down':
                                      unawaited(_moveView(allItems, item, 1));
                                    case 'delete':
                                      unawaited(_deleteView(item));
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'open',
                                    child: Text('Open'),
                                  ),
                                  const PopupMenuItem(
                                    value: 'rename',
                                    child: Text('Rename'),
                                  ),
                                  if (globalIdx > 0)
                                    const PopupMenuItem(
                                      value: 'up',
                                      child: Text('Move Up'),
                                    ),
                                  if (globalIdx >= 0 &&
                                      globalIdx < allItems.length - 1)
                                    const PopupMenuItem(
                                      value: 'down',
                                      child: Text('Move Down'),
                                    ),
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Delete'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
