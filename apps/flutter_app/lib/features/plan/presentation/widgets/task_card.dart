import 'package:material_ui/material_ui.dart';

import '../../../../app/widgets/paper_card.dart';
import '../../../../core/theme/lifeos_tokens.dart';
import '../../../../core/time/logical_date.dart';
import '../../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../domain/maintenance_engine.dart';
import '../../domain/task_models.dart';

/// Compact warm-paper card representing an Anytime, Dated, or Maintenance Task
/// with 1-tap completion/reset, kind-specific badges & timer bar, quick-action
/// popup, and an expandable inline checklist.
class TaskCard extends StatefulWidget {
  const TaskCard({
    super.key,
    required this.view,
    this.showDate = false,
    this.today,
    this.onTap,
    this.onToggleComplete,
    this.onToggleChecklistItem,
    this.onReschedule,
    this.onDelete,
  });

  final TaskView view;
  final bool showDate;
  final LogicalDate? today;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onToggleComplete;
  final void Function(String itemId, bool done)? onToggleChecklistItem;
  final ValueChanged<String?>? onReschedule;
  final VoidCallback? onDelete;

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  bool _checklistExpanded = false;

  String _formatTime(int epochMs) {
    final dt = DateTime.fromMillisecondsSinceEpoch(epochMs).toLocal();
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final suffix = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.month}/${dt.day} $hour12:$minute $suffix';
  }

  String _formatTimeOnly(int epochMs) {
    final dt = DateTime.fromMillisecondsSinceEpoch(epochMs).toLocal();
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final suffix = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$minute $suffix';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final view = widget.view;
    final task = view.task;
    final isDone = view.status == TaskStatus.done;
    final isMaintenance = view.kind == TaskKind.maintenance;
    final maintenance = view.maintenance;
    final isMaintDoneToday =
        isMaintenance && !isDone && maintenance?.daysSinceLastDone == 0;
    final hasMenu = widget.onReschedule != null ||
        (isMaintenance && widget.onToggleComplete != null && !isDone) ||
        widget.onTap != null ||
        widget.onDelete != null;
    final baseDate = widget.today ?? LogicalDate.today();

    final checkboxTooltip = isDone
        ? 'Reopen task'
        : isMaintenance
            ? (isMaintDoneToday
                ? 'Done today · tap to log again'
                : 'Mark done & reset timer')
            : 'Complete task';

    final checkboxIcon = isDone
        ? Icons.check_circle
        : isMaintDoneToday
            ? Icons.check_circle_outline
            : Icons.radio_button_unchecked;

    final checkboxColor = (isDone || isMaintDoneToday)
        ? tokens.accent
        : (view.priority == TaskPriority.high ||
                (isMaintenance &&
                    maintenance?.status == MaintenanceStatus.overdue))
            ? tokens.accent
            : tokens.inkSecondary;

    return PaperCard(
      subtle: isDone,
      padding: EdgeInsets.all(tokens.spaceMd),
      onTap: widget.onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Tooltip(
                message: checkboxTooltip,
                child: InkResponse(
                  key: Key('task_checkbox_${task.id}'),
                  radius: 20,
                  onTap: widget.onToggleComplete == null
                      ? null
                      : () => widget.onToggleComplete!(!isDone),
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: 1,
                      right: tokens.spaceSm,
                      bottom: tokens.spaceXs,
                    ),
                    child: Icon(
                      checkboxIcon,
                      color: checkboxColor,
                      size: 22,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: isDone
                          ? tokens.cardTitle.copyWith(
                              color: tokens.inkSecondary,
                              decoration: TextDecoration.lineThrough,
                            )
                          : tokens.cardTitle,
                    ),
                    if (task.notesMd.trim().isNotEmpty) ...[
                      SizedBox(height: tokens.spaceXs / 2),
                      Text(
                        task.notesMd.trim(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.caption,
                      ),
                    ],
                    if (isMaintenance && !isDone && maintenance != null) ...[
                      SizedBox(height: tokens.spaceSm),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(tokens.radiusPill),
                        child: LinearProgressIndicator(
                          value: maintenance.progress,
                          minHeight: 4,
                          backgroundColor: tokens.hairline,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            maintenance.status == MaintenanceStatus.fresh
                                ? tokens.inkSecondary
                                : tokens.accent,
                          ),
                        ),
                      ),
                    ],
                    if (_hasBadges(view)) ...[
                      SizedBox(height: tokens.spaceXs),
                      Wrap(
                        spacing: tokens.spaceXs,
                        runSpacing: tokens.spaceXs,
                        children: [
                          if (view.kind == TaskKind.dated && view.isOverdue)
                            AtlasBadge(
                              label: view.overdueDays > 0
                                  ? 'Overdue · ${view.overdueDays}d'
                                  : 'Overdue',
                              icon: Icons.schedule_outlined,
                              highlighted: true,
                            ),
                          if (isMaintenance && !isDone && maintenance != null) ...[
                            AtlasBadge(
                              label: maintenance.statusBadgeLabel,
                              highlighted:
                                  maintenance.status != MaintenanceStatus.fresh,
                              muted:
                                  maintenance.status == MaintenanceStatus.fresh,
                            ),
                            AtlasBadge(
                              label: maintenance.elapsedSummary,
                              icon: Icons.loop,
                              muted: true,
                            ),
                            if (maintenance.hasCustomLead)
                              AtlasBadge(
                                label:
                                    'Soon: ${formatLeadWindowLabel(maintenance.effectiveLeadDays)}',
                                muted: true,
                              ),
                          ],
                          if (isMaintenance && isDone)
                            const AtlasBadge(
                              label: 'Maintenance',
                              icon: Icons.loop,
                              muted: true,
                            ),
                          if (view.priority != TaskPriority.none)
                            AtlasBadge(
                              label: view.priority.label,
                              highlighted:
                                  view.priority == TaskPriority.high && !isDone,
                              muted: view.priority == TaskPriority.low || isDone,
                            ),
                          if (view.kind == TaskKind.dated &&
                              widget.showDate &&
                              view.effectiveDateIso != null)
                            AtlasBadge(
                              label: view.effectiveDateIso!,
                              icon: Icons.calendar_today_outlined,
                              muted: true,
                            ),
                          if (view.kind == TaskKind.dated &&
                              task.dueTimeUtc != null)
                            AtlasBadge(
                              label: _formatTimeOnly(task.dueTimeUtc!),
                              icon: Icons.access_time,
                              muted: true,
                            ),
                          if (view.kind == TaskKind.dated &&
                              view.recurrence != null)
                            AtlasBadge(
                              label: view.recurrence!.formatHumanLabel(),
                              icon: Icons.repeat,
                              muted: true,
                            ),
                          if (!isMaintenance &&
                              task.reminderAtUtc != null &&
                              view.isActive)
                            AtlasBadge(
                              label: _formatTime(task.reminderAtUtc!),
                              icon: Icons.notifications_active_outlined,
                              muted: true,
                            ),
                          if (view.checklist.isNotEmpty)
                            InkWell(
                              borderRadius:
                                  BorderRadius.circular(tokens.radiusPill),
                              onTap: () => setState(
                                () => _checklistExpanded = !_checklistExpanded,
                              ),
                              child: AtlasBadge(
                                label:
                                    '${view.completedChecklistCount}/${view.checklist.length}',
                                icon: _checklistExpanded
                                    ? Icons.expand_less
                                    : Icons.checklist_outlined,
                                muted: true,
                              ),
                            ),
                          if (task.isPrivate)
                            const AtlasBadge(
                              label: 'Private',
                              icon: Icons.lock_outline,
                              muted: true,
                            ),
                          for (final link in view.linkedGoals)
                            AtlasBadge(
                              label: link.title,
                              icon: Icons.explore_outlined,
                              muted: true,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (hasMenu)
                PopupMenuButton<String>(
                  tooltip: 'Task actions',
                  padding: EdgeInsets.zero,
                  iconSize: 20,
                  icon: Icon(Icons.more_horiz, color: tokens.inkMuted),
                  onSelected: (value) {
                    switch (value) {
                      case 'reset_timer':
                        widget.onToggleComplete?.call(true);
                      case 'today':
                        widget.onReschedule?.call(baseDate.toIsoString());
                      case 'tomorrow':
                        widget.onReschedule?.call(
                          baseDate.addDays(1).toIsoString(),
                        );
                      case 'anytime':
                        widget.onReschedule?.call(null);
                      case 'edit':
                        widget.onTap?.call();
                      case 'delete':
                        widget.onDelete?.call();
                    }
                  },
                  itemBuilder: (context) => [
                    if (isMaintenance &&
                        widget.onToggleComplete != null &&
                        !isDone)
                      const PopupMenuItem<String>(
                        value: 'reset_timer',
                        child: Text('Reset Timer (Done Today)'),
                      ),
                    if (!isMaintenance && widget.onReschedule != null) ...[
                      if (view.kind == TaskKind.anytime)
                        const PopupMenuItem<String>(
                          value: 'today',
                          child: Text('Schedule for Today'),
                        ),
                      PopupMenuItem<String>(
                        value: 'tomorrow',
                        child: Text(
                          view.kind == TaskKind.anytime
                              ? 'Schedule for Tomorrow'
                              : 'Move to Tomorrow',
                        ),
                      ),
                      if (view.kind == TaskKind.dated)
                        const PopupMenuItem<String>(
                          value: 'anytime',
                          child: Text('Make Anytime'),
                        ),
                    ],
                    if (widget.onTap != null)
                      const PopupMenuItem<String>(
                        value: 'edit',
                        child: Text('Edit'),
                      ),
                    if (widget.onDelete != null)
                      const PopupMenuItem<String>(
                        value: 'delete',
                        child: Text('Delete'),
                      ),
                  ],
                ),
            ],
          ),
          if (_checklistExpanded && view.checklist.isNotEmpty) ...[
            SizedBox(height: tokens.spaceSm),
            Divider(height: 1, color: tokens.hairline),
            SizedBox(height: tokens.spaceXs),
            for (final item in view.checklist)
              InkWell(
                borderRadius: BorderRadius.circular(tokens.radiusSm),
                onTap: widget.onToggleChecklistItem == null
                    ? null
                    : () => widget.onToggleChecklistItem!(item.id, !item.done),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: tokens.spaceXs),
                  child: Row(
                    children: [
                      Icon(
                        item.done
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        size: 18,
                        color: item.done ? tokens.accent : tokens.inkMuted,
                      ),
                      SizedBox(width: tokens.spaceSm),
                      Expanded(
                        child: Text(
                          item.text,
                          style: item.done
                              ? tokens.bodySecondary.copyWith(
                                  decoration: TextDecoration.lineThrough,
                                )
                              : tokens.bodySecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  bool _hasBadges(TaskView view) {
    final task = view.task;
    final isMaintenance = view.kind == TaskKind.maintenance;
    return isMaintenance ||
        (view.kind == TaskKind.dated && view.isOverdue) ||
        view.priority != TaskPriority.none ||
        (view.kind == TaskKind.dated &&
            widget.showDate &&
            view.effectiveDateIso != null) ||
        (view.kind == TaskKind.dated && task.dueTimeUtc != null) ||
        (view.kind == TaskKind.dated && view.recurrence != null) ||
        (!isMaintenance && task.reminderAtUtc != null && view.isActive) ||
        view.checklist.isNotEmpty ||
        task.isPrivate ||
        view.linkedGoals.isNotEmpty;
  }
}
