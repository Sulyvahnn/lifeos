import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/theme/lifeos_tokens.dart';
import '../../core/time/logical_date.dart';
import '../../features/atlas/application/atlas_providers.dart';
import '../../features/atlas/presentation/sheets/era_editor_sheet.dart';
import '../../features/atlas/presentation/sheets/goal_editor_sheet.dart';
import '../../features/atlas/presentation/sheets/region_editor_sheet.dart';
import '../../features/atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../features/data_centre/application/data_centre_providers.dart';
import '../../features/data_centre/domain/saved_view_models.dart';
import '../../features/journal/application/journal_providers.dart';
import '../../features/journal/presentation/sheets/journal_snippet_sheet.dart';
import '../../features/log_nodes/application/log_node_providers.dart';
import '../../features/log_nodes/domain/log_schema_models.dart';
import '../../features/log_nodes/domain/starter_log_schemas.dart';
import '../../features/log_nodes/presentation/sheets/log_node_editor_sheet.dart';
import '../../features/log_nodes/presentation/sheets/schema_editor_sheet.dart';
import '../../features/plan/application/plan_providers.dart';
import '../../features/plan/domain/task_models.dart';
import '../../features/plan/presentation/sheets/task_editor_sheet.dart';
import '../providers.dart';
import 'paper_card.dart';

/// Context-aware 2-tap Quick Add sheet that highlights creation actions
/// tailored to the current screen at the top, followed by pinned Logs, Task,
/// and Journal Snippet shortcuts.
class QuickAddSheet extends ConsumerWidget {
  const QuickAddSheet({
    super.key,
    this.initialLogicalDate,
  });

  final String? initialLogicalDate;

  static Future<void> show(
    BuildContext context, {
    String? initialLogicalDate,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => QuickAddSheet(
        initialLogicalDate: initialLogicalDate,
      ),
    );
  }

  String _subtitleForBundle(LogSchemaBundle bundle) {
    final fields = bundle.definition?.activeFields ?? const [];
    if (bundle.nodeKind == LogNodeKind.appointment) {
      return 'Future-dated log with reminders';
    }
    if (fields.isEmpty) {
      return 'Log a new ${bundle.schema.name} entry';
    }
    final labels = fields.take(3).map((f) => f.label).join(', ');
    return fields.length > 3 ? '$labels & more' : labels;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    ref.watch(starterSchemasBootstrapProvider);

    final activeTab = ref.watch(selectedTabProvider);
    final planSubView = ref.watch(planSubViewProvider);
    final planTaskFilter = ref.watch(planTaskFilterProvider);
    final dataSubView = ref.watch(dataTabSubViewProvider);
    final rolloverHour = ref.watch(dayRolloverHourProvider);
    final clock = ref.watch(atlasClockProvider);
    final todayIso =
        LogicalDate.today(rolloverHour: rolloverHour, clock: clock)
            .toIsoString();
    final journalIso = ref.watch(activeJournalDateProvider).toIsoString();
    final calendarIso = ref.watch(activePlanCalendarDateProvider).toIsoString();
    final effectiveDate = initialLogicalDate ??
        switch (activeTab) {
          LifeOsTab.today => journalIso,
          LifeOsTab.plan when planSubView == PlanSubView.calendar => calendarIso,
          _ => todayIso,
        };
    final initialTaskKind = switch (activeTab) {
      LifeOsTab.plan
          when planSubView == PlanSubView.tasks &&
              planTaskFilter == PlanTaskFilter.anytime =>
        TaskKind.anytime,
      LifeOsTab.plan
          when planSubView == PlanSubView.tasks &&
              planTaskFilter == PlanTaskFilter.maintenance =>
        TaskKind.maintenance,
      _ => TaskKind.dated,
    };
    final effectiveTaskDate =
        initialTaskKind == TaskKind.dated ? effectiveDate : null;

    final pinnedAsync = ref.watch(pinnedQuickAddSchemaBundlesProvider);
    final allBundles = ref.watch(allLogSchemaBundlesProvider).value ??
        const <LogSchemaBundle>[];
    final regions = ref.watch(atlasAllRegionsStreamProvider).value ??
        const <AtlasRegion>[];
    final activeRegions =
        regions.where((r) => r.archivedAtUtc == null).toList(growable: false);

    LogSchemaBundle? appointmentBundle;
    for (final bundle in allBundles) {
      if (bundle.nodeKind == LogNodeKind.appointment && !bundle.isArchived) {
        appointmentBundle = bundle;
        break;
      }
    }

    Widget buildLogTile(LogSchemaBundle bundle, {String? labelOverride}) {
      return _QuickAddTile(
        label: labelOverride ?? bundle.schema.name,
        subtitle: _subtitleForBundle(bundle),
        icon: resolveLogSchemaIcon(bundle.schema.iconKey),
        trailingBadge: bundle.nodeKind == LogNodeKind.appointment
            ? 'Appt'
            : (bundle.schema.prefillLastValues ? 'Repeat' : null),
        onTap: () {
          final rootNavigator = Navigator.of(context);
          rootNavigator.pop();
          unawaited(
            LogNodeEditorSheet.show(
              rootNavigator.context,
              schemaId: bundle.schema.id,
              initialLogicalDate: effectiveDate,
            ),
          );
        },
      );
    }

    Widget buildTaskTile() {
      return _QuickAddTile(
        label: 'Task',
        subtitle: 'Anytime, dated, or maintenance timer',
        icon: Icons.check_circle_outline,
        onTap: () {
          final rootNavigator = Navigator.of(context);
          rootNavigator.pop();
          unawaited(
            TaskEditorSheet.show(
              rootNavigator.context,
              initialKind: initialTaskKind,
              initialScheduledDate: effectiveTaskDate,
            ),
          );
        },
      );
    }

    Widget buildJournalTile() {
      return _QuickAddTile(
        label: 'Journal Snippet',
        subtitle: 'Append Markdown with @goal mentions',
        icon: Icons.edit_note_outlined,
        onTap: () {
          final rootNavigator = Navigator.of(context);
          rootNavigator.pop();
          unawaited(
            JournalSnippetSheet.show(
              rootNavigator.context,
              initialLogicalDate: effectiveDate,
            ),
          );
        },
      );
    }

    final suggestedTiles = <Widget>[];
    final promotedSchemaIds = <String>{};
    var taskPromoted = false;
    var journalPromoted = false;
    String? suggestedHeading;

    switch (activeTab) {
      case LifeOsTab.today:
        suggestedHeading = 'For Today';
        suggestedTiles.add(buildJournalTile());
        journalPromoted = true;
        suggestedTiles.add(buildTaskTile());
        taskPromoted = true;
      case LifeOsTab.plan:
        suggestedHeading =
            planSubView == PlanSubView.calendar ? 'For Calendar' : 'For Tasks';
        if (planSubView == PlanSubView.calendar) {
          if (appointmentBundle != null) {
            suggestedTiles.add(buildLogTile(appointmentBundle));
            promotedSchemaIds.add(appointmentBundle.schema.id);
          }
          suggestedTiles.add(buildTaskTile());
          taskPromoted = true;
        } else {
          suggestedTiles.add(buildTaskTile());
          taskPromoted = true;
          if (appointmentBundle != null) {
            suggestedTiles.add(buildLogTile(appointmentBundle));
            promotedSchemaIds.add(appointmentBundle.schema.id);
          }
        }
      case LifeOsTab.atlas:
        suggestedHeading = 'For Atlas';
        suggestedTiles.add(
          _QuickAddTile(
            label: 'New Goal',
            subtitle: 'Track manual, milestones, or a log metric',
            icon: Icons.flag_outlined,
            onTap: () {
              final rootNavigator = Navigator.of(context);
              rootNavigator.pop();
              if (activeRegions.isEmpty) {
                unawaited(RegionEditorSheet.show(rootNavigator.context));
              } else {
                unawaited(
                  GoalEditorSheet.show(
                    rootNavigator.context,
                    availableRegions: activeRegions,
                  ),
                );
              }
            },
          ),
        );
        suggestedTiles.add(
          _QuickAddTile(
            label: 'New Life Chapter',
            subtitle: 'Frame an era across your life timeline',
            icon: Icons.auto_stories_outlined,
            onTap: () {
              final rootNavigator = Navigator.of(context);
              rootNavigator.pop();
              unawaited(
                EraEditorSheet.show(
                  rootNavigator.context,
                  availableRegions: activeRegions,
                ),
              );
            },
          ),
        );
        suggestedTiles.add(
          _QuickAddTile(
            label: 'New Region',
            subtitle: 'Create a broad life area for goals',
            icon: Icons.explore_outlined,
            onTap: () {
              final rootNavigator = Navigator.of(context);
              rootNavigator.pop();
              unawaited(RegionEditorSheet.show(rootNavigator.context));
            },
          ),
        );
      case LifeOsTab.data:
        if (dataSubView == DataTabSubView.types) {
          suggestedHeading = 'For Log Types';
          suggestedTiles.add(
            _QuickAddTile(
              label: 'New Log Type',
              subtitle: 'Define custom fields, units, and quick-add pins',
              icon: Icons.tune_outlined,
              onTap: () {
                final rootNavigator = Navigator.of(context);
                rootNavigator.pop();
                unawaited(SchemaEditorSheet.show(rootNavigator.context));
              },
            ),
          );
        } else {
          final activeBundle = dataSubView == DataTabSubView.charts
              ? ref.watch(resolvedChartSchemaBundleProvider)
              : ref.watch(resolvedTableSchemaBundleProvider);
          if (activeBundle != null && !activeBundle.isArchived) {
            suggestedHeading =
                dataSubView == DataTabSubView.charts ? 'For Charts' : 'For Logs';
            suggestedTiles.add(
              buildLogTile(
                activeBundle,
                labelOverride: 'Log ${activeBundle.schema.name}',
              ),
            );
            promotedSchemaIds.add(activeBundle.schema.id);
          }
        }
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.spaceLg,
        tokens.spaceMd,
        tokens.spaceLg,
        tokens.spaceXl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AtlasSheetHandle(),
          SizedBox(height: tokens.spaceLg),
          Text('Quick Add', style: tokens.sectionTitle),
          SizedBox(height: tokens.spaceXs / 2),
          Text(
            'Pinned logs, tasks, and journal snippets.',
            style: tokens.bodySecondary,
          ),
          SizedBox(height: tokens.spaceLg),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (suggestedTiles.isNotEmpty) ...[
                    if (suggestedHeading != null) ...[
                      Text(
                        suggestedHeading,
                        style:
                            tokens.caption.copyWith(color: tokens.inkSecondary),
                      ),
                      SizedBox(height: tokens.spaceXs),
                    ],
                    for (final tile in suggestedTiles) ...[
                      tile,
                      SizedBox(height: tokens.spaceSm),
                    ],
                    Divider(
                      height: tokens.spaceMd,
                      thickness: tokens.borderWidth,
                      color: tokens.hairline,
                    ),
                    SizedBox(height: tokens.spaceXs),
                  ],
                  ...pinnedAsync.when(
                    loading: () => [
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: tokens.spaceMd),
                        child: Center(
                          child: CircularProgressIndicator(color: tokens.accent),
                        ),
                      ),
                    ],
                    error: (error, _) => [
                      Text(
                        'Unable to load log types: $error',
                        style: tokens.bodySecondary,
                      ),
                      SizedBox(height: tokens.spaceSm),
                    ],
                    data: (bundles) {
                      final remaining = bundles
                          .where((b) => !promotedSchemaIds.contains(b.schema.id))
                          .toList(growable: false);
                      if (bundles.isEmpty) {
                        return [
                          PaperCard(
                            subtle: true,
                            padding: EdgeInsets.all(tokens.spaceMd),
                            child: Text(
                              'No log types pinned yet. Pin one in Data → Types.',
                              style: tokens.bodySecondary,
                            ),
                          ),
                          SizedBox(height: tokens.spaceSm),
                        ];
                      }
                      return [
                        for (final bundle in remaining) ...[
                          buildLogTile(bundle),
                          SizedBox(height: tokens.spaceSm),
                        ],
                      ];
                    },
                  ),
                  if (!taskPromoted) ...[
                    buildTaskTile(),
                    SizedBox(height: tokens.spaceSm),
                  ],
                  if (!journalPromoted) buildJournalTile(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAddTile extends StatelessWidget {
  const _QuickAddTile({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.trailingBadge,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final String? trailingBadge;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return PaperCard(
      subtle: true,
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spaceMd,
        vertical: tokens.spaceMd,
      ),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(tokens.spaceSm),
            decoration: BoxDecoration(
              color: tokens.surface,
              borderRadius: BorderRadius.circular(tokens.radiusSm),
              border: Border.all(
                color: tokens.hairline,
                width: tokens.borderWidth,
              ),
            ),
            child: Icon(icon, color: tokens.inkPrimary),
          ),
          SizedBox(width: tokens.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: tokens.cardTitle),
                Text(subtitle, style: tokens.caption),
              ],
            ),
          ),
          if (trailingBadge != null) ...[
            AtlasBadge(label: trailingBadge!, muted: true),
            SizedBox(width: tokens.spaceXs),
          ],
          Icon(Icons.chevron_right, color: tokens.inkMuted),
        ],
      ),
    );
  }
}
