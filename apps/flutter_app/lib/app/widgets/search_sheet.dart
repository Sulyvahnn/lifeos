import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/daos/search_dao.dart';
import '../../core/theme/lifeos_tokens.dart';
import '../../features/atlas/presentation/goal_detail_page.dart';
import '../../features/journal/application/journal_providers.dart';
import '../../features/journal/domain/journal_mention_parser.dart';
import '../../features/log_nodes/presentation/sheets/log_node_editor_sheet.dart';
import '../../features/plan/presentation/sheets/task_editor_sheet.dart';
import '../providers.dart';
import 'paper_card.dart';

/// Universal FTS5 search sheet backed directly by [SearchDao.search].
class SearchSheet extends ConsumerStatefulWidget {
  const SearchSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const SearchSheet(),
    );
  }

  @override
  ConsumerState<SearchSheet> createState() => _SearchSheetState();
}

class _SearchSheetState extends ConsumerState<SearchSheet> {
  final TextEditingController _controller = TextEditingController();
  List<FtsSearchHit> _results = const <FtsSearchHit>[];
  String _activeQuery = '';
  bool _isSearching = false;
  String? _errorMessage;
  int _requestId = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    setState(() => _activeQuery = value);
    unawaited(_runSearch(value));
  }

  Future<void> _runSearch(String query) async {
    final trimmed = query.trim();
    final currentRequest = ++_requestId;

    if (trimmed.isEmpty) {
      setState(() {
        _results = const <FtsSearchHit>[];
        _isSearching = false;
        _errorMessage = null;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _errorMessage = null;
    });
    try {
      final hits = await ref.read(appDatabaseProvider).searchDao.search(trimmed);
      if (!mounted || currentRequest != _requestId) {
        return;
      }
      setState(() {
        _results = hits;
        _isSearching = false;
      });
    } on Object catch (error) {
      if (!mounted || currentRequest != _requestId) {
        return;
      }
      setState(() {
        _results = const <FtsSearchHit>[];
        _isSearching = false;
        _errorMessage = 'Search failed: $error';
      });
    }
  }

  String _formatEntityType(String entityType) {
    return switch (entityType) {
      'journal_day' => 'Journal',
      'log_node' => 'Log Node',
      'task' => 'Task',
      'atlas_goal' => 'Goal',
      'atlas_milestone' => 'Milestone',
      _ => entityType,
    };
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return FractionallySizedBox(
      heightFactor: 0.8,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          tokens.spaceLg,
          tokens.spaceMd,
          tokens.spaceLg,
          tokens.spaceLg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: tokens.space2xl,
                height: tokens.spaceXs,
                decoration: BoxDecoration(
                  color: tokens.hairline,
                  borderRadius: BorderRadius.circular(tokens.radiusPill),
                ),
              ),
            ),
            SizedBox(height: tokens.spaceLg),
            Text('Search LifeOS', style: tokens.sectionTitle),
            SizedBox(height: tokens.spaceMd),
            TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: _onQueryChanged,
              decoration: InputDecoration(
                hintText: 'Search journals, logs, tasks, goals…',
                prefixIcon: Icon(Icons.search, color: tokens.inkSecondary),
                suffixIcon: _activeQuery.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _controller.clear();
                          _onQueryChanged('');
                        },
                        icon: Icon(Icons.close, color: tokens.inkSecondary),
                      ),
              ),
            ),
            SizedBox(height: tokens.spaceMd),
            Expanded(
              child: _buildBody(tokens),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onHitTap(FtsSearchHit hit) async {
    if (hit.entityType == 'journal_day') {
      final dateIso =
          hit.logicalDate.isNotEmpty ? hit.logicalDate : hit.entityId;
      Navigator.of(context).pop();
      ref.read(journalDateSelectionProvider.notifier).selectIsoDate(dateIso);
      ref.read(selectedTabProvider.notifier).select(LifeOsTab.today);
      return;
    }

    if (hit.entityType == 'log_node') {
      final node = await ref
          .read(appDatabaseProvider)
          .logNodeDao
          .getLogNodeById(hit.entityId);
      if (node == null || !mounted) {
        return;
      }
      final navigator = Navigator.of(context);
      navigator.pop();
      unawaited(
        LogNodeEditorSheet.show(
          navigator.context,
          schemaId: node.schemaId,
          existingNodeId: node.id,
        ),
      );
      return;
    }

    if (hit.entityType == 'task') {
      final navigator = Navigator.of(context);
      navigator.pop();
      unawaited(
        TaskEditorSheet.show(
          navigator.context,
          existingTaskId: hit.entityId,
        ),
      );
      return;
    }

    String? goalId;
    if (hit.entityType == 'atlas_goal') {
      goalId = hit.entityId;
    } else if (hit.entityType == 'atlas_milestone') {
      final milestone =
          await ref.read(appDatabaseProvider).atlasDao.getMilestoneById(hit.entityId);
      goalId = milestone?.goalId;
    }

    if (goalId == null || !mounted) {
      return;
    }
    final navigator = Navigator.of(context);
    navigator.pop();
    unawaited(
      navigator.push<void>(
        MaterialPageRoute<void>(
          builder: (context) => GoalDetailPage(goalId: goalId!),
        ),
      ),
    );
  }

  Widget _buildBody(LifeOsTokens tokens) {
    if (_activeQuery.trim().isEmpty) {
      return Center(
        child: Text(
          'Type a keyword to query the local FTS5 index.',
          style: tokens.bodySecondary,
          textAlign: TextAlign.center,
        ),
      );
    }

    if (_isSearching) {
      return Center(
        child: CircularProgressIndicator(color: tokens.accent),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Text(
          _errorMessage!,
          style: tokens.bodySecondary,
          textAlign: TextAlign.center,
        ),
      );
    }

    if (_results.isEmpty) {
      return Center(
        child: Text(
          'No matches found for "${_activeQuery.trim()}".',
          style: tokens.bodySecondary,
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.separated(
      itemCount: _results.length,
      separatorBuilder: (context, index) => SizedBox(height: tokens.spaceSm),
      itemBuilder: (context, index) {
        final hit = _results[index];
        final isNavigable = hit.entityType == 'atlas_goal' ||
            hit.entityType == 'atlas_milestone' ||
            hit.entityType == 'log_node' ||
            hit.entityType == 'journal_day' ||
            hit.entityType == 'task';
        final snippetText = hit.entityType == 'journal_day'
            ? JournalMentionParser.toPlainDisplayText(hit.snippet)
            : hit.snippet;
        return PaperCard(
          subtle: true,
          padding: EdgeInsets.all(tokens.spaceMd),
          onTap: isNavigable ? () => unawaited(_onHitTap(hit)) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: tokens.spaceSm,
                      vertical: tokens.spaceXs,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.surface,
                      borderRadius: BorderRadius.circular(tokens.radiusSm),
                      border: Border.all(
                        color: tokens.hairline,
                        width: tokens.borderWidth,
                      ),
                    ),
                    child: Text(
                      _formatEntityType(hit.entityType),
                      style: tokens.caption,
                    ),
                  ),
                  if (hit.logicalDate.isNotEmpty) ...[
                    SizedBox(width: tokens.spaceSm),
                    Text(hit.logicalDate, style: tokens.mono),
                  ],
                  if (hit.isPrivate) ...[
                    const Spacer(),
                    Icon(
                      Icons.lock_outline,
                      size: tokens.spaceLg,
                      color: tokens.inkMuted,
                    ),
                  ],
                ],
              ),
              SizedBox(height: tokens.spaceSm),
              Text(
                hit.title.isEmpty ? hit.entityId : hit.title,
                style: tokens.cardTitle,
              ),
              if (snippetText.trim().isNotEmpty) ...[
                SizedBox(height: tokens.spaceXs),
                Text(
                  snippetText,
                  style: tokens.bodySecondary,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
