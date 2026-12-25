import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers.dart';
import '../../../../core/theme/lifeos_tokens.dart';
import '../../../../core/time/logical_date.dart';
import '../../../atlas/application/atlas_providers.dart';
import '../../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../application/journal_providers.dart';
import '../../domain/journal_mention_parser.dart';
import '../../domain/journal_models.dart';
import '../widgets/journal_editor_card.dart';

/// Quick-Add modal sheet appending a Markdown snippet (with live `@goal` /
/// `#milestone` autocomplete) to any logical date.
class JournalSnippetSheet extends ConsumerStatefulWidget {
  const JournalSnippetSheet({
    super.key,
    this.initialLogicalDate,
  });

  final String? initialLogicalDate;

  static Future<bool?> show(
    BuildContext context, {
    String? initialLogicalDate,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => JournalSnippetSheet(
        initialLogicalDate: initialLogicalDate,
      ),
    );
  }

  @override
  ConsumerState<JournalSnippetSheet> createState() =>
      _JournalSnippetSheetState();
}

class _JournalSnippetSheetState extends ConsumerState<JournalSnippetSheet> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  late String _targetDate;
  bool _isPrivate = false;
  bool _saving = false;
  String? _errorMessage;
  MentionTrigger? _activeTrigger;

  @override
  void initState() {
    super.initState();
    final today = LogicalDate.today(
      rolloverHour: ref.read(dayRolloverHourProvider),
      clock: ref.read(atlasClockProvider),
    );
    _targetDate = widget.initialLogicalDate ?? today.toIsoString();
    _controller.addListener(_onSelectionChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onSelectionChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSelectionChanged() {
    final selection = _controller.selection;
    final cursor =
        selection.isValid && selection.isCollapsed ? selection.baseOffset : -1;
    final trigger = cursor >= 0
        ? JournalMentionParser.detectActiveTrigger(_controller.text, cursor)
        : null;
    if (trigger != _activeTrigger) {
      setState(() => _activeTrigger = trigger);
    }
  }

  void _applyCandidate(MentionCandidate candidate) {
    final trigger = _activeTrigger;
    if (trigger == null) {
      return;
    }
    final applied = JournalMentionParser.applyMentionSelection(
      text: _controller.text,
      trigger: trigger,
      candidate: candidate,
    );
    _controller.value = TextEditingValue(
      text: applied.text,
      selection: TextSelection.collapsed(offset: applied.cursorOffset),
    );
    setState(() => _activeTrigger = null);
    _focusNode.requestFocus();
  }

  Future<void> _pickDate() async {
    final today = LogicalDate.today(
      rolloverHour: ref.read(dayRolloverHourProvider),
      clock: ref.read(atlasClockProvider),
    );
    final picked = await pickAtlasLogicalDate(
      context,
      initialIsoDate: _targetDate,
      today: today,
    );
    if (picked != null && mounted) {
      setState(() => _targetDate = picked);
    }
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _errorMessage = 'Enter a snippet to append.');
      return;
    }
    setState(() {
      _saving = true;
      _errorMessage = null;
    });
    try {
      await ref.read(journalRepositoryProvider).appendSnippet(
            logicalDate: _targetDate,
            snippetMd: text,
            isPrivate: _isPrivate ? true : null,
          );
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _errorMessage = 'Could not append snippet: $error';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final mentionCtx = ref.watch(journalMentionContextProvider);
    final trigger = _activeTrigger;
    final candidates = trigger == null
        ? const <MentionCandidate>[]
        : JournalMentionParser.rankCandidates(
            mentionCtx.candidates,
            type: trigger.type,
            query: trigger.query,
          );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.spaceLg,
        tokens.spaceMd,
        tokens.spaceLg,
        MediaQuery.viewInsetsOf(context).bottom + tokens.spaceXl,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AtlasSheetHandle(),
            SizedBox(height: tokens.spaceLg),
            Text('Journal Snippet', style: tokens.sectionTitle),
            SizedBox(height: tokens.spaceXs),
            Text(
              'Appends cleanly to the end of the day without overwriting prose.',
              style: tokens.bodySecondary,
            ),
            SizedBox(height: tokens.spaceMd),
            Wrap(
              spacing: tokens.spaceSm,
              runSpacing: tokens.spaceXs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.calendar_today_outlined, size: 16),
                  label: Text(_targetDate),
                  onPressed: () => unawaited(_pickDate()),
                ),
                FilterChip(
                  avatar: Icon(
                    _isPrivate
                        ? Icons.lock_outline
                        : Icons.lock_open_outlined,
                    size: 16,
                  ),
                  label: const Text('Private'),
                  selected: _isPrivate,
                  onSelected: (selected) =>
                      setState(() => _isPrivate = selected),
                ),
              ],
            ),
            if (trigger != null) ...[
              SizedBox(height: tokens.spaceSm),
              MentionAutocompleteTray(
                trigger: trigger,
                candidates: candidates,
                onSelect: _applyCandidate,
              ),
            ],
            SizedBox(height: tokens.spaceMd),
            TextField(
              key: const Key('journal_snippet_textfield'),
              controller: _controller,
              focusNode: _focusNode,
              autofocus: true,
              minLines: 3,
              maxLines: 8,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              style: tokens.body,
              decoration: const InputDecoration(
                hintText: 'Capture a thought… Type @ for goals or # for milestones.',
              ),
            ),
            if (_errorMessage != null) ...[
              SizedBox(height: tokens.spaceSm),
              Text(
                _errorMessage!,
                style: tokens.caption.copyWith(color: tokens.accent),
              ),
            ],
            SizedBox(height: tokens.spaceLg),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed:
                      _saving ? null : () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                SizedBox(width: tokens.spaceSm),
                FilledButton.icon(
                  onPressed: _saving ? null : () => unawaited(_submit()),
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(_saving ? 'Saving…' : 'Append Snippet'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
