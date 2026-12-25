import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/notifications/notification_models.dart';
import '../core/quick_add/quick_add_deeplink.dart';
import '../core/theme/lifeos_theme.dart';
import '../core/theme/lifeos_tokens.dart';
import '../features/atlas/application/atlas_providers.dart';
import '../features/atlas/presentation/atlas_tab.dart';
import '../features/atlas/presentation/widgets/atlas_progress_bar.dart';
import '../features/data_centre/application/data_centre_providers.dart';
import '../features/data_centre/domain/saved_view_models.dart';
import '../features/data_centre/presentation/data_tab.dart';
import '../features/data_centre/presentation/sheets/saved_views_sheet.dart';
import '../features/data_centre/presentation/views/data_tables_view.dart';
import '../features/journal/application/journal_providers.dart';
import '../features/journal/presentation/sheets/journal_snippet_sheet.dart';
import '../features/journal/presentation/today_tab.dart';
import '../features/log_nodes/application/log_node_providers.dart';
import '../features/log_nodes/domain/log_schema_models.dart';
import '../features/log_nodes/presentation/sheets/log_node_editor_sheet.dart';
import '../features/plan/application/plan_providers.dart';
import '../features/plan/presentation/plan_tab.dart';
import '../features/plan/presentation/sheets/media_store_photo_sheet.dart';
import '../features/plan/presentation/sheets/task_editor_sheet.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/timeline/application/timeline_providers.dart';
import '../features/timeline/presentation/life_timeline_view.dart';
import 'providers.dart';
import 'widgets/quick_add_sheet.dart';
import 'widgets/search_sheet.dart';

class _TabDestination {
  const _TabDestination({
    required this.tab,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.page,
  });

  final LifeOsTab tab;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget page;
}

const List<_TabDestination> _destinations = <_TabDestination>[
  _TabDestination(
    tab: LifeOsTab.today,
    label: 'Today',
    icon: Icons.book_outlined,
    selectedIcon: Icons.book,
    page: TodayTab(),
  ),
  _TabDestination(
    tab: LifeOsTab.plan,
    label: 'Plan',
    icon: Icons.calendar_today_outlined,
    selectedIcon: Icons.calendar_today,
    page: PlanTab(),
  ),
  _TabDestination(
    tab: LifeOsTab.atlas,
    label: 'Atlas',
    icon: Icons.explore_outlined,
    selectedIcon: Icons.explore,
    page: AtlasTab(),
  ),
  _TabDestination(
    tab: LifeOsTab.data,
    label: 'Data',
    icon: Icons.analytics_outlined,
    selectedIcon: Icons.analytics,
    page: DataTab(),
  ),
];

/// Ordered flat sequence of destinations stepped through when swiping left or
/// right directly on the bottom navigation dock.
class _DockViewSlot {
  const _DockViewSlot({
    required this.tab,
    this.planSubView,
    this.atlasSubView,
    this.dataSubView,
  });

  final LifeOsTab tab;
  final PlanSubView? planSubView;
  final AtlasSubView? atlasSubView;
  final DataTabSubView? dataSubView;
}

const List<_DockViewSlot> _dockSequence = <_DockViewSlot>[
  _DockViewSlot(tab: LifeOsTab.today),
  _DockViewSlot(tab: LifeOsTab.plan, planSubView: PlanSubView.calendar),
  _DockViewSlot(tab: LifeOsTab.plan, planSubView: PlanSubView.tasks),
  _DockViewSlot(tab: LifeOsTab.atlas, atlasSubView: AtlasSubView.regions),
  _DockViewSlot(tab: LifeOsTab.atlas, atlasSubView: AtlasSubView.eras),
  _DockViewSlot(tab: LifeOsTab.atlas, atlasSubView: AtlasSubView.timeline),
  _DockViewSlot(tab: LifeOsTab.data, dataSubView: DataTabSubView.logs),
  _DockViewSlot(tab: LifeOsTab.data, dataSubView: DataTabSubView.charts),
  _DockViewSlot(tab: LifeOsTab.data, dataSubView: DataTabSubView.types),
];

class _SubTabItem {
  const _SubTabItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
}

/// Primary LifeOS shell with a slim per-view top ribbon, persistent global
/// Saved Views / Search / Settings controls, docked bottom sub-tabs above the
/// `Today · Plan · Atlas · Data · [+]` bottom bar (with edge-to-edge Android
/// nav bar blending and horizontal dock swipe), and a responsive left rail on
/// wide displays.
class LifeOsShell extends ConsumerStatefulWidget {
  const LifeOsShell({super.key});

  static const double _railBreakpoint = 720;

  @override
  ConsumerState<LifeOsShell> createState() => _LifeOsShellState();
}

class _LifeOsShellState extends ConsumerState<LifeOsShell>
    with WidgetsBindingObserver {
  final QuickAddDeepLinkBridge _deepLinkBridge = QuickAddDeepLinkBridge();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _deepLinkBridge.listen(_handleQuickAddRoute);
    ref
        .read(notificationPlatformProvider)
        .listenForActions(_handleNotificationAction);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_checkInitialDeepLink());
      unawaited(_syncAlarmsAndPendingActions());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _deepLinkBridge.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_syncAlarmsAndPendingActions());
    }
  }

  Future<void> _syncAlarmsAndPendingActions() async {
    if (!mounted) {
      return;
    }
    final engine = ref.read(notificationEngineProvider);
    await engine.drainPendingShadeActions(
      onCompleteTask: _completeTaskFromShade,
      onCompleteAppointment: _completeAppointmentFromShade,
    );
    if (!mounted) {
      return;
    }
    await engine.rescheduleAllActiveAlarms();
  }

  void _handleNotificationAction(PendingNotificationAction action) {
    if (!mounted) {
      return;
    }
    unawaited(
      ref.read(notificationEngineProvider).handleShadeAction(
            stateId: action.stateId,
            action: action.action,
            snoozeMinutes: action.snoozeMinutes,
            onCompleteTask: _completeTaskFromShade,
            onCompleteAppointment: _completeAppointmentFromShade,
          ),
    );
  }

  Future<void> _completeTaskFromShade(String taskId) async {
    final task = await ref.read(appDatabaseProvider).planDao.getTaskById(taskId);
    if (task == null || task.status == 'done') {
      return;
    }
    await ref.read(planRepositoryProvider).toggleTaskCompleted(
          taskId,
          completed: true,
        );
  }

  Future<void> _completeAppointmentFromShade(String nodeId) async {
    final node =
        await ref.read(appDatabaseProvider).logNodeDao.getLogNodeById(nodeId);
    if (node == null || node.status == 'completed') {
      return;
    }
    await ref.read(logNodeRepositoryProvider).setLogNodeStatus(
          nodeId,
          LogNodeStatus.completed,
        );
  }

  Future<void> _checkInitialDeepLink() async {
    final route = await _deepLinkBridge.consumeInitialRoute();
    if (route != null && mounted) {
      await _handleQuickAddRoute(route);
    }
  }

  Future<void> _handleQuickAddRoute(QuickAddRoute route) async {
    await ref.read(starterSchemasBootstrapProvider.future);
    if (!mounted) {
      return;
    }
    final slug = route.schemaSlug;
    if (slug == null) {
      await QuickAddSheet.show(context);
      return;
    }
    if (slug == 'journal') {
      await JournalSnippetSheet.show(context);
      return;
    }
    if (slug == 'task') {
      await TaskEditorSheet.show(context);
      return;
    }
    final schema =
        await ref.read(appDatabaseProvider).logNodeDao.getSchemaBySlug(slug);
    if (!mounted) {
      return;
    }
    if (schema != null) {
      await LogNodeEditorSheet.show(context, schemaId: schema.id);
    } else {
      await QuickAddSheet.show(context);
    }
  }

  int _currentDockIndex({
    required LifeOsTab tab,
    required PlanSubView planSub,
    required AtlasSubView atlasSub,
    required DataTabSubView dataSub,
  }) {
    final idx = _dockSequence.indexWhere((slot) {
      if (slot.tab != tab) {
        return false;
      }
      return switch (tab) {
        LifeOsTab.today => true,
        LifeOsTab.plan => slot.planSubView == planSub,
        LifeOsTab.atlas => slot.atlasSubView == atlasSub,
        LifeOsTab.data => slot.dataSubView == dataSub,
      };
    });
    return idx < 0 ? 0 : idx;
  }

  void _stepDockSequence(int delta) {
    final currentTab = ref.read(selectedTabProvider);
    final idx = _currentDockIndex(
      tab: currentTab,
      planSub: ref.read(planSubViewProvider),
      atlasSub: ref.read(atlasSubViewProvider),
      dataSub: ref.read(dataTabSubViewProvider),
    );
    final nextIdx = idx + delta;
    if (nextIdx < 0 || nextIdx >= _dockSequence.length) {
      return;
    }
    final target = _dockSequence[nextIdx];
    if (target.tab != currentTab) {
      ref.read(atlasEditModeProvider.notifier).setEditing(false);
      ref.read(logTypesEditModeProvider.notifier).setEditing(false);
    }
    if (target.planSubView != null) {
      ref.read(planSubViewProvider.notifier).select(target.planSubView!);
    }
    if (target.atlasSubView != null) {
      ref.read(atlasSubViewProvider.notifier).select(target.atlasSubView!);
    }
    if (target.dataSubView != null) {
      ref.read(dataTabSubViewProvider.notifier).select(target.dataSubView!);
    }
    ref.read(selectedTabProvider.notifier).select(target.tab);
  }

  Future<void> _updateActiveSavedView(SavedViewItem view) async {
    final configJson = switch (view.kind) {
      SavedViewKind.table =>
        ref.read(tableViewConfigProvider).toJsonString(),
      SavedViewKind.chart =>
        ref.read(chartViewConfigProvider).toJsonString(),
      SavedViewKind.timeline => () {
          final snapshot = ref.read(activeTimelineSnapshotProvider);
          final current = ref.read(timelineViewConfigProvider);
          final updated = snapshot == null
              ? current
              : current.copyWith(
                  zoomLevel: snapshot.zoomLevel,
                  focusDateIso: snapshot.focusDateIso,
                );
          return updated.toJsonString();
        }(),
    };
    await ref.read(dataCentreRepositoryProvider).updateSavedView(
          id: view.id,
          configJson: configJson,
        );
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Updated "${view.name}".')),
        );
    }
  }

  List<_SubTabItem> _buildSubTabs({
    required LifeOsTab tab,
    required PlanSubView planSub,
    required AtlasSubView atlasSub,
    required DataTabSubView dataSub,
  }) {
    return switch (tab) {
      LifeOsTab.today => const <_SubTabItem>[],
      LifeOsTab.plan => <_SubTabItem>[
          _SubTabItem(
            label: 'Calendar',
            selected: planSub == PlanSubView.calendar,
            onTap: () => ref
                .read(planSubViewProvider.notifier)
                .select(PlanSubView.calendar),
          ),
          _SubTabItem(
            label: 'Tasks',
            selected: planSub == PlanSubView.tasks,
            onTap: () => ref
                .read(planSubViewProvider.notifier)
                .select(PlanSubView.tasks),
          ),
        ],
      LifeOsTab.atlas => <_SubTabItem>[
          _SubTabItem(
            label: 'Goals',
            selected: atlasSub == AtlasSubView.regions,
            onTap: () => ref
                .read(atlasSubViewProvider.notifier)
                .select(AtlasSubView.regions),
          ),
          _SubTabItem(
            label: 'Chapters',
            selected: atlasSub == AtlasSubView.eras,
            onTap: () => ref
                .read(atlasSubViewProvider.notifier)
                .select(AtlasSubView.eras),
          ),
          _SubTabItem(
            label: 'Timeline',
            selected: atlasSub == AtlasSubView.timeline,
            onTap: () => ref
                .read(atlasSubViewProvider.notifier)
                .select(AtlasSubView.timeline),
          ),
        ],
      LifeOsTab.data => <_SubTabItem>[
          _SubTabItem(
            label: 'Logs',
            selected: dataSub == DataTabSubView.logs,
            onTap: () => ref
                .read(dataTabSubViewProvider.notifier)
                .select(DataTabSubView.logs),
          ),
          _SubTabItem(
            label: 'Charts',
            selected: dataSub == DataTabSubView.charts,
            onTap: () => ref
                .read(dataTabSubViewProvider.notifier)
                .select(DataTabSubView.charts),
          ),
          _SubTabItem(
            label: 'Types',
            selected: dataSub == DataTabSubView.types,
            onTap: () => ref
                .read(dataTabSubViewProvider.notifier)
                .select(DataTabSubView.types),
          ),
        ],
    };
  }

  List<Widget> _buildTopBarActions({
    required LifeOsTokens tokens,
    required LifeOsTab tab,
    required PlanSubView planSub,
    required AtlasSubView atlasSub,
    required DataTabSubView dataSub,
    required bool hasActiveSavedView,
  }) {
    final actions = <Widget>[];

    switch (tab) {
      case LifeOsTab.today:
        actions.add(
          IconButton(
            key: const Key('today_see_photos_button'),
            tooltip: 'See photos',
            onPressed: () => unawaited(
              openPhotosForDate(
                context,
                ref,
                ref.read(activeJournalDateProvider),
              ),
            ),
            icon: Icon(Icons.photo_library_outlined, color: tokens.inkSecondary),
          ),
        );
      case LifeOsTab.plan:
        if (planSub == PlanSubView.tasks) {
          final hasFilter = ref.watch(planShowCompletedTasksProvider);
          actions.add(
            _FilterIconButton(
              hasActiveFilter: hasFilter,
              onPressed: () => unawaited(PlanTaskFilterSheet.show(context)),
            ),
          );
        }
      case LifeOsTab.atlas:
        if (atlasSub == AtlasSubView.regions) {
          final goalFilter = ref.watch(atlasGoalFilterProvider);
          final showArchived = ref.watch(atlasShowArchivedRegionsProvider);
          final isEditing = ref.watch(atlasEditModeProvider);
          actions.add(
            _FilterIconButton(
              hasActiveFilter:
                  goalFilter != AtlasGoalFilter.all || showArchived,
              onPressed: () => unawaited(AtlasFilterSheet.show(context)),
            ),
          );
          actions.add(
            IconButton(
              key: const Key('top_edit_button'),
              tooltip: isEditing ? 'Done editing' : 'Edit Atlas',
              onPressed: () =>
                  ref.read(atlasEditModeProvider.notifier).toggle(),
              icon: Icon(
                isEditing ? Icons.check : Icons.edit_outlined,
                color: isEditing ? tokens.accent : tokens.inkSecondary,
              ),
            ),
          );
        } else if (atlasSub == AtlasSubView.eras) {
          final isEditing = ref.watch(atlasEditModeProvider);
          actions.add(
            IconButton(
              key: const Key('top_edit_button'),
              tooltip: isEditing ? 'Done editing' : 'Edit Chapters',
              onPressed: () =>
                  ref.read(atlasEditModeProvider.notifier).toggle(),
              icon: Icon(
                isEditing ? Icons.check : Icons.edit_outlined,
                color: isEditing ? tokens.accent : tokens.inkSecondary,
              ),
            ),
          );
        } else {
          final timelineCfg = ref.watch(timelineViewConfigProvider);
          final hasFilter =
              timelineCfg.enabledLayers.length < TimelineLayer.values.length ||
                  timelineCfg.searchQuery.trim().isNotEmpty ||
                  (timelineCfg.schemaFilterId != null &&
                      timelineCfg.schemaFilterId!.isNotEmpty);
          actions.add(
            _FilterIconButton(
              hasActiveFilter: hasFilter,
              onPressed: () => unawaited(TimelineFilterSheet.show(context)),
            ),
          );
        }
      case LifeOsTab.data:
        if (dataSub == DataTabSubView.logs) {
          final tableCfg = ref.watch(tableViewConfigProvider);
          actions.add(
            _FilterIconButton(
              hasActiveFilter: tableCfg.activeFilterCount > 0,
              onPressed: () => unawaited(LogsFilterSheet.show(context)),
            ),
          );
        } else if (dataSub == DataTabSubView.types) {
          final isEditing = ref.watch(logTypesEditModeProvider);
          actions.add(
            IconButton(
              key: const Key('top_edit_button'),
              tooltip: isEditing ? 'Done editing' : 'Edit Log Types',
              onPressed: () =>
                  ref.read(logTypesEditModeProvider.notifier).toggle(),
              icon: Icon(
                isEditing ? Icons.check : Icons.edit_outlined,
                color: isEditing ? tokens.accent : tokens.inkSecondary,
              ),
            ),
          );
        }
    }

    actions.addAll([
      IconButton(
        key: const Key('saved_views_button'),
        tooltip: 'Saved Views',
        onPressed: () => unawaited(SavedViewsSheet.show(context)),
        icon: Icon(
          hasActiveSavedView ? Icons.bookmarks : Icons.bookmarks_outlined,
          color: hasActiveSavedView ? tokens.accent : tokens.inkSecondary,
        ),
      ),
      IconButton(
        tooltip: 'Search',
        onPressed: () => unawaited(SearchSheet.show(context)),
        icon: Icon(Icons.search, color: tokens.inkSecondary),
      ),
      IconButton(
        tooltip: 'Settings',
        onPressed: () => unawaited(SettingsPage.push(context)),
        icon: Icon(Icons.settings_outlined, color: tokens.inkSecondary),
      ),
      SizedBox(width: tokens.spaceXs),
    ]);

    return actions;
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(starterSchemasBootstrapProvider);
    final tokens = context.tokens;
    final brightness = Theme.of(context).brightness;
    final selectedTab = ref.watch(selectedTabProvider);
    final planSub = ref.watch(planSubViewProvider);
    final atlasSub = ref.watch(atlasSubViewProvider);
    final dataSub = ref.watch(dataTabSubViewProvider);
    final selectedIndex = _destinations.indexWhere((d) => d.tab == selectedTab);
    final activeDestination = _destinations[selectedIndex];
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= LifeOsShell._railBreakpoint;

    final activeViewId = ref.watch(activeSavedViewIdProvider);
    final savedItems =
        ref.watch(savedViewItemsProvider).value ?? const <SavedViewItem>[];
    SavedViewItem? activeView;
    if (activeViewId != null) {
      for (final item in savedItems) {
        if (item.id == activeViewId) {
          activeView = item;
          break;
        }
      }
    }

    final showActiveSavedViewBar = activeView != null &&
        switch (activeView.kind) {
          SavedViewKind.table =>
            selectedTab == LifeOsTab.data && dataSub == DataTabSubView.logs,
          SavedViewKind.chart =>
            selectedTab == LifeOsTab.data && dataSub == DataTabSubView.charts,
          SavedViewKind.timeline =>
            selectedTab == LifeOsTab.atlas && atlasSub == AtlasSubView.timeline,
        };

    final subTabs = _buildSubTabs(
      tab: selectedTab,
      planSub: planSub,
      atlasSub: atlasSub,
      dataSub: dataSub,
    );

    void onSelectIndex(int index) {
      final nextTab = _destinations[index].tab;
      if (nextTab != selectedTab) {
        ref.read(atlasEditModeProvider.notifier).setEditing(false);
        ref.read(logTypesEditModeProvider.notifier).setEditing(false);
      }
      ref.read(selectedTabProvider.notifier).select(nextTab);
    }

    void onQuickAdd() {
      unawaited(QuickAddSheet.show(context));
    }

    final contentColumn = Column(
      children: [
        if (showActiveSavedViewBar)
          Padding(
            padding: EdgeInsets.fromLTRB(
              tokens.spaceLg,
              tokens.spaceSm,
              tokens.spaceLg,
              0,
            ),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.spaceSm,
                vertical: tokens.spaceXs,
              ),
              decoration: BoxDecoration(
                color: tokens.accentSoft,
                borderRadius: BorderRadius.circular(tokens.radiusSm),
                border: Border.all(
                  color: tokens.accent.withValues(alpha: 0.4),
                  width: tokens.borderWidth,
                ),
              ),
              child: Row(
                children: [
                  const AtlasBadge(label: 'View', highlighted: true),
                  SizedBox(width: tokens.spaceSm),
                  Expanded(
                    child: Text(
                      activeView.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.caption.copyWith(color: tokens.inkPrimary),
                    ),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.symmetric(horizontal: tokens.spaceSm),
                    ),
                    onPressed: () =>
                        unawaited(_updateActiveSavedView(activeView!)),
                    child: const Text('Update'),
                  ),
                  IconButton(
                    tooltip: 'Dismiss active view',
                    iconSize: 16,
                    visualDensity: VisualDensity.compact,
                    onPressed: () => ref
                        .read(activeSavedViewIdProvider.notifier)
                        .setId(null),
                    icon: Icon(Icons.close, color: tokens.inkSecondary),
                  ),
                ],
              ),
            ),
          ),
        Expanded(
          child: IndexedStack(
            index: selectedIndex,
            children: [
              for (final destination in _destinations) destination.page,
            ],
          ),
        ),
        if (useRail && subTabs.isNotEmpty)
          DecoratedBox(
            decoration: BoxDecoration(
              color: tokens.surface,
              border: Border(
                top: BorderSide(
                  color: tokens.hairline,
                  width: tokens.borderWidth,
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: _DockedSubTabStrip(items: subTabs),
            ),
          ),
      ],
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: LifeOsTheme.systemOverlayStyleFor(brightness),
      child: Scaffold(
        extendBody: false,
        appBar: AppBar(
          title: Text(activeDestination.label),
          actions: _buildTopBarActions(
            tokens: tokens,
            tab: selectedTab,
            planSub: planSub,
            atlasSub: atlasSub,
            dataSub: dataSub,
            hasActiveSavedView: activeView != null,
          ),
        ),
        body: useRail
            ? Row(
                children: [
                  NavigationRail(
                    selectedIndex: selectedIndex,
                    onDestinationSelected: onSelectIndex,
                    labelType: NavigationRailLabelType.all,
                    leading: Padding(
                      padding: EdgeInsets.symmetric(vertical: tokens.spaceSm),
                      child: _BottomBarQuickAddButton(onPressed: onQuickAdd),
                    ),
                    destinations: [
                      for (final destination in _destinations)
                        NavigationRailDestination(
                          icon: Icon(destination.icon),
                          selectedIcon: Icon(destination.selectedIcon),
                          label: Text(destination.label),
                        ),
                    ],
                  ),
                  VerticalDivider(
                    width: tokens.borderWidth,
                    thickness: tokens.borderWidth,
                    color: tokens.hairline,
                  ),
                  Expanded(child: contentColumn),
                ],
              )
            : contentColumn,
        bottomNavigationBar: useRail
            ? null
            : _LifeOsBottomDock(
                selectedIndex: selectedIndex,
                subTabs: subTabs,
                onSelectIndex: onSelectIndex,
                onQuickAdd: onQuickAdd,
                onHorizontalStep: _stepDockSequence,
              ),
      ),
    );
  }
}

class _FilterIconButton extends StatelessWidget {
  const _FilterIconButton({
    required this.hasActiveFilter,
    required this.onPressed,
  });

  final bool hasActiveFilter;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return IconButton(
      key: const Key('top_filter_button'),
      tooltip: 'Filter',
      onPressed: onPressed,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(
            Icons.tune_outlined,
            color: hasActiveFilter ? tokens.accent : tokens.inkSecondary,
          ),
          if (hasActiveFilter)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: tokens.accent,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LifeOsBottomDock extends StatelessWidget {
  const _LifeOsBottomDock({
    required this.selectedIndex,
    required this.subTabs,
    required this.onSelectIndex,
    required this.onQuickAdd,
    required this.onHorizontalStep,
  });

  final int selectedIndex;
  final List<_SubTabItem> subTabs;
  final ValueChanged<int> onSelectIndex;
  final VoidCallback onQuickAdd;
  final ValueChanged<int> onHorizontalStep;

  void _handleHorizontalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity < -180) {
      onHorizontalStep(1);
    } else if (velocity > 180) {
      onHorizontalStep(-1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return GestureDetector(
      key: const Key('bottom_nav_dock'),
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: _handleHorizontalDragEnd,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.surface,
          border: Border(
            top: BorderSide(
              color: tokens.hairline,
              width: tokens.borderWidth,
            ),
          ),
        ),
        child: Material(
          color: tokens.surface,
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (subTabs.isNotEmpty) ...[
                  _DockedSubTabStrip(items: subTabs),
                  Divider(
                    height: tokens.borderWidth,
                    thickness: tokens.borderWidth,
                    color: tokens.hairline,
                  ),
                ],
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    tokens.spaceXs,
                    tokens.spaceSm,
                    tokens.spaceSm,
                    tokens.spaceSm,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      for (var i = 0; i < _destinations.length; i++)
                        _BottomBarTabItem(
                          destination: _destinations[i],
                          selected: selectedIndex == i,
                          onTap: () => onSelectIndex(i),
                        ),
                      SizedBox(width: tokens.spaceXs),
                      _BottomBarQuickAddButton(onPressed: onQuickAdd),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DockedSubTabStrip extends StatelessWidget {
  const _DockedSubTabStrip({required this.items});

  final List<_SubTabItem> items;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Padding(
      key: const Key('bottom_sub_tab_bar'),
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spaceSm,
        vertical: tokens.spaceXs,
      ),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: InkWell(
                onTap: item.onTap,
                borderRadius: BorderRadius.circular(tokens.radiusPill),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: tokens.spaceXs + 2),
                  decoration: BoxDecoration(
                    color: item.selected ? tokens.accentSoft : null,
                    borderRadius: BorderRadius.circular(tokens.radiusPill),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: item.selected
                        ? tokens.label.copyWith(color: tokens.inkPrimary)
                        : tokens.caption.copyWith(color: tokens.inkSecondary),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BottomBarTabItem extends StatelessWidget {
  const _BottomBarTabItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _TabDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radiusMd),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: tokens.spaceXs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: tokens.spaceMd,
                  vertical: tokens.spaceXs,
                ),
                decoration: BoxDecoration(
                  color: selected ? tokens.accentSoft : null,
                  borderRadius: BorderRadius.circular(tokens.radiusPill),
                ),
                child: Icon(
                  selected ? destination.selectedIcon : destination.icon,
                  color: selected ? tokens.accent : tokens.inkSecondary,
                ),
              ),
              SizedBox(height: tokens.spaceXs),
              Text(
                destination.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: selected
                    ? tokens.label.copyWith(color: tokens.inkPrimary)
                    : tokens.caption.copyWith(color: tokens.inkSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomBarQuickAddButton extends StatelessWidget {
  const _BottomBarQuickAddButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Tooltip(
      message: 'Quick Add',
      child: Semantics(
        button: true,
        label: 'Quick Add',
        child: Material(
          key: const Key('quick_add_button'),
          color: tokens.accent,
          borderRadius: BorderRadius.circular(tokens.radiusLg),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.spaceMd,
                vertical: tokens.spaceMd,
              ),
              child: Icon(
                Icons.add,
                color: tokens.accentOnColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
