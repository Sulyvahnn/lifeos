import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers.dart';
import '../../../../core/db/app_database.dart';
import '../../../../core/theme/lifeos_tokens.dart';
import '../../../../core/time/logical_date.dart';
import '../../application/atlas_providers.dart';
import '../widgets/atlas_progress_bar.dart';

/// Modal bottom sheet for creating or editing a Life Chapter (Era).
class EraEditorSheet extends ConsumerStatefulWidget {
  const EraEditorSheet({
    super.key,
    this.existing,
    required this.availableRegions,
  });

  final AtlasEra? existing;
  final List<AtlasRegion> availableRegions;

  static Future<void> show(
    BuildContext context, {
    AtlasEra? existing,
    required List<AtlasRegion> availableRegions,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => EraEditorSheet(
        existing: existing,
        availableRegions: availableRegions,
      ),
    );
  }

  @override
  ConsumerState<EraEditorSheet> createState() => _EraEditorSheetState();
}

class _EraEditorSheetState extends ConsumerState<EraEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _subtitleController;
  late final TextEditingController _notesController;
  late String _startDate;
  String? _endDate;
  late bool _isOngoing;
  String? _regionId;
  bool _saving = false;
  String? _errorText;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final rolloverHour = ref.read(dayRolloverHourProvider);
    final clock = ref.read(atlasClockProvider);
    final todayIso =
        LogicalDate.today(rolloverHour: rolloverHour, clock: clock)
            .toIsoString();

    _titleController = TextEditingController(text: existing?.title ?? '');
    _subtitleController = TextEditingController(text: existing?.subtitle ?? '');
    _notesController = TextEditingController(text: existing?.notesMd ?? '');
    _startDate = existing?.startDate ?? todayIso;
    _endDate = existing?.endDate;
    _isOngoing = existing == null || existing.endDate == null;
    _regionId = existing?.regionId;

    if (_regionId != null &&
        !widget.availableRegions.any((r) => r.id == _regionId)) {
      _regionId = null;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  LogicalDate _today() {
    return LogicalDate.today(
      rolloverHour: ref.read(dayRolloverHourProvider),
      clock: ref.read(atlasClockProvider),
    );
  }

  Future<void> _pickStartDate() async {
    final picked = await pickAtlasLogicalDate(
      context,
      initialIsoDate: _startDate,
      today: _today(),
    );
    if (picked != null && mounted) {
      setState(() {
        _startDate = picked;
        _errorText = null;
      });
    }
  }

  Future<void> _pickEndDate() async {
    final picked = await pickAtlasLogicalDate(
      context,
      initialIsoDate: _endDate ?? _startDate,
      today: _today(),
    );
    if (picked != null && mounted) {
      setState(() {
        _endDate = picked;
        _errorText = null;
      });
    }
  }

  Future<void> _save() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final effectiveEnd = _isOngoing ? null : _endDate;
    if (!_isOngoing && effectiveEnd == null) {
      setState(() => _errorText = 'Select an end date or mark as ongoing.');
      return;
    }
    if (effectiveEnd != null) {
      final start = LogicalDate.parse(_startDate);
      final end = LogicalDate.parse(effectiveEnd);
      if (end < start) {
        setState(
          () => _errorText = 'End date cannot be earlier than start date.',
        );
        return;
      }
    }

    setState(() {
      _saving = true;
      _errorText = null;
    });

    final repo = ref.read(atlasRepositoryProvider);
    try {
      if (_isEditing) {
        await repo.updateEra(
          id: widget.existing!.id,
          title: _titleController.text,
          subtitle: _subtitleController.text,
          startDate: _startDate,
          endDate: effectiveEnd,
          regionId: _regionId,
          notesMd: _notesController.text,
        );
      } else {
        await repo.createEra(
          title: _titleController.text,
          subtitle: _subtitleController.text,
          startDate: _startDate,
          endDate: effectiveEnd,
          regionId: _regionId,
          notesMd: _notesController.text,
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
      await ref.read(atlasRepositoryProvider).softDeleteEra(widget.existing!.id);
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
              _isEditing ? 'Edit Life Chapter' : 'New Life Chapter',
              style: tokens.sectionTitle,
            ),
            SizedBox(height: tokens.spaceXs),
            Text(
              'Frame broad eras for your long-horizon Life Timeline.',
              style: tokens.bodySecondary,
            ),
            SizedBox(height: tokens.spaceLg),
            TextFormField(
              controller: _titleController,
              autofocus: !_isEditing,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'e.g. Builder Years, University',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a chapter title.';
                }
                return null;
              },
            ),
            SizedBox(height: tokens.spaceMd),
            TextFormField(
              controller: _subtitleController,
              decoration: const InputDecoration(
                labelText: 'Subtitle (optional)',
                hintText: 'Short theme or location',
              ),
            ),
            SizedBox(height: tokens.spaceMd),
            Text('Start date', style: tokens.label),
            SizedBox(height: tokens.spaceXs),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _saving ? null : () => unawaited(_pickStartDate()),
                icon: const Icon(Icons.event_outlined),
                label: Text(_startDate, style: tokens.mono),
              ),
            ),
            SizedBox(height: tokens.spaceSm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Ongoing chapter', style: tokens.body),
              subtitle: Text(
                'Leave end date open until this chapter concludes.',
                style: tokens.caption,
              ),
              value: _isOngoing,
              onChanged: _saving
                  ? null
                  : (value) {
                      setState(() {
                        _isOngoing = value;
                        if (!value && _endDate == null) {
                          _endDate = _startDate;
                        }
                        _errorText = null;
                      });
                    },
            ),
            if (!_isOngoing) ...[
              SizedBox(height: tokens.spaceXs),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _saving ? null : () => unawaited(_pickEndDate()),
                  icon: const Icon(Icons.event_available_outlined),
                  label: Text(
                    _endDate ?? 'Select end date',
                    style: _endDate == null ? null : tokens.mono,
                  ),
                ),
              ),
            ],
            SizedBox(height: tokens.spaceMd),
            DropdownButtonFormField<String?>(
              initialValue: _regionId,
              decoration: const InputDecoration(
                labelText: 'Linked region (optional)',
              ),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('None'),
                ),
                for (final region in widget.availableRegions)
                  DropdownMenuItem<String?>(
                    value: region.id,
                    child: Text(
                      region.archivedAtUtc != null
                          ? '${region.name} (Archived)'
                          : region.name,
                    ),
                  ),
              ],
              onChanged: _saving
                  ? null
                  : (value) => setState(() => _regionId = value),
            ),
            SizedBox(height: tokens.spaceMd),
            TextFormField(
              controller: _notesController,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Notes (Markdown, optional)',
              ),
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
                  child: Text(_isEditing ? 'Save Chapter' : 'Add Chapter'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
