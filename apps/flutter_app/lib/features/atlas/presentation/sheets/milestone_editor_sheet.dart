import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers.dart';
import '../../../../core/db/app_database.dart';
import '../../../../core/theme/lifeos_tokens.dart';
import '../../../../core/time/logical_date.dart';
import '../../application/atlas_providers.dart';
import '../widgets/atlas_progress_bar.dart';

/// Modal bottom sheet for creating or editing a Milestone on a Goal.
class MilestoneEditorSheet extends ConsumerStatefulWidget {
  const MilestoneEditorSheet({
    super.key,
    required this.goalId,
    this.existing,
  });

  final String goalId;
  final AtlasMilestone? existing;

  static Future<void> show(
    BuildContext context, {
    required String goalId,
    AtlasMilestone? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => MilestoneEditorSheet(
        goalId: goalId,
        existing: existing,
      ),
    );
  }

  @override
  ConsumerState<MilestoneEditorSheet> createState() =>
      _MilestoneEditorSheetState();
}

class _MilestoneEditorSheetState extends ConsumerState<MilestoneEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  String? _targetDate;
  bool _saving = false;
  String? _errorText;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.existing?.title ?? '');
    _descriptionController =
        TextEditingController(text: widget.existing?.description ?? '');
    _targetDate = widget.existing?.targetDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final rolloverHour = ref.read(dayRolloverHourProvider);
    final clock = ref.read(atlasClockProvider);
    final today = LogicalDate.today(rolloverHour: rolloverHour, clock: clock);
    final picked = await pickAtlasLogicalDate(
      context,
      initialIsoDate: _targetDate,
      today: today,
    );
    if (picked != null && mounted) {
      setState(() => _targetDate = picked);
    }
  }

  Future<void> _save() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _saving = true;
      _errorText = null;
    });

    final repo = ref.read(atlasRepositoryProvider);
    try {
      if (_isEditing) {
        await repo.updateMilestone(
          id: widget.existing!.id,
          title: _titleController.text,
          description: _descriptionController.text,
          targetDate: _targetDate,
        );
      } else {
        await repo.createMilestone(
          goalId: widget.goalId,
          title: _titleController.text,
          description: _descriptionController.text,
          targetDate: _targetDate,
        );
      }
      if (mounted) {
        Navigator.of(context).pop();
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _errorText = error.toString();
        });
      }
    }
  }

  Future<void> _delete() async {
    if (!_isEditing || _saving) {
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(atlasRepositoryProvider).softDeleteMilestone(
            widget.existing!.id,
          );
      if (mounted) {
        Navigator.of(context).pop();
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _errorText = error.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final viewInsets = MediaQuery.viewInsetsOf(context);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        tokens.spaceLg,
        tokens.spaceMd,
        tokens.spaceLg,
        tokens.spaceXl + viewInsets.bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AtlasSheetHandle(),
            SizedBox(height: tokens.spaceLg),
            Text(
              _isEditing ? 'Edit Milestone' : 'New Milestone',
              style: tokens.sectionTitle,
            ),
            SizedBox(height: tokens.spaceLg),
            TextFormField(
              controller: _titleController,
              autofocus: !_isEditing,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'e.g. Complete first 10K',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a milestone title.';
                }
                return null;
              },
            ),
            SizedBox(height: tokens.spaceMd),
            TextFormField(
              controller: _descriptionController,
              minLines: 2,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
              ),
            ),
            SizedBox(height: tokens.spaceMd),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _saving ? null : () => unawaited(_pickDate()),
                    icon: const Icon(Icons.event_outlined),
                    label: Text(
                      _targetDate ?? 'Set target date',
                      style: _targetDate == null ? null : tokens.mono,
                    ),
                  ),
                ),
                if (_targetDate != null) ...[
                  SizedBox(width: tokens.spaceSm),
                  IconButton(
                    tooltip: 'Clear date',
                    onPressed:
                        _saving ? null : () => setState(() => _targetDate = null),
                    icon: Icon(Icons.close, color: tokens.inkSecondary),
                  ),
                ],
              ],
            ),
            if (_errorText != null) ...[
              SizedBox(height: tokens.spaceMd),
              Text(
                _errorText!,
                style: tokens.caption.copyWith(color: tokens.accent),
              ),
            ],
            SizedBox(height: tokens.spaceXl),
            Row(
              children: [
                if (_isEditing)
                  TextButton(
                    onPressed: _saving ? null : () => unawaited(_delete()),
                    child: Text(
                      'Delete',
                      style: tokens.label.copyWith(color: tokens.accent),
                    ),
                  ),
                const Spacer(),
                TextButton(
                  onPressed: _saving ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                SizedBox(width: tokens.spaceSm),
                FilledButton(
                  onPressed: _saving ? null : () => unawaited(_save()),
                  child: Text(_isEditing ? 'Save' : 'Add Milestone'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
