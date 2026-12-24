import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/widgets/paper_card.dart';
import '../../../core/theme/lifeos_tokens.dart';
import '../../../core/time/age_calculator.dart';
import '../../../core/time/logical_date.dart';
import '../../atlas/application/atlas_providers.dart';
import '../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../log_nodes/application/log_node_providers.dart';
import '../../log_nodes/domain/log_schema_models.dart';
import '../../log_nodes/presentation/sheets/log_node_editor_sheet.dart';
import '../../log_nodes/presentation/widgets/log_node_card.dart';

/// `Today` tab displaying the live [LogicalDate] header, upcoming appointments,
/// today's and recent Log Nodes, and Phase 1.4 sparse journal shell.
class TodayTab extends ConsumerWidget {
  const TodayTab({super.key});

  String _formatRolloverHour(int hour) {
    if (hour == 0) {
      return '12:00 AM';
    }
    return '$hour:00 AM';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final rolloverHour = ref.watch(dayRolloverHourProvider);
    final profileName = ref.watch(profileNameProvider);
    final profileBirthdateRaw = ref.watch(profileBirthdateProvider);
    final today = LogicalDate.today(
      rolloverHour: rolloverHour,
      clock: ref.watch(atlasClockProvider),
    );

    final birthDate = profileBirthdateRaw == null
        ? null
        : LogicalDate.tryParse(profileBirthdateRaw);
    final ageSummary = birthDate == null
        ? null
        : AgeCalculator.calculate(
            birthDate: birthDate,
            targetDate: today,
          ).formatShort();
    final identityParts = <String>[
      if (profileName != null && profileName.isNotEmpty) profileName,
      ?ageSummary,
    ];
    final identityLine = identityParts.isEmpty ? null : identityParts.join(' · ');

    final upcomingAppointments =
        ref.watch(upcomingAppointmentViewsProvider).value ??
            const <LogNodeEntryView>[];
    final upcomingIds = upcomingAppointments.map((a) => a.node.id).toSet();
    final todayLogs = (ref.watch(todayLogNodeViewsProvider).value ??
            const <LogNodeEntryView>[])
        .where((v) => !upcomingIds.contains(v.node.id))
        .toList(growable: false);
    final recentLogs = (ref.watch(recentLogNodeViewsProvider).value ??
            const <LogNodeEntryView>[])
        .where((v) => v.node.logicalDate != today.toIsoString())
        .where((v) => !upcomingIds.contains(v.node.id))
        .take(5)
        .toList(growable: false);

    return ListView(
      padding: EdgeInsets.all(tokens.spaceLg),
      children: [
        Text('Today', style: tokens.label),
        SizedBox(height: tokens.spaceXs),
        Text(today.toIsoString(), style: tokens.displayTitle),
        if (identityLine != null) ...[
          SizedBox(height: tokens.spaceXs),
          Text(identityLine, style: tokens.bodySecondary),
        ],
        if (rolloverHour > 0) ...[
          SizedBox(height: tokens.spaceXs),
          Text(
            'Logical day rolls over at ${_formatRolloverHour(rolloverHour)}',
            style: tokens.caption,
          ),
        ],
        SizedBox(height: tokens.spaceXl),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Sparse Daily Journal', style: tokens.sectionTitle),
              SizedBox(height: tokens.spaceSm),
              Text(
                'Your paper page is ready. Sparse birth-to-future navigation, '
                'inline @goal and #milestone mentions, attached Log Nodes, and '
                'the "On This Day" echo arrive in Phase 1.4.',
                style: tokens.bodySecondary,
              ),
            ],
          ),
        ),
        SizedBox(height: tokens.spaceMd),
        PaperCard(
          subtle: true,
          child: Row(
            children: [
              Icon(Icons.storage_outlined, color: tokens.inkSecondary),
              SizedBox(width: tokens.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Local SQLite + FTS5 Ready', style: tokens.cardTitle),
                    Text(
                      'Offline-first Drift schema, HLC clock, and design tokens '
                      'are initialized.',
                      style: tokens.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (upcomingAppointments.isNotEmpty) ...[
          SizedBox(height: tokens.spaceXl),
          Row(
            children: [
              Expanded(
                child: Text('Upcoming Appointments', style: tokens.sectionTitle),
              ),
              AtlasBadge(label: '${upcomingAppointments.length}'),
            ],
          ),
          SizedBox(height: tokens.spaceSm),
          for (var i = 0; i < upcomingAppointments.length; i++) ...[
            LogNodeCard(
              view: upcomingAppointments[i],
              showDate: true,
              onTap: () => unawaited(
                LogNodeEditorSheet.show(
                  context,
                  schemaId: upcomingAppointments[i].node.schemaId,
                  existingNodeId: upcomingAppointments[i].node.id,
                ),
              ),
              onComplete: () => unawaited(
                ref.read(logNodeRepositoryProvider).setLogNodeStatus(
                      upcomingAppointments[i].node.id,
                      LogNodeStatus.completed,
                    ),
              ),
            ),
            if (i != upcomingAppointments.length - 1)
              SizedBox(height: tokens.spaceSm),
          ],
        ],
        if (todayLogs.isNotEmpty) ...[
          SizedBox(height: tokens.spaceXl),
          Row(
            children: [
              Expanded(
                child: Text("Today's Logs", style: tokens.sectionTitle),
              ),
              AtlasBadge(label: '${todayLogs.length}'),
            ],
          ),
          SizedBox(height: tokens.spaceSm),
          for (var i = 0; i < todayLogs.length; i++) ...[
            LogNodeCard(
              view: todayLogs[i],
              onTap: () => unawaited(
                LogNodeEditorSheet.show(
                  context,
                  schemaId: todayLogs[i].node.schemaId,
                  existingNodeId: todayLogs[i].node.id,
                ),
              ),
              onComplete: todayLogs[i].nodeKind == LogNodeKind.appointment &&
                      todayLogs[i].status == LogNodeStatus.scheduled
                  ? () => unawaited(
                        ref.read(logNodeRepositoryProvider).setLogNodeStatus(
                              todayLogs[i].node.id,
                              LogNodeStatus.completed,
                            ),
                      )
                  : null,
            ),
            if (i != todayLogs.length - 1) SizedBox(height: tokens.spaceSm),
          ],
        ],
        if (recentLogs.isNotEmpty) ...[
          SizedBox(height: tokens.spaceXl),
          Row(
            children: [
              Expanded(
                child: Text('Recent Logs', style: tokens.sectionTitle),
              ),
              AtlasBadge(label: '${recentLogs.length}', muted: true),
            ],
          ),
          SizedBox(height: tokens.spaceSm),
          for (var i = 0; i < recentLogs.length; i++) ...[
            LogNodeCard(
              view: recentLogs[i],
              showDate: true,
              onTap: () => unawaited(
                LogNodeEditorSheet.show(
                  context,
                  schemaId: recentLogs[i].node.schemaId,
                  existingNodeId: recentLogs[i].node.id,
                ),
              ),
            ),
            if (i != recentLogs.length - 1) SizedBox(height: tokens.spaceSm),
          ],
        ],
      ],
    );
  }
}
