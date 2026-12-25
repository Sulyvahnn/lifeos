import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/widgets/paper_card.dart';
import '../../../core/theme/lifeos_tokens.dart';
import '../../../core/time/age_calculator.dart';
import '../../../core/time/logical_date.dart';
import '../../atlas/application/atlas_providers.dart';
import '../../atlas/presentation/goal_detail_page.dart';
import '../../atlas/presentation/sheets/era_editor_sheet.dart';
import '../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../data_centre/application/data_centre_providers.dart';
import '../../data_centre/domain/saved_view_models.dart';
import '../../data_centre/presentation/sheets/save_view_dialog.dart';
import '../../journal/application/journal_providers.dart';
import '../../log_nodes/application/log_node_providers.dart';
import '../../log_nodes/domain/log_schema_models.dart';
import '../../log_nodes/presentation/sheets/log_node_editor_sheet.dart';
import '../../plan/presentation/sheets/task_editor_sheet.dart';
import '../application/timeline_providers.dart';
import '../domain/timeline_engine.dart';
import '../domain/timeline_models.dart';
import 'life_timeline_painter.dart';

/// Dual-view Birth-to-Future Life Timeline pairing a 120fps pinch-to-zoom /
/// pan / wheel-zoom canvas with a synchronized chronological paper-ledger feed.
class LifeTimelineView extends ConsumerStatefulWidget {
  const LifeTimelineView({super.key});

  @override
  ConsumerState<LifeTimelineView> createState() => _LifeTimelineViewState();
}

class _LifeTimelineViewState extends ConsumerState<LifeTimelineView> {
  final ValueNotifier<TimelineViewport> _viewportNotifier =
      ValueNotifier<TimelineViewport>(
    TimelineViewport(
      centerDay: logicalDateToDayIndex(LogicalDate.today()).toDouble(),
      visibleDays: 3650 * 2,
    ),
  );
  final TextEditingController _searchController = TextEditingController();

  bool _hasInitializedViewport = false;
  int _lastHandledRequestRev = -1;
  bool _layersExpanded = false;

  // Gesture scratch state.
  TimelineViewport? _gestureStartViewport;
  Offset? _gestureStartFocal;
  double _canvasWidth = 1;

  @override
  void dispose() {
    _viewportNotifier.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _syncViewportFromConfig(TimelineDataset dataset, TimelineViewConfig cfg) {
    final visible = TimelineViewport.presetVisibleDays(
      cfg.zoomLevel,
      domainSpanDays: dataset.domainSpanDays,
    );
    final focusDay = isoDateToDayIndex(cfg.focusDateIso);
    final double center;
    if (focusDay != null) {
      center = focusDay.toDouble();
    } else if (cfg.zoomLevel == TimelineZoomLevel.decades &&
        dataset.birthDay != null) {
      center = (dataset.birthDay! + dataset.todayDay) / 2.0 +
          math.min(365.0, (dataset.domainMaxDay - dataset.todayDay) * 0.25);
    } else {
      center = dataset.todayDay.toDouble();
    }
    _viewportNotifier.value = TimelineViewport(
      centerDay: center,
      visibleDays: visible,
      selectedDay: focusDay ?? dataset.todayDay,
    ).clamped(dataset.domainMinDay, dataset.domainMaxDay);
  }

  void _applyZoomPreset(TimelineDataset dataset, TimelineZoomLevel level) {
    final current = _viewportNotifier.value;
    final visible = TimelineViewport.presetVisibleDays(
      level,
      domainSpanDays: dataset.domainSpanDays,
    );
    final center = level == TimelineZoomLevel.decades
        ? (dataset.domainMinDay + dataset.domainMaxDay) / 2.0
        : (current.selectedDay?.toDouble() ?? current.centerDay);
    _viewportNotifier.value = TimelineViewport(
      centerDay: center,
      visibleDays: visible,
      selectedDay: current.selectedDay,
    ).clamped(dataset.domainMinDay, dataset.domainMaxDay);
    final cfg = ref.read(timelineViewConfigProvider);
    ref.read(timelineViewConfigProvider.notifier).update(
          cfg.copyWith(zoomLevel: level),
        );
  }

  void _jumpToDay(TimelineDataset dataset, int dayIndex) {
    final current = _viewportNotifier.value;
    _viewportNotifier.value = TimelineViewport(
      centerDay: dayIndex.toDouble(),
      visibleDays: math.min(current.visibleDays, 365.0),
      selectedDay: dayIndex,
    ).clamped(dataset.domainMinDay, dataset.domainMaxDay);
  }

  void _openJournalDay(String isoDate) {
    ref.read(journalDateSelectionProvider.notifier).selectIsoDate(isoDate);
    ref.read(selectedTabProvider.notifier).select(LifeOsTab.today);
  }

  Future<void> _openLedgerItem(TimelineLedgerItem item) async {
    switch (item.kind) {
      case TimelineEntryKind.era:
        final era =
            await ref.read(appDatabaseProvider).atlasDao.getEraById(item.id);
        final regions = ref.read(atlasAllRegionsStreamProvider).value ??
            await ref.read(appDatabaseProvider).atlasDao.getRegions();
        if (!mounted || era == null) return;
        await EraEditorSheet.show(
          context,
          existing: era,
          availableRegions: regions,
        );
      case TimelineEntryKind.milestone:
        if (item.goalId != null) {
          await GoalDetailPage.push(context, goalId: item.goalId!);
        }
      case TimelineEntryKind.appointment:
      case TimelineEntryKind.logNode:
        if (item.schemaId != null) {
          await LogNodeEditorSheet.show(
            context,
            schemaId: item.schemaId!,
            existingNodeId: item.id,
          );
        }
      case TimelineEntryKind.journalDay:
        _openJournalDay(item.logicalDate);
      case TimelineEntryKind.task:
        await TaskEditorSheet.show(context, existingTaskId: item.id);
    }
  }

  Future<void> _saveTimelineView(TimelineDataset dataset) async {
    final vp = _viewportNotifier.value;
    final focusIso = vp.selectedDay == null
        ? dayIndexToLogicalDate(vp.centerDay.round()).toIsoString()
        : dayIndexToLogicalDate(vp.selectedDay!).toIsoString();
    final cfg = ref.read(timelineViewConfigProvider).copyWith(
          zoomLevel: vp.zoomLevel,
          focusDateIso: focusIso,
        );
    final name = await SaveViewDialog.show(
      context,
      title: 'Save Timeline View',
      subtitle: cfg.summaryLabel(),
      initialName: '${vp.zoomLevel.label} Timeline',
    );
    if (name == null || !mounted) return;
    final saved = await ref.read(dataCentreRepositoryProvider).createSavedView(
          name: name,
          kind: SavedViewKind.timeline,
          configJson: cfg.toJsonString(),
        );
    ref.read(activeSavedViewIdProvider.notifier).setId(saved.id);
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Saved view "$name".')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final datasetAsync = ref.watch(timelineDatasetProvider);
    final config = ref.watch(timelineViewConfigProvider);
    final requestRev = ref.watch(timelineViewportRequestProvider);
    final schemas =
        ref.watch(allLogSchemaBundlesProvider).value ?? const <LogSchemaBundle>[];

    if (_searchController.text != config.searchQuery &&
        !FocusScope.of(context).hasPrimaryFocus) {
      _searchController.text = config.searchQuery;
    }

    if (datasetAsync.hasError) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(tokens.spaceLg),
          child: Text(
            'Could not load timeline: ${datasetAsync.error}',
            style: tokens.bodySecondary,
          ),
        ),
      );
    }

    final dataset = datasetAsync.value;
    if (dataset == null) {
      return Center(
        child: CircularProgressIndicator(color: tokens.accent),
      );
    }

    if (!_hasInitializedViewport || _lastHandledRequestRev != requestRev) {
      _hasInitializedViewport = true;
      _lastHandledRequestRev = requestRev;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _syncViewportFromConfig(dataset, config);
        }
      });
    }

    void updateConfig(TimelineViewConfig next) {
      ref.read(timelineViewConfigProvider.notifier).update(next);
    }

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            tokens.spaceLg,
            tokens.spaceSm,
            tokens.spaceLg,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Zoom preset chips & quick jump controls.
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ValueListenableBuilder<TimelineViewport>(
                    valueListenable: _viewportNotifier,
                    builder: (context, viewport, _) {
                      final activeZoom = viewport.zoomLevel;
                      return Row(
                        children: [
                          for (final level in TimelineZoomLevel.values)
                            Padding(
                              padding: EdgeInsets.only(right: tokens.spaceXs),
                              child: ChoiceChip(
                                label: Text(level.label),
                                selected: activeZoom == level,
                                onSelected: (_) =>
                                    _applyZoomPreset(dataset, level),
                              ),
                            ),
                          ActionChip(
                            avatar: const Icon(
                              Icons.my_location_outlined,
                              size: 15,
                            ),
                            label: const Text('Today'),
                            onPressed: () =>
                                _jumpToDay(dataset, dataset.todayDay),
                          ),
                          if (dataset.birthDay != null) ...[
                            SizedBox(width: tokens.spaceXs),
                            ActionChip(
                              label: const Text('Birth'),
                              onPressed: () =>
                                  _jumpToDay(dataset, dataset.birthDay!),
                            ),
                          ],
                          SizedBox(width: tokens.spaceXs),
                          FilterChip(
                            avatar: const Icon(Icons.layers_outlined, size: 15),
                            label:
                                Text('Layers (${config.enabledLayers.length})'),
                            selected: _layersExpanded,
                            onSelected: (v) =>
                                setState(() => _layersExpanded = v),
                          ),
                          SizedBox(width: tokens.spaceXs),
                          IconButton(
                            tooltip: 'Save Timeline View',
                            onPressed: () =>
                                unawaited(_saveTimelineView(dataset)),
                            icon: Icon(
                              Icons.bookmark_add_outlined,
                              color: tokens.inkSecondary,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                if (_layersExpanded) ...[
                  SizedBox(height: tokens.spaceSm),
                  PaperCard(
                    subtle: true,
                    padding: EdgeInsets.all(tokens.spaceMd),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: tokens.spaceXs,
                          runSpacing: tokens.spaceXs,
                          children: [
                            for (final layer in TimelineLayer.values)
                              FilterChip(
                                label: Text(layer.label),
                                selected: config.enabledLayers.contains(layer),
                                onSelected: (selected) {
                                  final next = Set<TimelineLayer>.from(
                                    config.enabledLayers,
                                  );
                                  if (selected) {
                                    next.add(layer);
                                  } else if (next.length > 1) {
                                    next.remove(layer);
                                  }
                                  updateConfig(
                                    config.copyWith(enabledLayers: next),
                                  );
                                },
                              ),
                          ],
                        ),
                        SizedBox(height: tokens.spaceSm),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                onChanged: (v) => updateConfig(
                                  config.copyWith(searchQuery: v),
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'Filter timeline',
                                  isDense: true,
                                  prefixIcon: Icon(Icons.search, size: 18),
                                ),
                              ),
                            ),
                            if (schemas.isNotEmpty) ...[
                              SizedBox(width: tokens.spaceSm),
                              SizedBox(
                                width: 140,
                                child: DropdownButtonFormField<String>(
                                  isExpanded: true,
                                  initialValue: config.schemaFilterId ?? '',
                                  decoration: const InputDecoration(
                                    labelText: 'Schema',
                                    isDense: true,
                                  ),
                                  items: [
                                    const DropdownMenuItem<String>(
                                      value: '',
                                      child: Text(
                                        'All logs',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    for (final b in schemas)
                                      DropdownMenuItem<String>(
                                        value: b.schema.id,
                                        child: Text(
                                          b.schema.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                  ],
                                  onChanged: (nextId) {
                                    if (nextId == null || nextId.isEmpty) {
                                      updateConfig(
                                        config.copyWith(
                                          clearSchemaFilterId: true,
                                          clearSchemaFilterSlug: true,
                                        ),
                                      );
                                      return;
                                    }
                                    final match = schemas.firstWhere(
                                      (b) => b.schema.id == nextId,
                                    );
                                    updateConfig(
                                      config.copyWith(
                                        schemaFilterId: match.schema.id,
                                        schemaFilterSlug: match.schema.slug,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: tokens.spaceSm),
                // 120fps Pinch-to-Zoom / Pan / Mouse-Wheel Canvas.
                PaperCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      SizedBox(
                        height: 176,
                        width: double.infinity,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            _canvasWidth = math.max(1.0, constraints.maxWidth);
                            return Listener(
                              onPointerSignal: (event) {
                                if (event is PointerScrollEvent) {
                                  final zoomFactor =
                                      event.scrollDelta.dy < 0 ? 1.18 : 0.85;
                                  final frac =
                                      (event.localPosition.dx / _canvasWidth)
                                          .clamp(0.0, 1.0);
                                  _viewportNotifier.value =
                                      _viewportNotifier.value.zoomedAround(
                                    scaleFactor: zoomFactor,
                                    focalFraction: frac,
                                    minDay: dataset.domainMinDay,
                                    maxDay: dataset.domainMaxDay,
                                  );
                                }
                              },
                              child: GestureDetector(
                                onTapUp: (details) {
                                  final vp = _viewportNotifier.value;
                                  final frac =
                                      (details.localPosition.dx / _canvasWidth)
                                          .clamp(0.0, 1.0);
                                  final tappedDay =
                                      (vp.startDay + frac * vp.visibleDays)
                                          .round();
                                  _viewportNotifier.value = vp.copyWith(
                                    selectedDay: tappedDay.clamp(
                                      dataset.domainMinDay,
                                      dataset.domainMaxDay,
                                    ),
                                  );
                                },
                                onScaleStart: (details) {
                                  _gestureStartViewport =
                                      _viewportNotifier.value;
                                  _gestureStartFocal = details.localFocalPoint;
                                },
                                onScaleUpdate: (details) {
                                  final startVp = _gestureStartViewport;
                                  final startFocal = _gestureStartFocal;
                                  if (startVp == null || startFocal == null) {
                                    return;
                                  }

                                  final dx = details.localFocalPoint.dx -
                                      startFocal.dx;
                                  final panDays = -(dx / _canvasWidth) *
                                      startVp.visibleDays;
                                  final panned = startVp.pannedByDays(
                                    panDays,
                                    minDay: dataset.domainMinDay,
                                    maxDay: dataset.domainMaxDay,
                                  );
                                  if ((details.scale - 1.0).abs() > 0.01) {
                                    final focalFrac =
                                        (details.localFocalPoint.dx /
                                                _canvasWidth)
                                            .clamp(0.0, 1.0);
                                    _viewportNotifier.value =
                                        panned.zoomedAround(
                                      scaleFactor: details.scale,
                                      focalFraction: focalFrac,
                                      minDay: dataset.domainMinDay,
                                      maxDay: dataset.domainMaxDay,
                                    );
                                  } else {
                                    _viewportNotifier.value = panned;
                                  }
                                },
                                onScaleEnd: (_) {
                                  _gestureStartViewport = null;
                                  _gestureStartFocal = null;
                                },
                                child: RepaintBoundary(
                                  child: CustomPaint(
                                    size: Size(_canvasWidth, 176),
                                    painter: LifeTimelinePainter(
                                      dataset: dataset,
                                      viewportListenable: _viewportNotifier,
                                      tokens: tokens,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      // Focal readout strip beneath the canvas.
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: tokens.spaceMd,
                          vertical: tokens.spaceSm,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.surface,
                          border: Border(
                            top: BorderSide(
                              color: tokens.hairline,
                              width: tokens.borderWidth,
                            ),
                          ),
                        ),
                        child: ValueListenableBuilder<TimelineViewport>(
                          valueListenable: _viewportNotifier,
                          builder: (context, viewport, _) {
                            final focusDay = viewport.selectedDay ??
                                viewport.centerDay.round();
                            final focusDate = dayIndexToLogicalDate(focusDay);
                            final focusIso = focusDate.toIsoString();
                            final ageText = dataset.birthDate == null
                                ? null
                                : AgeCalculator.calculate(
                                    birthDate: dataset.birthDate!,
                                    targetDate: focusDate,
                                  ).formatShort();
                            final activeEra = dataset.findEraForDay(focusDay);
                            return Wrap(
                              spacing: tokens.spaceSm,
                              runSpacing: tokens.spaceXs,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(focusIso, style: tokens.mono),
                                if (ageText != null)
                                  AtlasBadge(label: ageText, muted: true),
                                if (activeEra != null)
                                  Text(
                                    activeEra.title,
                                    style: tokens.caption.copyWith(
                                      color: tokens.inkPrimary,
                                    ),
                                  ),
                                TextButton(
                                  style: TextButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: tokens.spaceSm,
                                    ),
                                  ),
                                  onPressed: () => _openJournalDay(focusIso),
                                  child: const Text('Open Day'),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: tokens.spaceSm),
              ],
            ),
          ),
        ),
        // Synced Paper Ledger header & virtualized list.
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            tokens.spaceLg,
            0,
            tokens.spaceLg,
            tokens.spaceMd,
          ),
          sliver: ValueListenableBuilder<TimelineViewport>(
            valueListenable: _viewportNotifier,
            builder: (context, viewport, _) {
              final startInt = viewport.startDay.floor();
              final endInt = viewport.endDay.ceil();
              final items = queryVisibleLedgerItems(
                dataset,
                startDay: startInt,
                endDay: endInt,
                syncToViewport: config.syncLedgerToViewport,
                newestFirst: config.newestFirst,
              );
              final startIso = dayIndexToLogicalDate(startInt).toIsoString();
              final endIso = dayIndexToLogicalDate(endInt).toIsoString();

              return SliverMainAxisGroup(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: tokens.spaceSm),
                      child: Wrap(
                        spacing: tokens.spaceSm,
                        runSpacing: tokens.spaceXs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            config.syncLedgerToViewport
                                ? 'Showing ${items.length} items · $startIso → $endIso'
                                : 'Showing all ${items.length} items',
                            style: tokens.caption.copyWith(
                              color: tokens.inkPrimary,
                            ),
                          ),
                          FilterChip(
                            label: const Text('Sync to canvas'),
                            selected: config.syncLedgerToViewport,
                            onSelected: (v) => updateConfig(
                              config.copyWith(syncLedgerToViewport: v),
                            ),
                          ),
                          ActionChip(
                            label: Text(
                              config.newestFirst ? 'Newest' : 'Oldest',
                            ),
                            onPressed: () => updateConfig(
                              config.copyWith(
                                newestFirst: !config.newestFirst,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (items.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: tokens.spaceXl),
                        child: Center(
                          child: Text(
                            'No entries in this window yet.',
                            style: tokens.bodySecondary,
                          ),
                        ),
                      ),
                    )
                  else
                    SliverList.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, _) =>
                          SizedBox(height: tokens.spaceSm),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return _TimelineLedgerCard(
                          item: item,
                          onTap: () => unawaited(_openLedgerItem(item)),
                          onLocate: () => _jumpToDay(dataset, item.dayIndex),
                        );
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TimelineLedgerCard extends StatelessWidget {
  const _TimelineLedgerCard({
    required this.item,
    required this.onTap,
    required this.onLocate,
  });

  final TimelineLedgerItem item;
  final VoidCallback onTap;
  final VoidCallback onLocate;

  IconData _iconFor(TimelineEntryKind kind) {
    return switch (kind) {
      TimelineEntryKind.era => Icons.auto_stories_outlined,
      TimelineEntryKind.milestone => Icons.flag_outlined,
      TimelineEntryKind.appointment => Icons.event_outlined,
      TimelineEntryKind.logNode => Icons.notes_outlined,
      TimelineEntryKind.journalDay => Icons.book_outlined,
      TimelineEntryKind.task => Icons.check_box_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final dateLabel = item.endDate != null
        ? '${item.logicalDate} → ${item.endDate}'
        : (item.kind == TimelineEntryKind.era
            ? '${item.logicalDate} → Ongoing'
            : item.logicalDate);

    return PaperCard(
      subtle: true,
      padding: EdgeInsets.all(tokens.spaceMd),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(tokens.spaceSm),
            decoration: BoxDecoration(
              color: item.isHighlighted ? tokens.accentSoft : tokens.canvas,
              borderRadius: BorderRadius.circular(tokens.radiusSm),
              border: Border.all(
                color: item.isHighlighted ? tokens.accent : tokens.hairline,
                width: tokens.borderWidth,
              ),
            ),
            child: Icon(
              _iconFor(item.kind),
              size: 16,
              color: item.isHighlighted ? tokens.accent : tokens.inkSecondary,
            ),
          ),
          SizedBox(width: tokens.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: tokens.cardTitle),
                if (item.subtitle.isNotEmpty) ...[
                  SizedBox(height: tokens.spaceXs / 2),
                  Text(
                    item.subtitle,
                    style: tokens.bodySecondary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                SizedBox(height: tokens.spaceXs),
                Wrap(
                  spacing: tokens.spaceXs,
                  runSpacing: tokens.spaceXs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(dateLabel, style: tokens.mono),
                    AtlasBadge(
                      label: item.badgeLabel,
                      highlighted: item.isFuture &&
                          item.kind == TimelineEntryKind.appointment,
                      muted: !(item.isFuture &&
                          item.kind == TimelineEntryKind.appointment),
                    ),
                    if (item.isPrivate)
                      const AtlasBadge(
                        label: 'Private',
                        icon: Icons.lock_outline,
                        muted: true,
                      ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Locate on timeline',
            iconSize: 18,
            onPressed: onLocate,
            icon: Icon(Icons.center_focus_weak, color: tokens.inkMuted),
          ),
        ],
      ),
    );
  }
}
