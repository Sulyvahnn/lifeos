import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/lifeos_tokens.dart';
import '../features/atlas/presentation/atlas_tab.dart';
import '../features/data_centre/presentation/data_tab.dart';
import '../features/journal/presentation/today_tab.dart';
import '../features/plan/presentation/plan_tab.dart';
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

/// Primary 4-tab LifeOS shell with responsive bottom bar / rail, top utility
/// actions, and persistent Quick-Add FAB.
class LifeOsShell extends ConsumerWidget {
  const LifeOsShell({super.key});

  static const double _railBreakpoint = 720;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final selectedTab = ref.watch(selectedTabProvider);
    final selectedIndex = _destinations.indexWhere((d) => d.tab == selectedTab);
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= _railBreakpoint;

    void onSelectIndex(int index) {
      ref.read(selectedTabProvider.notifier).select(_destinations[index].tab);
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
          : DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: tokens.hairline,
                    width: tokens.borderWidth,
                  ),
                ),
              ),
              child: NavigationBar(
                selectedIndex: selectedIndex,
                onDestinationSelected: onSelectIndex,
                destinations: [
                  for (final destination in _destinations)
                    NavigationDestination(
                      icon: Icon(destination.icon),
                      selectedIcon: Icon(destination.selectedIcon),
                      label: destination.label,
                    ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Quick Add',
        onPressed: () => QuickAddSheet.show(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
