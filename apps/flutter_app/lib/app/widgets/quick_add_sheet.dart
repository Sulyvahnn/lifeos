import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/lifeos_tokens.dart';
import '../../features/atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../features/journal/presentation/sheets/journal_snippet_sheet.dart';
import '../../features/log_nodes/application/log_node_providers.dart';
import '../../features/log_nodes/domain/log_schema_models.dart';
import '../../features/log_nodes/domain/starter_log_schemas.dart';
import '../../features/log_nodes/presentation/pages/schema_studio_page.dart';
import '../../features/log_nodes/presentation/sheets/log_node_editor_sheet.dart';
import '../../features/plan/presentation/sheets/task_editor_sheet.dart';
import 'paper_card.dart';

/// Persistent 2-tap Quick-Add paper sheet listing pinned Log Node schemas
/// (opening [LogNodeEditorSheet] directly), plus Task & Journal shortcuts and
/// quick access to Schema Studio.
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
      return 'Future-dated log node with reminders';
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
    // Trigger starter bootstrap lazily if opened before shell finishes it.
    ref.watch(starterSchemasBootstrapProvider);
    final pinnedAsync = ref.watch(pinnedQuickAddSchemaBundlesProvider);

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
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Quick Add', style: tokens.sectionTitle),
                    SizedBox(height: tokens.spaceXs / 2),
                    Text(
                      'Pinned Log Nodes, tasks, and journal snippets.',
                      style: tokens.bodySecondary,
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  final navigator = Navigator.of(context);
                  navigator.pop();
                  unawaited(
                    navigator.push<void>(
                      MaterialPageRoute<void>(
                        builder: (context) => const SchemaStudioPage(),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.tune_outlined, size: 18),
                label: const Text('Schema Studio'),
              ),
            ],
          ),
          SizedBox(height: tokens.spaceLg),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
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
                        'Unable to load schemas: $error',
                        style: tokens.bodySecondary,
                      ),
                      SizedBox(height: tokens.spaceSm),
                    ],
                    data: (bundles) {
                      if (bundles.isEmpty) {
                        return [
                          PaperCard(
                            subtle: true,
                            padding: EdgeInsets.all(tokens.spaceMd),
                            child: Text(
                              'No schemas pinned to Quick Add yet. Pin one in Schema Studio.',
                              style: tokens.bodySecondary,
                            ),
                          ),
                          SizedBox(height: tokens.spaceSm),
                        ];
                      }
                      return [
                        for (final bundle in bundles) ...[
                          _QuickAddTile(
                            label: bundle.schema.name,
                            subtitle: _subtitleForBundle(bundle),
                            icon: resolveLogSchemaIcon(bundle.schema.iconKey),
                            trailingBadge:
                                bundle.nodeKind == LogNodeKind.appointment
                                    ? 'Appt'
                                    : (bundle.schema.prefillLastValues
                                        ? 'Repeat'
                                        : null),
                            onTap: () {
                              final rootNavigator = Navigator.of(context);
                              rootNavigator.pop();
                              unawaited(
                                LogNodeEditorSheet.show(
                                  rootNavigator.context,
                                  schemaId: bundle.schema.id,
                                  initialLogicalDate: initialLogicalDate,
                                ),
                              );
                            },
                          ),
                          SizedBox(height: tokens.spaceSm),
                        ],
                      ];
                    },
                  ),
                  _QuickAddTile(
                    label: 'Task',
                    subtitle: 'Inbox, scheduled, due & recurrence',
                    icon: Icons.check_circle_outline,
                    onTap: () {
                      final rootNavigator = Navigator.of(context);
                      rootNavigator.pop();
                      unawaited(
                        TaskEditorSheet.show(
                          rootNavigator.context,
                          initialScheduledDate: initialLogicalDate,
                        ),
                      );
                    },
                  ),
                  SizedBox(height: tokens.spaceSm),
                  _QuickAddTile(
                    label: 'Journal Snippet',
                    subtitle: 'Append Markdown with @goal mentions',
                    icon: Icons.edit_note_outlined,
                    onTap: () {
                      final rootNavigator = Navigator.of(context);
                      rootNavigator.pop();
                      unawaited(
                        JournalSnippetSheet.show(
                          rootNavigator.context,
                          initialLogicalDate: initialLogicalDate,
                        ),
                      );
                    },
                  ),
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
