import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers.dart';
import '../../../../core/db/app_database.dart';
import '../../../../core/theme/lifeos_tokens.dart';
import '../../../../core/time/logical_date.dart';
import '../../../atlas/application/atlas_providers.dart';
import '../../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../application/plan_providers.dart';
import '../../domain/maintenance_engine.dart';
import '../../domain/recurrence_engine.dart';
import '../../domain/task_models.dart';

/// Modal paper sheet for creating and editing Anytime, Dated (single date,
/// optional time, reminder, recurrence), and Maintenance (day-timer + ~10%
/// To-Do Soon window) tasks with subtasks and Atlas goal links.
class TaskEditorSheet extends ConsumerStatefulWidget {
  const TaskEditorSheet({
    super.key,
    this.existingTaskId,
    this.initialKind,
    this.initialScheduledDate,
    this.initialLinkedGoalIds = const <String>{},
  });

  final String? existingTaskId;
  final TaskKind? initialKind;
  final String? initialScheduledDate;
  final Set<String> initialLinkedGoalIds;

  static Future<void> show(
    BuildContext context, {
    String? existingTaskId,
    TaskKind? initialKind,
    String? initialScheduledDate,
    Set<String> initialLinkedGoalIds = const <String>{},
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => TaskEditorSheet(
        existingTaskId: existingTaskId,
        initialKind: initialKind,
        initialScheduledDate: initialScheduledDate,
        initialLinkedGoalIds: initialLinkedGoalIds,
      ),
    );
  }

  @override
  ConsumerState<TaskEditorSheet> createState() => _TaskEditorSheetState();
}

class _TaskEditorSheetState extends ConsumerState<TaskEditorSheet> {
  static const List<({int iso, String label})> _weekdays = [
    (iso: 1, label: 'Mon'),
    (iso: 2, label: 'Tue'),
    (iso: 3, label: 'Wed'),
    (iso: 4, label: 'Thu'),
    (iso: 5, label: 'Fri'),
    (iso: 6, label: 'Sat'),
    (iso: 7, label: 'Sun'),
  ];

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _checklistInputController =
      TextEditingController();
  final TextEditingController _intervalController =
      TextEditingController(text: '30');

  bool _loading = false;
  bool _saving = false;
  String? _errorMessage;

  late TaskKind _kind;
  String? _scheduledDate;
  int? _dueTimeUtc;
  TaskPriority _priority = TaskPriority.none;
  RecurrenceFrequency? _recurrenceFreq;
  int _recurrenceInterval = 1;
  Set<int> _recurrenceByDay = <int>{};
  int? _recurrenceByMonthDay;
  int _maintenanceIntervalDays = 30;
  int? _maintenanceLeadDays;
  String? _lastCompletedDate;
  int? _reminderAtUtc;
  List<TaskChecklistItem> _checklist = <TaskChecklistItem>[];
  Set<String> _linkedGoalIds = <String>{};
  bool _isPrivate = false;

  bool get _isEditing => widget.existingTaskId != null;

  @override
  void initState() {
    super.initState();
    _kind = widget.initialKind ??
        (widget.initialScheduledDate != null
            ? TaskKind.dated
            : TaskKind.anytime);
    final todayIso = _today.toIsoString();
    _scheduledDate = widget.initialScheduledDate ??
        (_kind == TaskKind.dated ? todayIso : null);
    if (_kind == TaskKind.maintenance) {
      _lastCompletedDate = todayIso;
    }
    _linkedGoalIds = Set<String>.from(widget.initialLinkedGoalIds);
    if (_isEditing) {
      _loading = true;
      unawaited(_loadExisting());
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _checklistInputController.dispose();
    _intervalController.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    final db = ref.read(appDatabaseProvider);
    final task = await db.planDao.getTaskById(widget.existingTaskId!);
    if (!mounted) {
      return;
    }
    if (task == null) {
      setState(() {
        _loading = false;
        _errorMessage = 'Task not found.';
      });
      return;
    }
    final links = await db.planDao.getLinksForTask(task.id);
    if (!mounted) {
      return;
    }
    final rule = RecurrenceRule.tryParse(task.recurrenceRrule);
    final interval = task.maintenanceIntervalDays ?? 30;
    setState(() {
      _kind = TaskKind.resolveForRow(task);
      _titleController.text = task.title;
      _notesController.text = task.notesMd;
      _scheduledDate = task.scheduledDate ?? task.dueDate;
      _dueTimeUtc = task.dueTimeUtc;
      _priority = TaskPriority.fromDb(task.priority);
      _recurrenceFreq = rule?.frequency;
      _recurrenceInterval = rule?.interval ?? 1;
      _recurrenceByDay = Set<int>.from(rule?.byDay ?? const <int>[]);
      _recurrenceByMonthDay = rule?.byMonthDay;
      _maintenanceIntervalDays = interval;
      _intervalController.text = '$interval';
      _maintenanceLeadDays = task.maintenanceLeadDays;
      _lastCompletedDate = task.lastCompletedDate;
      _reminderAtUtc = task.reminderAtUtc;
      _checklist = List<TaskChecklistItem>.from(
        parseChecklistJson(task.checklistJson),
      );
      _linkedGoalIds = links
          .where((l) => l.targetType == 'goal')
          .map((l) => l.targetId)
          .toSet();
      _isPrivate = task.isPrivate;
      _loading = false;
    });
  }

  LogicalDate get _today => LogicalDate.today(
        rolloverHour: ref.read(dayRolloverHourProvider),
        clock: ref.read(atlasClockProvider),
      );

  RecurrenceRule? _buildCurrentRule() {
    final freq = _recurrenceFreq;
    if (freq == null) {
      return null;
    }
    return RecurrenceRule(
      frequency: freq,
      interval: _recurrenceInterval.clamp(1, 365),
      byDay: freq == RecurrenceFrequency.weekly
          ? _recurrenceByDay.toList()
          : const <int>[],
      byMonthDay:
          freq == RecurrenceFrequency.monthly ? _recurrenceByMonthDay : null,
    );
  }

  Future<void> _pickDate({
    required String? initialIso,
    required ValueChanged<String> onSelected,
  }) async {
    final fallback = _today;
    final parsed =
        initialIso == null ? fallback : (LogicalDate.tryParse(initialIso) ?? fallback);
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(parsed.year, parsed.month, parsed.day),
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) {
      return;
    }
    onSelected(LogicalDate(picked.year, picked.month, picked.day).toIsoString());
  }

  Future<void> _pickDueTime() async {
    final initial = _dueTimeUtc == null
        ? const TimeOfDay(hour: 17, minute: 0)
        : TimeOfDay.fromDateTime(
            DateTime.fromMillisecondsSinceEpoch(_dueTimeUtc!).toLocal(),
          );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null || !mounted) {
      return;
    }
    final anchor = _scheduledDate != null
        ? (LogicalDate.tryParse(_scheduledDate!) ?? _today)
        : _today;
    final localDt = DateTime(
      anchor.year,
      anchor.month,
      anchor.day,
      picked.hour,
      picked.minute,
    );
    setState(() {
      _scheduledDate ??= anchor.toIsoString();
      _dueTimeUtc = localDt.toUtc().millisecondsSinceEpoch;
    });
  }

  Future<void> _pickMaintenanceLastDoneDate() async {
    final today = _today;
    final initial = _lastCompletedDate == null
        ? today
        : (LogicalDate.tryParse(_lastCompletedDate!) ?? today);
    final cappedInitial = initial > today ? today : initial;
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(
        cappedInitial.year,
        cappedInitial.month,
        cappedInitial.day,
      ),
      firstDate: DateTime(1950),
      lastDate: DateTime(today.year, today.month, today.day),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _lastCompletedDate =
          LogicalDate(picked.year, picked.month, picked.day).toIsoString();
    });
  }

  Future<void> _pickReminderDateTime() async {
    final nowLocal = ref.read(atlasClockProvider)().toLocal();
    final baseDt = _reminderAtUtc != null
        ? DateTime.fromMillisecondsSinceEpoch(_reminderAtUtc!).toLocal()
        : (_scheduledDate != null
            ? (() {
                final d = LogicalDate.tryParse(_scheduledDate!);
                return d == null
                    ? nowLocal
                    : DateTime(d.year, d.month, d.day, 9, 0);
              })()
            : DateTime(nowLocal.year, nowLocal.month, nowLocal.day, 9, 0));

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: baseDt,
      firstDate: DateTime(nowLocal.year - 1),
      lastDate: DateTime(nowLocal.year + 10),
    );
    if (pickedDate == null || !mounted) {
      return;
    }
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(baseDt),
    );
    if (pickedTime == null || !mounted) {
      return;
    }
    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );
    setState(() => _reminderAtUtc = combined.toUtc().millisecondsSinceEpoch);
  }

  void _addChecklistItem() {
    final text = _checklistInputController.text.trim();
    if (text.isEmpty) {
      return;
    }
    final id = ref.read(uuidV7Provider).generate();
    setState(() {
      _checklist = [
        ..._checklist,
        TaskChecklistItem(id: id, text: text),
      ];
      _checklistInputController.clear();
    });
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _errorMessage = 'Please enter a task title.');
      return;
    }
    int? parsedInterval;
    if (_kind == TaskKind.maintenance) {
      parsedInterval = int.tryParse(_intervalController.text.trim());
      if (parsedInterval == null || parsedInterval < 1) {
        setState(
          () => _errorMessage = 'Enter a repeat interval of at least 1 day.',
        );
        return;
      }
    }
    // Capture any pending checklist text typed before tapping Save.
    final pendingSubtask = _checklistInputController.text.trim();
    final effectiveChecklist = pendingSubtask.isEmpty
        ? _checklist
        : [
            ..._checklist,
            TaskChecklistItem(
              id: ref.read(uuidV7Provider).generate(),
              text: pendingSubtask,
            ),
          ];

    setState(() {
      _saving = true;
      _errorMessage = null;
    });
    final repo = ref.read(planRepositoryProvider);
    final rule = _kind == TaskKind.dated ? _buildCurrentRule() : null;
    final scheduled = _kind == TaskKind.dated
        ? (_scheduledDate ?? _today.toIsoString())
        : null;
    final dueTime = _kind == TaskKind.dated ? _dueTimeUtc : null;
    final reminder = _kind == TaskKind.maintenance ? null : _reminderAtUtc;
    try {
      if (_isEditing) {
        await repo.updateTask(
          id: widget.existingTaskId!,
          title: title,
          notesMd: _notesController.text,
          kind: _kind,
          scheduledDate: scheduled,
          dueDate: null,
          dueTimeUtc: dueTime,
          priority: _priority,
          checklist: effectiveChecklist,
          recurrenceRrule: rule?.toRruleString(),
          maintenanceIntervalDays:
              _kind == TaskKind.maintenance ? parsedInterval : null,
          maintenanceLeadDays:
              _kind == TaskKind.maintenance ? _maintenanceLeadDays : null,
          lastCompletedDate:
              _kind == TaskKind.maintenance ? _lastCompletedDate : null,
          autoRollover: _kind == TaskKind.dated,
          reminderAtUtc: reminder,
          isPrivate: _isPrivate,
          linkedGoalIds: _linkedGoalIds,
        );
      } else {
        await repo.createTask(
          title: title,
          notesMd: _notesController.text,
          kind: _kind,
          scheduledDate: scheduled,
          dueDate: null,
          dueTimeUtc: dueTime,
          priority: _priority,
          checklist: effectiveChecklist,
          recurrenceRrule: rule?.toRruleString(),
          maintenanceIntervalDays:
              _kind == TaskKind.maintenance ? parsedInterval : null,
          maintenanceLeadDays:
              _kind == TaskKind.maintenance ? _maintenanceLeadDays : null,
          lastCompletedDate:
              _kind == TaskKind.maintenance ? _lastCompletedDate : null,
          autoRollover: _kind == TaskKind.dated,
          reminderAtUtc: reminder,
          isPrivate: _isPrivate,
          linkedGoalIds: _linkedGoalIds,
        );
      }
      if (mounted) {
        Navigator.of(context).pop();
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _errorMessage = 'Could not save task: $error';
        });
      }
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete task?'),
        content: const Text(
          'This removes the task and cancels any active reminder.',
        ),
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
    await ref.read(planRepositoryProvider).softDeleteTask(widget.existingTaskId!);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  String _formatDateTime(int epochMs) {
    final dt = DateTime.fromMillisecondsSinceEpoch(epochMs).toLocal();
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final suffix = dt.hour >= 12 ? 'PM' : 'AM';
    final iso = LogicalDate(dt.year, dt.month, dt.day).toIsoString();
    return '$iso · $hour12:$minute $suffix';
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
    final today = _today;
    final todayIso = today.toIsoString();
    final tomorrowIso = today.addDays(1).toIsoString();
    final goals =
        ref.watch(atlasGoalsStreamProvider).value ?? const <AtlasGoal>[];
    final currentRule = _buildCurrentRule();
    final nowLocal = ref.watch(atlasClockProvider)().toLocal();
    final viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.spaceLg,
        tokens.spaceMd,
        tokens.spaceLg,
        tokens.spaceLg + viewInsetsBottom,
      ),
      child: _loading
          ? SizedBox(
              height: 180,
              child: Center(
                child: CircularProgressIndicator(color: tokens.accent),
              ),
            )
          : ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.85,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AtlasSheetHandle(),
                  SizedBox(height: tokens.spaceMd),
                  Text(
                    _isEditing ? 'Edit Task' : 'New Task',
                    style: tokens.sectionTitle,
                  ),
                  SizedBox(height: tokens.spaceMd),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            key: const Key('task_title_field'),
                            controller: _titleController,
                            autofocus: !_isEditing,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Title',
                              hintText: 'What needs to happen?',
                            ),
                          ),
                          SizedBox(height: tokens.spaceMd),
                          TextField(
                            key: const Key('task_notes_field'),
                            controller: _notesController,
                            minLines: 2,
                            maxLines: 4,
                            decoration: const InputDecoration(
                              labelText: 'Notes',
                              hintText: 'Optional context or details',
                            ),
                          ),
                          SizedBox(height: tokens.spaceLg),
                          Text('Task Type', style: tokens.label),
                          SizedBox(height: tokens.spaceXs),
                          Wrap(
                            spacing: tokens.spaceXs,
                            runSpacing: tokens.spaceXs,
                            children: [
                              for (final kind in TaskKind.values)
                                ChoiceChip(
                                  key: Key('task_kind_${kind.dbValue}'),
                                  label: Text(kind.label),
                                  selected: _kind == kind,
                                  onSelected: (_) => setState(() {
                                    _kind = kind;
                                    _errorMessage = null;
                                    if (kind == TaskKind.dated) {
                                      _scheduledDate ??= todayIso;
                                    } else if (kind == TaskKind.maintenance) {
                                      _lastCompletedDate ??= todayIso;
                                    }
                                  }),
                                ),
                            ],
                          ),
                          SizedBox(height: tokens.spaceXs),
                          Text(
                            switch (_kind) {
                              TaskKind.anytime =>
                                'Do whenever — no date or overdue state.',
                              TaskKind.dated =>
                                'Due on one date, with optional time, reminder & recurrence.',
                              TaskKind.maintenance =>
                                'Repeats on a day timer counted since last done.',
                            },
                            style: tokens.caption,
                          ),
                          if (_kind == TaskKind.dated) ...[
                            SizedBox(height: tokens.spaceLg),
                            Text('Date', style: tokens.label),
                            SizedBox(height: tokens.spaceXs),
                            Wrap(
                              spacing: tokens.spaceXs,
                              runSpacing: tokens.spaceXs,
                              children: [
                                ChoiceChip(
                                  label: const Text('Today'),
                                  selected: _scheduledDate == todayIso,
                                  onSelected: (_) => setState(() {
                                    _scheduledDate = todayIso;
                                  }),
                                ),
                                ChoiceChip(
                                  label: const Text('Tomorrow'),
                                  selected: _scheduledDate == tomorrowIso,
                                  onSelected: (_) => setState(() {
                                    _scheduledDate = tomorrowIso;
                                  }),
                                ),
                                ActionChip(
                                  avatar: const Icon(
                                    Icons.calendar_today_outlined,
                                    size: 16,
                                  ),
                                  label: Text(
                                    _scheduledDate != null &&
                                            _scheduledDate != todayIso &&
                                            _scheduledDate != tomorrowIso
                                        ? _scheduledDate!
                                        : 'Pick Date',
                                  ),
                                  onPressed: () => unawaited(
                                    _pickDate(
                                      initialIso: _scheduledDate,
                                      onSelected: (iso) => setState(
                                        () => _scheduledDate = iso,
                                      ),
                                    ),
                                  ),
                                ),
                                ActionChip(
                                  avatar: const Icon(
                                    Icons.schedule_outlined,
                                    size: 16,
                                  ),
                                  label: Text(
                                    _dueTimeUtc == null
                                        ? 'Set Time'
                                        : _formatTimeOnly(_dueTimeUtc!),
                                  ),
                                  onPressed: () => unawaited(_pickDueTime()),
                                ),
                                if (_dueTimeUtc != null)
                                  ActionChip(
                                    label: const Text('Clear Time'),
                                    onPressed: () =>
                                        setState(() => _dueTimeUtc = null),
                                  ),
                              ],
                            ),
                          ],
                          if (_kind == TaskKind.maintenance) ...[
                            SizedBox(height: tokens.spaceLg),
                            Text('Repeat every (days)', style: tokens.label),
                            SizedBox(height: tokens.spaceXs),
                            TextField(
                              key: const Key('maintenance_interval_field'),
                              controller: _intervalController,
                              keyboardType: TextInputType.number,
                              onChanged: (raw) {
                                final parsed = int.tryParse(raw.trim());
                                if (parsed != null && parsed >= 1) {
                                  setState(
                                    () => _maintenanceIntervalDays = parsed,
                                  );
                                }
                              },
                              decoration: const InputDecoration(
                                hintText: 'e.g. 21, 30, 90',
                                suffixText: 'days',
                              ),
                            ),
                            SizedBox(height: tokens.spaceXs),
                            Wrap(
                              spacing: tokens.spaceXs,
                              runSpacing: tokens.spaceXs,
                              children: [
                                for (final preset in kMaintenanceIntervalPresets)
                                  ChoiceChip(
                                    visualDensity: VisualDensity.compact,
                                    label: Text('${preset}d'),
                                    selected:
                                        _maintenanceIntervalDays == preset,
                                    onSelected: (_) => setState(() {
                                      _maintenanceIntervalDays = preset;
                                      _intervalController.text = '$preset';
                                    }),
                                  ),
                              ],
                            ),
                            SizedBox(height: tokens.spaceLg),
                            Text('To-Do Soon window', style: tokens.label),
                            SizedBox(height: tokens.spaceXs),
                            Builder(
                              builder: (context) {
                                final safeInterval =
                                    _maintenanceIntervalDays < 1
                                        ? 1
                                        : _maintenanceIntervalDays;
                                final autoLead =
                                    computeAutoMaintenanceLeadDays(
                                  safeInterval,
                                );
                                final lastDone = _lastCompletedDate == null
                                    ? null
                                    : LogicalDate.tryParse(_lastCompletedDate!);
                                final preview = evaluateMaintenance(
                                  intervalDays: safeInterval,
                                  overrideLeadDays: _maintenanceLeadDays,
                                  lastCompletedDate: lastDone,
                                  today: today,
                                );
                                final statusLabel = switch (preview.status) {
                                  MaintenanceStatus.fresh => 'On Track',
                                  MaintenanceStatus.soon => 'To-Do Soon',
                                  MaintenanceStatus.overdue =>
                                    'Maintenance Overdue',
                                };
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: tokens.spaceXs,
                                      runSpacing: tokens.spaceXs,
                                      children: [
                                        ChoiceChip(
                                          key: const Key(
                                            'maintenance_lead_auto',
                                          ),
                                          label: Text(
                                            'Auto (${formatLeadWindowLabel(autoLead)})',
                                          ),
                                          selected:
                                              _maintenanceLeadDays == null,
                                          onSelected: (_) => setState(
                                            () => _maintenanceLeadDays = null,
                                          ),
                                        ),
                                        for (final preset
                                            in kMaintenanceLeadPresets)
                                          ChoiceChip(
                                            key: Key(
                                              'maintenance_lead_$preset',
                                            ),
                                            label: Text(
                                              formatLeadWindowLabel(preset),
                                            ),
                                            selected:
                                                _maintenanceLeadDays == preset,
                                            onSelected: (_) => setState(
                                              () =>
                                                  _maintenanceLeadDays = preset,
                                            ),
                                          ),
                                      ],
                                    ),
                                    SizedBox(height: tokens.spaceLg),
                                    Text('Last done', style: tokens.label),
                                    SizedBox(height: tokens.spaceXs),
                                    Wrap(
                                      spacing: tokens.spaceXs,
                                      runSpacing: tokens.spaceXs,
                                      children: [
                                        ChoiceChip(
                                          key: const Key(
                                            'maintenance_last_done_today',
                                          ),
                                          label: const Text('Today'),
                                          selected:
                                              _lastCompletedDate == todayIso,
                                          onSelected: (_) => setState(
                                            () => _lastCompletedDate = todayIso,
                                          ),
                                        ),
                                        ChoiceChip(
                                          key: const Key(
                                            'maintenance_last_done_due_now',
                                          ),
                                          label: const Text('Due now'),
                                          selected: _lastCompletedDate ==
                                              today
                                                  .addDays(-safeInterval)
                                                  .toIsoString(),
                                          onSelected: (_) => setState(
                                            () => _lastCompletedDate = today
                                                .addDays(-safeInterval)
                                                .toIsoString(),
                                          ),
                                        ),
                                        ChoiceChip(
                                          key: const Key(
                                            'maintenance_last_done_never',
                                          ),
                                          label: const Text('Never'),
                                          selected: _lastCompletedDate == null,
                                          onSelected: (_) => setState(
                                            () => _lastCompletedDate = null,
                                          ),
                                        ),
                                        ActionChip(
                                          avatar: const Icon(
                                            Icons.calendar_today_outlined,
                                            size: 16,
                                          ),
                                          label: Text(
                                            _lastCompletedDate != null &&
                                                    _lastCompletedDate !=
                                                        todayIso &&
                                                    _lastCompletedDate !=
                                                        today
                                                            .addDays(
                                                              -safeInterval,
                                                            )
                                                            .toIsoString()
                                                ? _lastCompletedDate!
                                                : 'Pick Date',
                                          ),
                                          onPressed: () => unawaited(
                                            _pickMaintenanceLastDoneDate(),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: tokens.spaceSm),
                                    AtlasBadge(
                                      label:
                                          '${preview.statusBadgeLabel} · $statusLabel',
                                      icon: Icons.timelapse_outlined,
                                      highlighted: preview.status !=
                                          MaintenanceStatus.fresh,
                                      muted: preview.status ==
                                          MaintenanceStatus.fresh,
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                          SizedBox(height: tokens.spaceLg),
                          Text('Priority', style: tokens.label),
                          SizedBox(height: tokens.spaceXs),
                          Wrap(
                            spacing: tokens.spaceXs,
                            runSpacing: tokens.spaceXs,
                            children: [
                              for (final p in TaskPriority.values)
                                ChoiceChip(
                                  label: Text(p.label),
                                  selected: _priority == p,
                                  onSelected: (_) =>
                                      setState(() => _priority = p),
                                ),
                            ],
                          ),
                          if (_kind == TaskKind.dated) ...[
                            SizedBox(height: tokens.spaceLg),
                            Text('Recurrence', style: tokens.label),
                            SizedBox(height: tokens.spaceXs),
                            Wrap(
                              spacing: tokens.spaceXs,
                              runSpacing: tokens.spaceXs,
                              children: [
                                ChoiceChip(
                                  label: const Text('Off'),
                                  selected: _recurrenceFreq == null,
                                  onSelected: (_) => setState(() {
                                    _recurrenceFreq = null;
                                  }),
                                ),
                                for (final freq in RecurrenceFrequency.values)
                                  ChoiceChip(
                                    label: Text(
                                      switch (freq) {
                                        RecurrenceFrequency.daily => 'Daily',
                                        RecurrenceFrequency.weekly => 'Weekly',
                                        RecurrenceFrequency.monthly =>
                                          'Monthly',
                                      },
                                    ),
                                    selected: _recurrenceFreq == freq,
                                    onSelected: (_) => setState(() {
                                      _recurrenceFreq = freq;
                                      if (freq == RecurrenceFrequency.weekly &&
                                          _recurrenceByDay.isEmpty) {
                                        final anchor = _scheduledDate != null
                                            ? (LogicalDate.tryParse(
                                                    _scheduledDate!) ??
                                                today)
                                            : today;
                                        _recurrenceByDay = {anchor.weekday};
                                      }
                                      if (freq == RecurrenceFrequency.monthly &&
                                          _recurrenceByMonthDay == null) {
                                        final anchor = _scheduledDate != null
                                            ? (LogicalDate.tryParse(
                                                    _scheduledDate!) ??
                                                today)
                                            : today;
                                        _recurrenceByMonthDay = anchor.day;
                                      }
                                    }),
                                  ),
                              ],
                            ),
                            if (_recurrenceFreq != null) ...[
                              SizedBox(height: tokens.spaceSm),
                              Row(
                                children: [
                                  Text('Every', style: tokens.bodySecondary),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    onPressed: _recurrenceInterval > 1
                                        ? () => setState(
                                              () => _recurrenceInterval -= 1,
                                            )
                                        : null,
                                    icon:
                                        const Icon(Icons.remove_circle_outline),
                                  ),
                                  Text(
                                    '$_recurrenceInterval',
                                    style: tokens.mono,
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    onPressed: _recurrenceInterval < 30
                                        ? () => setState(
                                              () => _recurrenceInterval += 1,
                                            )
                                        : null,
                                    icon: const Icon(Icons.add_circle_outline),
                                  ),
                                  Expanded(
                                    child: Text(
                                      _recurrenceInterval == 1
                                          ? _recurrenceFreq!.singularUnit
                                              .toLowerCase()
                                          : _recurrenceFreq!.pluralUnit,
                                      style: tokens.bodySecondary,
                                    ),
                                  ),
                                ],
                              ),
                              if (_recurrenceFreq == RecurrenceFrequency.weekly)
                                Wrap(
                                  spacing: tokens.spaceXs,
                                  runSpacing: tokens.spaceXs,
                                  children: [
                                    for (final day in _weekdays)
                                      FilterChip(
                                        label: Text(day.label),
                                        selected:
                                            _recurrenceByDay.contains(day.iso),
                                        onSelected: (selected) {
                                          setState(() {
                                            if (selected) {
                                              _recurrenceByDay.add(day.iso);
                                            } else {
                                              _recurrenceByDay.remove(day.iso);
                                            }
                                          });
                                        },
                                      ),
                                  ],
                                ),
                              if (_recurrenceFreq ==
                                  RecurrenceFrequency.monthly)
                                Row(
                                  children: [
                                    Text(
                                      'Day of month',
                                      style: tokens.bodySecondary,
                                    ),
                                    const Spacer(),
                                    DropdownButton<int?>(
                                      value: _recurrenceByMonthDay,
                                      items: [
                                        const DropdownMenuItem<int?>(
                                          value: null,
                                          child: Text('Same day'),
                                        ),
                                        for (var d = 1; d <= 31; d++)
                                          DropdownMenuItem<int?>(
                                            value: d,
                                            child: Text('Day $d'),
                                          ),
                                      ],
                                      onChanged: (value) => setState(
                                        () => _recurrenceByMonthDay = value,
                                      ),
                                    ),
                                  ],
                                ),
                              if (currentRule != null) ...[
                                SizedBox(height: tokens.spaceXs),
                                AtlasBadge(
                                  label: currentRule.formatHumanLabel(),
                                  icon: Icons.repeat,
                                  highlighted: true,
                                ),
                              ],
                            ],
                          ],
                          if (_kind != TaskKind.maintenance) ...[
                            SizedBox(height: tokens.spaceLg),
                            Text('Reminder', style: tokens.label),
                            SizedBox(height: tokens.spaceXs),
                            Wrap(
                              spacing: tokens.spaceXs,
                              runSpacing: tokens.spaceXs,
                              children: [
                                ActionChip(
                                  avatar: const Icon(
                                    Icons.notifications_outlined,
                                    size: 16,
                                  ),
                                  label: Text(
                                    _reminderAtUtc == null
                                        ? 'Pick Date & Time'
                                        : _formatDateTime(_reminderAtUtc!),
                                  ),
                                  onPressed: () =>
                                      unawaited(_pickReminderDateTime()),
                                ),
                                ActionChip(
                                  label: const Text('Tomorrow 9:00 AM'),
                                  onPressed: () {
                                    final dt = DateTime(
                                      nowLocal.year,
                                      nowLocal.month,
                                      nowLocal.day + 1,
                                      9,
                                      0,
                                    );
                                    setState(
                                      () => _reminderAtUtc =
                                          dt.toUtc().millisecondsSinceEpoch,
                                    );
                                  },
                                ),
                                if (_reminderAtUtc != null)
                                  ActionChip(
                                    label: const Text('Clear'),
                                    onPressed: () =>
                                        setState(() => _reminderAtUtc = null),
                                  ),
                              ],
                            ),
                          ],
                          SizedBox(height: tokens.spaceLg),
                          Text('Subtasks', style: tokens.label),
                          SizedBox(height: tokens.spaceXs),
                          for (var i = 0; i < _checklist.length; i++)
                            Row(
                              children: [
                                Checkbox(
                                  visualDensity: VisualDensity.compact,
                                  value: _checklist[i].done,
                                  onChanged: (value) {
                                    setState(() {
                                      final updated =
                                          List<TaskChecklistItem>.from(
                                        _checklist,
                                      );
                                      updated[i] = updated[i]
                                          .copyWith(done: value ?? false);
                                      _checklist = updated;
                                    });
                                  },
                                ),
                                Expanded(
                                  child: Text(
                                    _checklist[i].text,
                                    style: _checklist[i].done
                                        ? tokens.bodySecondary.copyWith(
                                            decoration:
                                                TextDecoration.lineThrough,
                                          )
                                        : tokens.bodySecondary,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Remove subtask',
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => setState(() {
                                    final updated =
                                        List<TaskChecklistItem>.from(
                                      _checklist,
                                    )..removeAt(i);
                                    _checklist = updated;
                                  }),
                                  icon: Icon(
                                    Icons.close,
                                    size: 18,
                                    color: tokens.inkMuted,
                                  ),
                                ),
                              ],
                            ),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  key: const Key('task_subtask_input'),
                                  controller: _checklistInputController,
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) => _addChecklistItem(),
                                  decoration: const InputDecoration(
                                    hintText: 'Add a subtask…',
                                  ),
                                ),
                              ),
                              SizedBox(width: tokens.spaceXs),
                              IconButton(
                                key: const Key('task_subtask_add_button'),
                                tooltip: 'Add subtask',
                                onPressed: _addChecklistItem,
                                icon: Icon(
                                  Icons.add_circle_outline,
                                  color: tokens.accent,
                                ),
                              ),
                            ],
                          ),
                          if (goals.isNotEmpty) ...[
                            SizedBox(height: tokens.spaceLg),
                            Text('Link to Goals', style: tokens.label),
                            SizedBox(height: tokens.spaceXs),
                            Wrap(
                              spacing: tokens.spaceXs,
                              runSpacing: tokens.spaceXs,
                              children: [
                                for (final goal in goals)
                                  FilterChip(
                                    label: Text(goal.title),
                                    selected: _linkedGoalIds.contains(goal.id),
                                    onSelected: (selected) {
                                      setState(() {
                                        if (selected) {
                                          _linkedGoalIds.add(goal.id);
                                        } else {
                                          _linkedGoalIds.remove(goal.id);
                                        }
                                      });
                                    },
                                  ),
                              ],
                            ),
                          ],
                          SizedBox(height: tokens.spaceMd),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text('Private · No-MCP', style: tokens.body),
                            subtitle: Text(
                              'Keep hidden from external MCP queries.',
                              style: tokens.caption,
                            ),
                            value: _isPrivate,
                            onChanged: (value) =>
                                setState(() => _isPrivate = value),
                          ),
                          if (_errorMessage != null) ...[
                            SizedBox(height: tokens.spaceSm),
                            Text(
                              _errorMessage!,
                              style: tokens.caption.copyWith(
                                color: tokens.accent,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: tokens.spaceMd),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: tokens.spaceSm,
                      runSpacing: tokens.spaceXs,
                      children: [
                        if (_isEditing)
                          TextButton.icon(
                            onPressed: _saving
                                ? null
                                : () => unawaited(_confirmDelete()),
                            icon: const Icon(Icons.delete_outline, size: 18),
                            label: const Text('Delete'),
                          )
                        else
                          const SizedBox.shrink(),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton(
                              onPressed: _saving
                                  ? null
                                  : () => Navigator.of(context).pop(),
                              child: const Text('Cancel'),
                            ),
                            SizedBox(width: tokens.spaceSm),
                            FilledButton(
                              key: const Key('task_save_button'),
                              onPressed:
                                  _saving ? null : () => unawaited(_save()),
                              child: Text(
                                _isEditing ? 'Save Changes' : 'Save Task',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
