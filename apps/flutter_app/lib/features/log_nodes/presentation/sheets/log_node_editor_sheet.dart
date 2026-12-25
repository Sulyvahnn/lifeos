import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers.dart';
import '../../../../app/widgets/paper_card.dart';
import '../../../../core/db/app_database.dart';
import '../../../../core/theme/lifeos_tokens.dart';
import '../../../../core/time/logical_date.dart';
import '../../../atlas/application/atlas_providers.dart';
import '../../../atlas/domain/atlas_models.dart';
import '../../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../application/log_node_providers.dart';
import '../../application/log_node_repository.dart';
import '../../domain/log_payload_validator.dart';
import '../../domain/log_schema_models.dart';
import '../../domain/log_summary_formatter.dart';
import '../../domain/prefill_engine.dart';
import '../../domain/starter_log_schemas.dart';
import '../widgets/dynamic_field_widgets.dart';

/// Modal bottom sheet creating or editing any schema-driven Log Node or
/// future-dated Appointment (supporting Repeat Last prefill, deprecated field
/// preservation, reminder chips, and Atlas goal links).
class LogNodeEditorSheet extends ConsumerStatefulWidget {
  const LogNodeEditorSheet({
    super.key,
    required this.schemaId,
    this.existingNodeId,
    this.initialLogicalDate,
  });

  final String schemaId;
  final String? existingNodeId;
  final String? initialLogicalDate;

  static Future<bool?> show(
    BuildContext context, {
    required String schemaId,
    String? existingNodeId,
    String? initialLogicalDate,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => LogNodeEditorSheet(
        schemaId: schemaId,
        existingNodeId: existingNodeId,
        initialLogicalDate: initialLogicalDate,
      ),
    );
  }

  @override
  ConsumerState<LogNodeEditorSheet> createState() => _LogNodeEditorSheetState();
}

class _LogNodeEditorSheetState extends ConsumerState<LogNodeEditorSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  String? _loadError;
  String? _submitError;

  LogSchema? _schema;
  LogSchemaDefinition? _definition;
  LogNode? _existingNode;
  int _schemaVersionNumber = 1;

  late String _logicalDate;
  late LogNodeStatus _status;
  bool _isAllDay = false;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  Set<int> _reminderOffsets = <int>{};
  bool _isPrivate = false;
  Set<String> _linkedGoalIds = <String>{};

  Map<String, Object?> _payload = <String, Object?>{};
  Map<String, String> _fieldErrors = const <String, String>{};
  Map<String, List<String>> _suggestionsByKey = const <String, List<String>>{};
  PrefillDraftResult? _prefill;

  bool get _isEditing => _existingNode != null;
  bool get _isAppointment =>
      _schema != null && LogNodeKind.fromDb(_schema!.nodeKind) == LogNodeKind.appointment;

  @override
  void initState() {
    super.initState();
    final today = _today();
    _logicalDate = widget.initialLogicalDate ?? today.toIsoString();
    _status = LogNodeStatus.logged;
    unawaited(_load());
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  LogicalDate _today() {
    return LogicalDate.today(
      rolloverHour: ref.read(dayRolloverHourProvider),
      clock: ref.read(atlasClockProvider),
    );
  }

  Future<void> _load() async {
    try {
      final db = ref.read(appDatabaseProvider);
      final dao = db.logNodeDao;

      LogNode? existing;
      String schemaId = widget.schemaId;
      if (widget.existingNodeId != null) {
        existing = await dao.getLogNodeById(widget.existingNodeId!);
        if (existing == null) {
          throw StateError('This log entry could not be found.');
        }
        schemaId = existing.schemaId;
      }

      final schema = await dao.getSchemaById(schemaId);
      if (schema == null) {
        throw StateError('The schema for this entry is unavailable.');
      }

      final targetVersion = existing?.schemaVersion ?? schema.currentVersion;
      final versionRow = await dao.getSchemaVersion(schemaId, targetVersion) ??
          await dao.getLatestSchemaVersion(schemaId);
      final definition =
          LogSchemaDefinition.tryParseJson(versionRow?.definitionJson);
      if (definition == null) {
        throw StateError('Schema definition is missing or invalid.');
      }

      final recentPayloads = await dao.getRecentPayloadsForSchema(schemaId);
      final suggestions = extractRepeatableSuggestions(
        definition: definition,
        recentPayloadJsons: recentPayloads,
      );

      final isAppt = LogNodeKind.fromDb(schema.nodeKind) == LogNodeKind.appointment;

      Map<String, Object?> payload = <String, Object?>{};
      PrefillDraftResult? prefill;
      Set<String> linkedGoals = <String>{};
      Set<int> reminders = isAppt
          ? Set<int>.from(kDefaultAppointmentReminderOffsets)
          : <int>{};
      LogNodeStatus status =
          isAppt ? LogNodeStatus.scheduled : LogNodeStatus.logged;
      bool isAllDay = false;
      TimeOfDay? startTime;
      TimeOfDay? endTime;
      bool isPrivate = false;
      String logicalDate = widget.initialLogicalDate ?? _today().toIsoString();

      if (existing != null) {
        _titleController.text = existing.title ?? '';
        _notesController.text = existing.notesMd;
        logicalDate = existing.logicalDate;
        status = LogNodeStatus.fromDb(existing.status);
        isAllDay = existing.isAllDay;
        isPrivate = existing.isPrivate;
        payload = Map<String, Object?>.from(
          decodeLogPayloadJson(existing.payloadJson),
        );
        if (isAppt && !isAllDay) {
          final startDt =
              DateTime.fromMillisecondsSinceEpoch(existing.occurredAtUtc);
          startTime = TimeOfDay(hour: startDt.hour, minute: startDt.minute);
          if (existing.endAtUtc != null) {
            final endDt =
                DateTime.fromMillisecondsSinceEpoch(existing.endAtUtc!);
            endTime = TimeOfDay(hour: endDt.hour, minute: endDt.minute);
          }
        }
        reminders = _decodeReminders(existing.reminderOffsetsJson);
        final links = await dao.getLinksForLogNode(existing.id);
        linkedGoals = links
            .where((l) => l.targetType == 'goal')
            .map((l) => l.targetId)
            .toSet();
      } else {
        if (isAppt) {
          startTime = const TimeOfDay(hour: 9, minute: 0);
          endTime = const TimeOfDay(hour: 10, minute: 0);
        }
        if (schema.prefillLastValues) {
          final lastNode = await dao.getLatestLogNodeForSchema(schemaId);
          if (lastNode != null) {
            prefill = buildRepeatLastPrefill(
              currentDefinition: definition,
              previousNode: lastNode,
            );
            if (prefill != null) {
              payload = Map<String, Object?>.from(prefill.payload);
            }
          }
        }
      }

      if (!mounted) {
        return;
      }
      setState(() {
        _schema = schema;
        _definition = definition;
        _existingNode = existing;
        _schemaVersionNumber = versionRow?.version ?? targetVersion;
        _logicalDate = logicalDate;
        _status = status;
        _isAllDay = isAllDay;
        _startTime = startTime;
        _endTime = endTime;
        _reminderOffsets = reminders;
        _isPrivate = isPrivate;
        _linkedGoalIds = linkedGoals;
        _payload = payload;
        _suggestionsByKey = suggestions;
        _prefill = prefill;
        _loading = false;
      });
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loadError = error.toString();
        _loading = false;
      });
    }
  }

  Set<int> _decodeReminders(String? rawJson) {
    if (rawJson == null || rawJson.trim().isEmpty) {
      return <int>{};
    }
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is List) {
        return decoded.whereType<num>().map((n) => n.toInt()).toSet();
      }
    } on FormatException {
      // Ignore malformed reminders.
    }
    return <int>{};
  }

  int? _composeOccurredAtUtc() {
    if (!_isAppointment) {
      return _existingNode?.occurredAtUtc;
    }
    final date = LogicalDate.parse(_logicalDate);
    if (_isAllDay) {
      return DateTime(date.year, date.month, date.day).millisecondsSinceEpoch;
    }
    final start = _startTime ?? const TimeOfDay(hour: 9, minute: 0);
    return DateTime(
      date.year,
      date.month,
      date.day,
      start.hour,
      start.minute,
    ).millisecondsSinceEpoch;
  }

  int? _composeEndAtUtc(int? occurredAtUtc) {
    if (!_isAppointment || _isAllDay || _endTime == null || occurredAtUtc == null) {
      return null;
    }
    final date = LogicalDate.parse(_logicalDate);
    final candidate = DateTime(
      date.year,
      date.month,
      date.day,
      _endTime!.hour,
      _endTime!.minute,
    ).millisecondsSinceEpoch;
    return candidate >= occurredAtUtc ? candidate : null;
  }

  Future<void> _save() async {
    if (_saving || _schema == null || _definition == null) {
      return;
    }

    final validation = validateAndNormalizePayload(_definition!, _payload);
    if (!validation.isValid) {
      setState(() {
        _fieldErrors = validation.fieldErrors;
        _submitError = 'Please fix the highlighted fields.';
      });
      return;
    }

    setState(() {
      _saving = true;
      _fieldErrors = const <String, String>{};
      _submitError = null;
    });

    final repo = ref.read(logNodeRepositoryProvider);
    final occurredAtUtc = _composeOccurredAtUtc();
    final endAtUtc = _composeEndAtUtc(occurredAtUtc);

    try {
      if (_isEditing) {
        await repo.updateLogNode(
          id: _existingNode!.id,
          title: _titleController.text,
          logicalDate: _logicalDate,
          occurredAtUtc: occurredAtUtc,
          endAtUtc: endAtUtc,
          isAllDay: _isAllDay,
          status: _status,
          payload: _payload,
          notesMd: _notesController.text,
          reminderOffsetsMin:
              _isAppointment ? _reminderOffsets.toList() : null,
          isPrivate: _isPrivate,
          linkedGoalIds: _linkedGoalIds,
        );
      } else {
        await repo.createLogNode(
          schemaId: _schema!.id,
          title: _titleController.text,
          logicalDate: _logicalDate,
          occurredAtUtc: occurredAtUtc,
          endAtUtc: endAtUtc,
          isAllDay: _isAllDay,
          status: _status,
          payload: _payload,
          notesMd: _notesController.text,
          reminderOffsetsMin:
              _isAppointment ? _reminderOffsets.toList() : null,
          isPrivate: _isPrivate,
          linkedGoalIds: _linkedGoalIds,
          rolloverHour: ref.read(dayRolloverHourProvider),
        );
      }
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on LogPayloadValidationException catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _fieldErrors = error.fieldErrors;
          _submitError = error.toString();
        });
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _submitError = error.toString();
        });
      }
    }
  }

  Future<void> _confirmAndDelete() async {
    if (!_isEditing || _saving) {
      return;
    }
    final tokens = context.tokens;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete entry?'),
        content: Text(
          'Soft-deletes this entry and removes its links to Atlas goals.',
          style: tokens.bodySecondary,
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
    setState(() => _saving = true);
    try {
      await ref.read(logNodeRepositoryProvider).softDeleteLogNode(
            _existingNode!.id,
          );
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _submitError = error.toString();
        });
      }
    }
  }

  String _formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final activeGoals = (ref.watch(atlasGoalsStreamProvider).value ??
            const <AtlasGoal>[])
        .where((g) => GoalStatus.fromDb(g.status) == GoalStatus.active)
        .toList(growable: false);

    if (_loading) {
      return Padding(
        padding: EdgeInsets.all(tokens.space2xl),
        child: Center(child: CircularProgressIndicator(color: tokens.accent)),
      );
    }

    if (_loadError != null || _schema == null || _definition == null) {
      return Padding(
        padding: EdgeInsets.all(tokens.spaceLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AtlasSheetHandle(),
            SizedBox(height: tokens.spaceLg),
            Text('Unable to open entry', style: tokens.sectionTitle),
            SizedBox(height: tokens.spaceSm),
            Text(_loadError ?? 'Unknown error', style: tokens.bodySecondary),
            SizedBox(height: tokens.spaceLg),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      );
    }

    final schema = _schema!;
    final definition = _definition!;
    final activeFields = definition.activeFields;
    final deprecatedWithValues = definition.deprecatedFields
        .where((f) => _payload.containsKey(f.key) && _payload[f.key] != null)
        .toList(growable: false);
    final today = _today();

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        tokens.spaceLg,
        tokens.spaceMd,
        tokens.spaceLg,
        tokens.spaceXl + viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AtlasSheetHandle(),
          SizedBox(height: tokens.spaceLg),
          Row(
            children: [
              Icon(
                resolveLogSchemaIcon(schema.iconKey),
                color: tokens.inkPrimary,
              ),
              SizedBox(width: tokens.spaceSm),
              Expanded(
                child: Text(
                  _isEditing ? 'Edit ${schema.name}' : 'Log ${schema.name}',
                  style: tokens.sectionTitle,
                ),
              ),
              AtlasBadge(label: 'v$_schemaVersionNumber', muted: true),
            ],
          ),
          if (_prefill != null) ...[
            SizedBox(height: tokens.spaceMd),
            PaperCard(
              subtle: true,
              padding: EdgeInsets.symmetric(
                horizontal: tokens.spaceMd,
                vertical: tokens.spaceSm,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.history_outlined,
                    size: 18,
                    color: tokens.inkSecondary,
                  ),
                  SizedBox(width: tokens.spaceSm),
                  Expanded(
                    child: Text(
                      'Pre-filled from last ${schema.name} (${_prefill!.sourceLogicalDate})',
                      style: tokens.caption,
                    ),
                  ),
                  TextButton(
                    onPressed: _saving
                        ? null
                        : () => setState(() {
                              _payload = <String, Object?>{};
                              _prefill = null;
                              _fieldErrors = const <String, String>{};
                            }),
                    child: const Text('Clear'),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: tokens.spaceLg),
          TextFormField(
            controller: _titleController,
            enabled: !_saving,
            decoration: InputDecoration(
              labelText: _isAppointment ? 'Appointment title' : 'Title (optional)',
              hintText: _isAppointment
                  ? 'e.g. Dentist checkup'
                  : 'Defaults to ${schema.name}',
            ),
          ),
          SizedBox(height: tokens.spaceMd),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _saving
                      ? null
                      : () => unawaited(() async {
                            final picked = await pickAtlasLogicalDate(
                              context,
                              initialIsoDate: _logicalDate,
                              today: today,
                            );
                            if (picked != null && mounted) {
                              setState(() => _logicalDate = picked);
                            }
                          }()),
                  icon: const Icon(Icons.event_outlined, size: 18),
                  label: Text(_logicalDate, style: tokens.mono),
                ),
              ),
              if (_isAppointment) ...[
                SizedBox(width: tokens.spaceSm),
                Expanded(
                  child: DropdownButtonFormField<LogNodeStatus>(
                    key: ValueKey<String>('appt_status_${_status.dbValue}'),
                    initialValue: _status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: const [
                      DropdownMenuItem<LogNodeStatus>(
                        value: LogNodeStatus.scheduled,
                        child: Text('Scheduled'),
                      ),
                      DropdownMenuItem<LogNodeStatus>(
                        value: LogNodeStatus.completed,
                        child: Text('Completed'),
                      ),
                      DropdownMenuItem<LogNodeStatus>(
                        value: LogNodeStatus.canceled,
                        child: Text('Canceled'),
                      ),
                    ],
                    onChanged: _saving
                        ? null
                        : (next) {
                            if (next != null) {
                              setState(() => _status = next);
                            }
                          },
                  ),
                ),
              ],
            ],
          ),
          if (_isAppointment) ...[
            SizedBox(height: tokens.spaceSm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('All day', style: tokens.body),
              value: _isAllDay,
              onChanged: _saving
                  ? null
                  : (v) => setState(() => _isAllDay = v),
            ),
            if (!_isAllDay) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _saving
                          ? null
                          : () => unawaited(() async {
                                final picked = await showTimePicker(
                                  context: context,
                                  initialTime: _startTime ??
                                      const TimeOfDay(hour: 9, minute: 0),
                                );
                                if (picked != null && mounted) {
                                  setState(() => _startTime = picked);
                                }
                              }()),
                      icon: const Icon(Icons.schedule_outlined, size: 18),
                      label: Text(
                        _startTime == null
                            ? 'Start time'
                            : 'Start ${_formatTime(_startTime!)}',
                        style: _startTime == null ? null : tokens.mono,
                      ),
                    ),
                  ),
                  SizedBox(width: tokens.spaceSm),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _saving
                          ? null
                          : () => unawaited(() async {
                                final picked = await showTimePicker(
                                  context: context,
                                  initialTime: _endTime ??
                                      const TimeOfDay(hour: 10, minute: 0),
                                );
                                if (picked != null && mounted) {
                                  setState(() => _endTime = picked);
                                }
                              }()),
                      icon: const Icon(Icons.schedule_outlined, size: 18),
                      label: Text(
                        _endTime == null
                            ? 'End time'
                            : 'End ${_formatTime(_endTime!)}',
                        style: _endTime == null ? null : tokens.mono,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: tokens.spaceMd),
            ],
            Text('Reminders', style: tokens.label),
            SizedBox(height: tokens.spaceXs),
            Wrap(
              spacing: tokens.spaceSm,
              runSpacing: tokens.spaceXs,
              children: [
                for (final option in kAppointmentReminderOptions)
                  FilterChip(
                    label: Text(option.label),
                    selected: _reminderOffsets.contains(option.offsetMin),
                    onSelected: _saving
                        ? null
                        : (selected) {
                            setState(() {
                              if (selected) {
                                _reminderOffsets.add(option.offsetMin);
                              } else {
                                _reminderOffsets.remove(option.offsetMin);
                              }
                            });
                          },
                  ),
              ],
            ),
          ],
          SizedBox(height: tokens.spaceLg),
          for (var i = 0; i < activeFields.length; i++) ...[
            DynamicLogFieldInput(
              field: activeFields[i],
              value: _payload[activeFields[i].key],
              today: today,
              enabled: !_saving,
              errorText: _fieldErrors[activeFields[i].key],
              allErrors: _fieldErrors,
              suggestionsByKey: _suggestionsByKey,
              onChanged: (nextVal) {
                setState(() {
                  if (nextVal == null) {
                    _payload.remove(activeFields[i].key);
                  } else {
                    _payload[activeFields[i].key] = nextVal;
                  }
                  if (_fieldErrors.containsKey(activeFields[i].key) ||
                      activeFields[i].type == LogFieldType.repeatableGroup) {
                    final nextErrors = Map<String, String>.from(_fieldErrors)
                      ..removeWhere(
                        (k, _) =>
                            k == activeFields[i].key ||
                            k.startsWith('${activeFields[i].key}['),
                      );
                    _fieldErrors = nextErrors;
                  }
                });
              },
            ),
            if (i != activeFields.length - 1) SizedBox(height: tokens.spaceMd),
          ],
          if (deprecatedWithValues.isNotEmpty) ...[
            SizedBox(height: tokens.spaceLg),
            PaperCard(
              subtle: true,
              padding: EdgeInsets.all(tokens.spaceMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Previous version fields', style: tokens.label),
                  SizedBox(height: tokens.spaceXs),
                  Text(
                    'Retained from v$_schemaVersionNumber for historical accuracy.',
                    style: tokens.caption,
                  ),
                  SizedBox(height: tokens.spaceSm),
                  for (final dep in deprecatedWithValues)
                    Padding(
                      padding: EdgeInsets.only(bottom: tokens.spaceXs),
                      child: Text(
                        '${dep.label}: ${_payload[dep.key]}',
                        style: tokens.bodySecondary,
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (activeGoals.isNotEmpty) ...[
            SizedBox(height: tokens.spaceLg),
            Text('Link to Atlas Goals', style: tokens.label),
            SizedBox(height: tokens.spaceSm),
            Wrap(
              spacing: tokens.spaceSm,
              runSpacing: tokens.spaceXs,
              children: [
                for (final goal in activeGoals)
                  FilterChip(
                    label: Text(goal.title),
                    selected: _linkedGoalIds.contains(goal.id),
                    onSelected: _saving
                        ? null
                        : (selected) {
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
          TextFormField(
            controller: _notesController,
            enabled: !_saving,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Notes (Markdown, optional)',
              hintText: 'Context or post-entry reflection.',
            ),
          ),
          SizedBox(height: tokens.spaceSm),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Private / No-MCP', style: tokens.body),
            subtitle: Text(
              'Hard-excluded from MCP tools, resources, and AI search.',
              style: tokens.caption,
            ),
            value: _isPrivate,
            onChanged: _saving
                ? null
                : (v) => setState(() => _isPrivate = v),
          ),
          if (_submitError != null) ...[
            SizedBox(height: tokens.spaceSm),
            Text(
              _submitError!,
              style: tokens.caption.copyWith(color: tokens.accent),
            ),
          ],
          SizedBox(height: tokens.spaceLg),
          Row(
            children: [
              if (_isEditing)
                TextButton(
                  onPressed: _saving ? null : () => unawaited(_confirmAndDelete()),
                  child: Text(
                    'Delete',
                    style: tokens.label.copyWith(color: tokens.accent),
                  ),
                ),
              const Spacer(),
              TextButton(
                onPressed: _saving ? null : () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              SizedBox(width: tokens.spaceSm),
              FilledButton(
                onPressed: _saving ? null : () => unawaited(_save()),
                child: Text(_isEditing ? 'Save Entry' : 'Save ${schema.name}'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
