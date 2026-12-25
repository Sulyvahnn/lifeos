import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/widgets/paper_card.dart';
import '../../../../core/db/app_database.dart';
import '../../../../core/theme/lifeos_tokens.dart';
import '../../../atlas/presentation/goal_detail_page.dart';
import '../../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../application/journal_providers.dart';
import '../../application/journal_repository.dart';
import '../../domain/journal_mention_parser.dart';
import '../../domain/journal_models.dart';
import 'journal_markdown_view.dart';

/// Shared autocomplete tray rendered above or below a Journal editor whenever
/// an active `@` (Goal) or `#` (Milestone) trigger is detected at the caret.
class MentionAutocompleteTray extends StatelessWidget {
  const MentionAutocompleteTray({
    super.key,
    required this.trigger,
    required this.candidates,
    required this.onSelect,
  });

  final MentionTrigger trigger;
  final List<MentionCandidate> candidates;
  final ValueChanged<MentionCandidate> onSelect;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final headerLabel = trigger.type == JournalMentionType.goal
        ? 'Link Goal (@)'
        : 'Link Milestone (#)';

    return PaperCard(
      subtle: true,
      padding: EdgeInsets.all(tokens.spaceSm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: tokens.spaceXs),
            child: Text(headerLabel, style: tokens.caption),
          ),
          SizedBox(height: tokens.spaceXs),
          if (candidates.isEmpty)
            Padding(
              padding: EdgeInsets.all(tokens.spaceXs),
              child: Text(
                'No matching ${trigger.type == JournalMentionType.goal ? 'goals' : 'milestones'}.',
                style: tokens.caption,
              ),
            )
          else
            for (var i = 0; i < candidates.length; i++) ...[
              InkWell(
                onTap: () => onSelect(candidates[i]),
                borderRadius: BorderRadius.circular(tokens.radiusSm),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: tokens.spaceSm,
                    vertical: tokens.spaceSm,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        candidates[i].type == JournalMentionType.goal
                            ? Icons.flag_outlined
                            : Icons.check_circle_outline,
                        size: 16,
                        color: candidates[i].type == JournalMentionType.goal
                            ? tokens.accent
                            : tokens.inkSecondary,
                      ),
                      SizedBox(width: tokens.spaceSm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              candidates[i].title,
                              style: tokens.cardTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (candidates[i].subtitle != null)
                              Text(
                                candidates[i].subtitle!,
                                style: tokens.caption,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (i != candidates.length - 1)
                Divider(
                  height: tokens.borderWidth,
                  thickness: tokens.borderWidth,
                  color: tokens.hairline,
                ),
            ],
        ],
      ),
    );
  }
}

/// Sparse-on-demand Daily Journal paper editor card supporting empty virtual
/// mode, token-backed Markdown read mode, debounced autosave, inline `@goal` /
/// `#milestone` autocomplete, privacy toggle, and conflict review.
class JournalEditorCard extends ConsumerStatefulWidget {
  const JournalEditorCard({
    super.key,
    required this.logicalDate,
    required this.existingDay,
    required this.conflicts,
    required this.mentionContext,
  });

  final String logicalDate;
  final JournalDay? existingDay;
  final List<JournalConflict> conflicts;
  final JournalMentionContext mentionContext;

  @override
  ConsumerState<JournalEditorCard> createState() => _JournalEditorCardState();
}

class _JournalEditorCardState extends ConsumerState<JournalEditorCard> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  late JournalRepository _cachedRepo;
  Timer? _debounceTimer;
  MentionTrigger? _activeTrigger;

  bool _editing = false;
  bool _dirty = false;
  bool _isSaving = false;
  bool _draftPrivate = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    _cachedRepo = ref.read(journalRepositoryProvider);
    _syncFromWidgetDay();
    _controller.addListener(_onControllerChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cachedRepo = ref.read(journalRepositoryProvider);
  }

  @override
  void didUpdateWidget(covariant JournalEditorCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.logicalDate != widget.logicalDate) {
      _debounceTimer?.cancel();
      if (_dirty && oldWidget.existingDay?.encryptedPayload == null) {
        final prevDate = oldWidget.logicalDate;
        final prevText = _controller.text;
        final prevPrivate = _draftPrivate;
        unawaited(_safeSave(prevDate, prevText, prevPrivate));
      }
      _editing = false;
      _dirty = false;
      _isSaving = false;
      _activeTrigger = null;
      _saveError = null;
      _syncFromWidgetDay();
      return;
    }

    if (!_dirty &&
        !_editing &&
        oldWidget.existingDay?.bodyMd != widget.existingDay?.bodyMd) {
      _syncFromWidgetDay();
    } else if (!_dirty &&
        oldWidget.existingDay?.isPrivate != widget.existingDay?.isPrivate) {
      _draftPrivate = widget.existingDay?.isPrivate ?? false;
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.removeListener(_onControllerChanged);
    if (_dirty && widget.existingDay?.encryptedPayload == null) {
      final date = widget.logicalDate;
      final text = _controller.text;
      final isPrivate = _draftPrivate;
      unawaited(_safeSave(date, text, isPrivate));
    }
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _syncFromWidgetDay() {
    final day = widget.existingDay;
    _draftPrivate = day?.isPrivate ?? false;
    final nextText = day?.encryptedPayload != null ? '' : (day?.bodyMd ?? '');
    if (_controller.text != nextText) {
      _controller.value = TextEditingValue(
        text: nextText,
        selection: TextSelection.collapsed(offset: nextText.length),
      );
    }
  }

  Future<void> _safeSave(String date, String text, bool isPrivate) async {
    try {
      await _cachedRepo.saveJournalDay(
        logicalDate: date,
        bodyMd: text,
        isPrivate: isPrivate,
      );
    } on Object {
      // Ignore failures during widget teardown or closed test databases.
    }
  }

  void _onControllerChanged() {
    final selection = _controller.selection;
    final cursor =
        selection.isValid && selection.isCollapsed ? selection.baseOffset : -1;
    final nextTrigger = cursor >= 0
        ? JournalMentionParser.detectActiveTrigger(_controller.text, cursor)
        : null;
    if (nextTrigger != _activeTrigger) {
      setState(() => _activeTrigger = nextTrigger);
    }
  }

  void _onTextChanged(String _) {
    if (!_dirty) {
      setState(() {
        _dirty = true;
        _saveError = null;
      });
    } else {
      setState(() => _saveError = null);
    }
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 600), () {
      if (mounted && _dirty) {
        unawaited(_flushSave());
      }
    });
  }

  Future<void> _flushSave({bool exitEditing = false}) async {
    _debounceTimer?.cancel();
    if (widget.existingDay?.encryptedPayload != null) {
      if (exitEditing && mounted) {
        setState(() {
          _editing = false;
          _activeTrigger = null;
        });
      }
      return;
    }

    final text = _controller.text;
    final date = widget.logicalDate;
    final isPrivate = _draftPrivate;
    final hadChanges = _dirty;

    if (!hadChanges && !exitEditing) {
      return;
    }

    if (hadChanges) {
      setState(() {
        _isSaving = true;
        _saveError = null;
      });
      try {
        await ref.read(journalRepositoryProvider).saveJournalDay(
              logicalDate: date,
              bodyMd: text,
              isPrivate: isPrivate,
            );
        if (!mounted) {
          return;
        }
        setState(() {
          _isSaving = false;
          _dirty = false;
          if (exitEditing) {
            _editing = false;
            _activeTrigger = null;
          }
        });
      } on Object catch (error) {
        if (!mounted) {
          return;
        }
        setState(() {
          _isSaving = false;
          _saveError = 'Save failed: $error';
        });
      }
    } else if (exitEditing) {
      setState(() {
        _editing = false;
        _activeTrigger = null;
      });
    }
  }

  void _enterEditMode({bool focus = true}) {
    if (widget.existingDay?.encryptedPayload != null) {
      return;
    }
    setState(() {
      _editing = true;
      if (!_dirty) {
        final existingText = widget.existingDay?.bodyMd ?? '';
        _controller.value = TextEditingValue(
          text: existingText,
          selection: TextSelection.collapsed(offset: existingText.length),
        );
      }
    });
    if (focus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _focusNode.requestFocus();
        }
      });
    }
  }

  void _insertTextAtCursor(String snippet, {int cursorShiftBack = 0}) {
    final value = _controller.value;
    final text = value.text;
    final start =
        value.selection.isValid ? value.selection.start : text.length;
    final end = value.selection.isValid ? value.selection.end : text.length;
    final updated = text.replaceRange(start, end, snippet);
    final nextOffset =
        (start + snippet.length - cursorShiftBack).clamp(0, updated.length);
    _controller.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: nextOffset),
    );
    _onTextChanged(updated);
    _focusNode.requestFocus();
  }

  void _insertTriggerSigil(JournalMentionType type) {
    final value = _controller.value;
    final text = value.text;
    final pos = value.selection.isValid ? value.selection.start : text.length;
    final needsSpace =
        pos > 0 && text[pos - 1] != ' ' && text[pos - 1] != '\n';
    _insertTextAtCursor(needsSpace ? ' ${type.sigil}' : type.sigil);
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
    _onTextChanged(applied.text);
    _focusNode.requestFocus();
  }

  Future<void> _togglePrivate() async {
    final nextValue = !_draftPrivate;
    setState(() => _draftPrivate = nextValue);
    // Only persist immediately if the row already exists (sparse invariant).
    if (widget.existingDay != null) {
      await ref.read(journalRepositoryProvider).setJournalPrivate(
            logicalDate: widget.logicalDate,
            isPrivate: nextValue,
          );
    }
  }

  Future<void> _confirmAndDelete() async {
    final tokens = context.tokens;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete journal entry?'),
        content: Text(
          'Removes prose for ${widget.logicalDate} and returns this page to '
          'a virtual empty day.',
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
    _debounceTimer?.cancel();
    await ref
        .read(journalRepositoryProvider)
        .softDeleteJournalDay(widget.logicalDate);
    if (!mounted) {
      return;
    }
    setState(() {
      _editing = false;
      _dirty = false;
      _activeTrigger = null;
      _draftPrivate = false;
      _controller.clear();
    });
  }

  Future<void> _openConflictDialog(JournalConflict conflict) async {
    final tokens = context.tokens;
    final currentBody = widget.existingDay?.bodyMd ?? '';
    final choice = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Review offline edit'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Alternate version from ${conflict.sourceDevice}:',
                style: tokens.label,
              ),
              SizedBox(height: tokens.spaceXs),
              PaperCard(
                subtle: true,
                padding: EdgeInsets.all(tokens.spaceSm),
                child: Text(conflict.conflictingBodyMd, style: tokens.body),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop('keep'),
            child: const Text('Keep Current'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop('alternate'),
            child: const Text('Keep Alternate'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop('append'),
            child: const Text('Append Both'),
          ),
        ],
      ),
    );
    if (choice == null || !mounted) {
      return;
    }
    final merged = switch (choice) {
      'alternate' => conflict.conflictingBodyMd,
      'append' => currentBody.trim().isEmpty
          ? conflict.conflictingBodyMd
          : '${currentBody.trimRight()}\n\n---\n\n${conflict.conflictingBodyMd.trim()}',
      _ => currentBody,
    };
    await ref.read(journalRepositoryProvider).resolveConflict(
          conflictId: conflict.id,
          mergedBodyMd: merged,
        );
    if (mounted) {
      setState(() {
        _dirty = false;
        _controller.text = merged;
      });
    }
  }

  void _openMention(JournalMention mention) {
    final goalId = widget.mentionContext.resolveGoalId(mention);
    if (goalId == null) {
      return;
    }
    unawaited(GoalDetailPage.push(context, goalId: goalId));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final day = widget.existingDay;
    final isEncrypted = day?.encryptedPayload != null;
    final hasBody = day != null && day.bodyMd.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.conflicts.isNotEmpty) ...[
          PaperCard(
            subtle: true,
            padding: EdgeInsets.symmetric(
              horizontal: tokens.spaceMd,
              vertical: tokens.spaceSm,
            ),
            child: Row(
              children: [
                Icon(Icons.difference_outlined, size: 18, color: tokens.accent),
                SizedBox(width: tokens.spaceSm),
                Expanded(
                  child: Text(
                    '${widget.conflicts.length} offline edit waiting for review.',
                    style: tokens.caption.copyWith(color: tokens.inkPrimary),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      unawaited(_openConflictDialog(widget.conflicts.first)),
                  child: const Text('Review'),
                ),
              ],
            ),
          ),
          SizedBox(height: tokens.spaceSm),
        ],
        PaperCard(
          padding: EdgeInsets.all(tokens.spaceMd),
          child: isEncrypted
              ? _buildEncryptedView(tokens)
              : (_editing
                  ? _buildEditView(tokens)
                  : (hasBody
                      ? _buildReadView(tokens, day)
                      : _buildEmptyVirtualView(tokens))),
        ),
      ],
    );
  }

  Widget _buildEncryptedView(LifeOsTokens tokens) {
    return Row(
      children: [
        Icon(Icons.lock_outline, color: tokens.inkSecondary),
        SizedBox(width: tokens.spaceMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Encrypted private entry', style: tokens.cardTitle),
              SizedBox(height: tokens.spaceXs / 2),
              Text(
                'This entry is sealed in your Private Vault.',
                style: tokens.caption,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyVirtualView(LifeOsTokens tokens) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Wrap(
                spacing: tokens.spaceSm,
                runSpacing: tokens.spaceXs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Journal', style: tokens.sectionTitle),
                  const AtlasBadge(label: 'Virtual', muted: true),
                  if (_draftPrivate)
                    const AtlasBadge(
                      label: 'Private',
                      icon: Icons.lock_outline,
                      muted: true,
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: _draftPrivate
                  ? 'Make Shareable (MCP)'
                  : 'Mark Private / No-MCP',
              visualDensity: VisualDensity.compact,
              onPressed: () => unawaited(_togglePrivate()),
              icon: Icon(
                _draftPrivate ? Icons.lock_outline : Icons.lock_open_outlined,
                size: 18,
                color: _draftPrivate ? tokens.accent : tokens.inkSecondary,
              ),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.symmetric(horizontal: tokens.spaceSm),
              ),
              onPressed: _enterEditMode,
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: const Text('Write'),
            ),
          ],
        ),
        SizedBox(height: tokens.spaceXs),
        InkWell(
          onTap: _enterEditMode,
          borderRadius: BorderRadius.circular(tokens.radiusSm),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: tokens.spaceSm),
            child: Text(
              'Tap to write on this page… Use @ for goals or # for milestones.',
              style: tokens.bodySecondary.copyWith(color: tokens.inkMuted),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReadView(LifeOsTokens tokens, JournalDay day) {
    final uniqueTargets = JournalMentionParser.extractMentions(day.bodyMd);
    final seen = <String>{};
    final dedupedMentions = <JournalMention>[];
    for (final mention in uniqueTargets) {
      if (seen.add(mention.dedupKey)) {
        dedupedMentions.add(mention);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Wrap(
                spacing: tokens.spaceSm,
                runSpacing: tokens.spaceXs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Journal', style: tokens.sectionTitle),
                  AtlasBadge(
                    label:
                        '${day.wordCount} ${day.wordCount == 1 ? 'word' : 'words'}',
                    muted: true,
                  ),
                  if (day.isPrivate)
                    const AtlasBadge(
                      label: 'Private',
                      icon: Icons.lock_outline,
                      muted: true,
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: day.isPrivate
                  ? 'Make Shareable (MCP)'
                  : 'Mark Private / No-MCP',
              visualDensity: VisualDensity.compact,
              onPressed: () => unawaited(_togglePrivate()),
              icon: Icon(
                day.isPrivate ? Icons.lock_outline : Icons.lock_open_outlined,
                size: 18,
                color: day.isPrivate ? tokens.accent : tokens.inkSecondary,
              ),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.symmetric(horizontal: tokens.spaceSm),
              ),
              onPressed: _enterEditMode,
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: const Text('Edit'),
            ),
            PopupMenuButton<String>(
              tooltip: 'Journal options',
              padding: EdgeInsets.zero,
              onSelected: (action) {
                switch (action) {
                  case 'copy':
                    unawaited(Clipboard.setData(ClipboardData(text: day.bodyMd)));
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(content: Text('Copied Markdown.')),
                      );
                  case 'delete':
                    unawaited(_confirmAndDelete());
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem<String>(
                  value: 'copy',
                  child: Text('Copy Markdown'),
                ),
                PopupMenuItem<String>(
                  value: 'delete',
                  child: Text('Delete entry'),
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: tokens.spaceSm),
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: _enterEditMode,
          child: JournalMarkdownView(
            bodyMd: day.bodyMd,
            mentionContext: widget.mentionContext,
            onMentionTap: _openMention,
          ),
        ),
        if (dedupedMentions.isNotEmpty) ...[
          SizedBox(height: tokens.spaceMd),
          Divider(
            height: tokens.borderWidth,
            thickness: tokens.borderWidth,
            color: tokens.hairline,
          ),
          SizedBox(height: tokens.spaceSm),
          Wrap(
            spacing: tokens.spaceXs,
            runSpacing: tokens.spaceXs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Linked:', style: tokens.caption),
              for (final mention in dedupedMentions)
                ActionChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    '${mention.type.sigil}${widget.mentionContext.resolveTitle(mention)}',
                    style: tokens.caption.copyWith(color: tokens.inkPrimary),
                  ),
                  onPressed: () => _openMention(mention),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildEditView(LifeOsTokens tokens) {
    final trigger = _activeTrigger;
    final candidates = trigger == null
        ? const <MentionCandidate>[]
        : JournalMentionParser.rankCandidates(
            widget.mentionContext.candidates,
            type: trigger.type,
            query: trigger.query,
          );
    final liveWords = JournalMentionParser.countWords(_controller.text);
    final statusLabel = _isSaving
        ? 'Saving…'
        : (_dirty ? 'Unsaved' : 'Saved');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Wrap(
                spacing: tokens.spaceSm,
                runSpacing: tokens.spaceXs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Journal', style: tokens.sectionTitle),
                  AtlasBadge(label: statusLabel, muted: !_dirty),
                ],
              ),
            ),
            IconButton(
              tooltip: _draftPrivate
                  ? 'Make Shareable (MCP)'
                  : 'Mark Private / No-MCP',
              visualDensity: VisualDensity.compact,
              onPressed: () => unawaited(_togglePrivate()),
              icon: Icon(
                _draftPrivate ? Icons.lock_outline : Icons.lock_open_outlined,
                size: 18,
                color: _draftPrivate ? tokens.accent : tokens.inkSecondary,
              ),
            ),
            FilledButton(
              onPressed: _isSaving
                  ? null
                  : () => unawaited(_flushSave(exitEditing: true)),
              child: const Text('Done'),
            ),
          ],
        ),
        SizedBox(height: tokens.spaceSm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _ToolbarChip(
                label: '@ Goal',
                onTap: () => _insertTriggerSigil(JournalMentionType.goal),
              ),
              SizedBox(width: tokens.spaceXs),
              _ToolbarChip(
                label: '# Milestone',
                onTap: () => _insertTriggerSigil(JournalMentionType.milestone),
              ),
              SizedBox(width: tokens.spaceXs),
              _ToolbarChip(
                label: 'H',
                onTap: () => _insertTextAtCursor('## '),
              ),
              SizedBox(width: tokens.spaceXs),
              _ToolbarChip(
                label: 'B',
                onTap: () => _insertTextAtCursor('****', cursorShiftBack: 2),
              ),
              SizedBox(width: tokens.spaceXs),
              _ToolbarChip(
                label: 'I',
                onTap: () => _insertTextAtCursor('**', cursorShiftBack: 1),
              ),
              SizedBox(width: tokens.spaceXs),
              _ToolbarChip(
                label: '•',
                onTap: () => _insertTextAtCursor('- '),
              ),
              SizedBox(width: tokens.spaceXs),
              _ToolbarChip(
                label: '>',
                onTap: () => _insertTextAtCursor('> '),
              ),
            ],
          ),
        ),
        if (trigger != null) ...[
          SizedBox(height: tokens.spaceSm),
          MentionAutocompleteTray(
            trigger: trigger,
            candidates: candidates,
            onSelect: _applyCandidate,
          ),
        ],
        SizedBox(height: tokens.spaceSm),
        TextField(
          key: const Key('journal_editor_textfield'),
          controller: _controller,
          focusNode: _focusNode,
          minLines: 5,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          onChanged: _onTextChanged,
          style: tokens.body,
          decoration: const InputDecoration(
            hintText:
                'Write freely in Markdown. Type @ to link a goal or # for a milestone.',
          ),
        ),
        SizedBox(height: tokens.spaceXs),
        Row(
          children: [
            Text(
              '$liveWords ${liveWords == 1 ? 'word' : 'words'}',
              style: tokens.caption,
            ),
            if (_saveError != null) ...[
              SizedBox(width: tokens.spaceSm),
              Expanded(
                child: Text(
                  _saveError!,
                  style: tokens.caption.copyWith(color: tokens.accent),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _ToolbarChip extends StatelessWidget {
  const _ToolbarChip({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Material(
      color: tokens.surfaceSubtle,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radiusSm),
        side: BorderSide(
          color: tokens.hairline,
          width: tokens.borderWidth,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spaceSm,
            vertical: tokens.spaceXs,
          ),
          child: Text(
            label,
            style: tokens.caption.copyWith(
              color: tokens.inkPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
