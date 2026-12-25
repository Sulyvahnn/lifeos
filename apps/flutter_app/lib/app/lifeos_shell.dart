import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/notifications/notification_models.dart';
import '../core/quick_add/quick_add_deeplink.dart';
import '../core/theme/lifeos_tokens.dart';
import '../features/atlas/presentation/atlas_tab.dart';
import '../features/data_centre/presentation/data_tab.dart';
import '../features/journal/presentation/sheets/journal_snippet_sheet.dart';
import '../features/journal/presentation/today_tab.dart';
import '../features/log_nodes/application/log_node_providers.dart';
import '../features/log_nodes/domain/log_schema_models.dart';
import '../features/log_nodes/presentation/sheets/log_node_editor_sheet.dart';
import '../features/plan/application/plan_providers.dart';
import '../features/plan/presentation/plan_tab.dart';
import '../features/plan/presentation/sheets/task_editor_sheet.dart';
import '../features/settings/presentation/settings_sheet.dart';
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
    tab: LifeOsTab.atlas,
    label: 'Atlas',
    icon: Icons.explore_outlined,
    selectedIcon: Icons.explore,
    page: AtlasTab(),
  ),
  _TabDestination(
    tab: LifeOsTab.plan,
    label: 'Plan',
    icon: Icons.calendar_today_outlined,
    selectedIcon: Icons.calendar_today,
    page: PlanTab(),
  ),
  _TabDestination(
    tab: LifeOsTab.data,
    label: 'Data',
    icon: Icons.analytics_outlined,
    selectedIcon: Icons.analytics,
    page: DataTab(),
  ),
];

/// Primary 4-tab LifeOS shell with a centered Quick-Add button integrated
/// between Atlas and Plan on compact screens, and a responsive rail on wider
/// displays.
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

  @override
  Widget build(BuildContext context) {
    ref.watch(starterSchemasBootstrapProvider);
    final tokens = context.tokens;
    final selectedTab = ref.watch(selectedTabProvider);
    final selectedIndex = _destinations.indexWhere((d) => d.tab == selectedTab);
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= LifeOsShell._railBreakpoint;

    void onSelectIndex(int index) {
      ref.read(selectedTabProvider.notifier).select(_destinations[index].tab);
    }

    void onQuickAdd() {
      QuickAddSheet.show(context);
    }

    final content = IndexedStack(
      index: selectedIndex,
      children: [
        for (final destination in _destinations) destination.page,
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('LifeOS'),
        actions: [
          IconButton(
            tooltip: 'Search',
            onPressed: () => SearchSheet.show(context),
            icon: Icon(Icons.search, color: tokens.inkSecondary),
          ),
          IconButton(
            tooltip: 'MCP Activity',
            onPressed: () {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(
                    content: Text(
                      'MCP Inbox & Audit Log arrive in Phase 3.4.',
                    ),
                  ),
                );
            },
            icon: Icon(Icons.inbox_outlined, color: tokens.inkSecondary),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => SettingsSheet.show(context),
            icon: Icon(Icons.settings_outlined, color: tokens.inkSecondary),
          ),
          SizedBox(width: tokens.spaceXs),
        ],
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
                Expanded(child: content),
              ],
            )
          : content,
      bottomNavigationBar: useRail
          ? null
          : _LifeOsBottomBar(
              selectedIndex: selectedIndex,
              onSelectIndex: onSelectIndex,
              onQuickAdd: onQuickAdd,
            ),
    );
  }
}

class _LifeOsBottomBar extends StatelessWidget {
  const _LifeOsBottomBar({
    required this.selectedIndex,
    required this.onSelectIndex,
    required this.onQuickAdd,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelectIndex;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return DecoratedBox(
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
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: tokens.spaceXs,
              vertical: tokens.spaceSm,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _BottomBarTabItem(
                  destination: _destinations[0],
                  selected: selectedIndex == 0,
                  onTap: () => onSelectIndex(0),
                ),
                _BottomBarTabItem(
                  destination: _destinations[1],
                  selected: selectedIndex == 1,
                  onTap: () => onSelectIndex(1),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: tokens.spaceXs),
                  child: _BottomBarQuickAddButton(onPressed: onQuickAdd),
                ),
                _BottomBarTabItem(
                  destination: _destinations[2],
                  selected: selectedIndex == 2,
                  onTap: () => onSelectIndex(2),
                ),
                _BottomBarTabItem(
                  destination: _destinations[3],
                  selected: selectedIndex == 3,
                  onTap: () => onSelectIndex(3),
                ),
              ],
            ),
          ),
        ),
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
                horizontal: tokens.spaceLg,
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
