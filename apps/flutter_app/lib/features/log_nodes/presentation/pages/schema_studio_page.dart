import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/widgets/paper_card.dart';
import '../../../../core/theme/lifeos_tokens.dart';
import '../../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../application/log_node_providers.dart';
import '../../domain/log_schema_models.dart';
import '../../domain/starter_log_schemas.dart';
import '../sheets/log_node_editor_sheet.dart';
import '../sheets/schema_editor_sheet.dart';

/// Schema Studio management page for creating, editing/versioning, pinning,
/// reordering, archiving, and restoring Log Node schemas.
class SchemaStudioPage extends ConsumerStatefulWidget {
  const SchemaStudioPage({super.key});

  static Future<void> push(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => const SchemaStudioPage(),
      ),
    );
  }

  @override
  ConsumerState<SchemaStudioPage> createState() => _SchemaStudioPageState();
}

class _SchemaStudioPageState extends ConsumerState<SchemaStudioPage> {
  bool _showArchived = false;

  Future<void> _movePinnedSchema(
    List<LogSchemaBundle> allBundles,
    List<LogSchemaBundle> visibleBundles,
    int fromIndex,
    int toIndex,
  ) async {
    if (toIndex < 0 || toIndex >= visibleBundles.length) {
      return;
    }
    final orderedIds = allBundles.map((b) => b.schema.id).toList();
    final fromId = visibleBundles[fromIndex].schema.id;
    final toId = visibleBundles[toIndex].schema.id;
    final fullFrom = orderedIds.indexOf(fromId);
    final fullTo = orderedIds.indexOf(toId);
    if (fullFrom < 0 || fullTo < 0) {
      return;
    }
    final temp = orderedIds[fullFrom];
    orderedIds[fullFrom] = orderedIds[fullTo];
    orderedIds[fullTo] = temp;
    await ref.read(logNodeRepositoryProvider).reorderQuickAddSchemas(orderedIds);
  }

  Future<void> _confirmDeleteSchema(LogSchemaBundle bundle) async {
    final tokens = context.tokens;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete schema?'),
        content: Text(
          'Soft-deletes "${bundle.schema.name}". Existing entries stay preserved '
          'in SQLite and you can restore starter templates anytime.',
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
    if (confirmed == true) {
      await ref
          .read(logNodeRepositoryProvider)
          .softDeleteSchema(bundle.schema.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final bundlesAsync = ref.watch(allLogSchemaBundlesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Schema Studio'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Studio options',
            onSelected: (action) {
              if (action == 'restore_starters') {
                unawaited(
                  ref
                      .read(logNodeRepositoryProvider)
                      .ensureStarterSchemasSeeded(force: true),
                );
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem<String>(
                value: 'restore_starters',
                child: Text('Restore Starter Templates'),
              ),
            ],
          ),
        ],
      ),
      body: bundlesAsync.when(
        loading: () => Center(
          child: CircularProgressIndicator(color: tokens.accent),
        ),
        error: (error, _) => Center(
          child: Padding(
            padding: EdgeInsets.all(tokens.spaceLg),
            child: Text(
              'Unable to load schemas: $error',
              style: tokens.bodySecondary,
            ),
          ),
        ),
        data: (allBundles) {
          final hasArchived = allBundles.any((b) => b.isArchived);
          final visible = _showArchived
              ? allBundles
              : allBundles.where((b) => !b.isArchived).toList(growable: false);

          return ListView(
            padding: EdgeInsets.all(tokens.spaceLg),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Log Node Schemas', style: tokens.sectionTitle),
                        SizedBox(height: tokens.spaceXs / 2),
                        Text(
                          'Editing fields creates a new immutable version.',
                          style: tokens.caption,
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => unawaited(SchemaEditorSheet.show(context)),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Schema'),
                  ),
                ],
              ),
              if (hasArchived) ...[
                SizedBox(height: tokens.spaceSm),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilterChip(
                    label: const Text('Show archived'),
                    selected: _showArchived,
                    onSelected: (v) => setState(() => _showArchived = v),
                  ),
                ),
              ],
              SizedBox(height: tokens.spaceMd),
              if (visible.isEmpty)
                PaperCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('No active schemas', style: tokens.cardTitle),
                      SizedBox(height: tokens.spaceXs),
                      Text(
                        'Create a custom schema or restore the 4 starter templates.',
                        style: tokens.bodySecondary,
                      ),
                      SizedBox(height: tokens.spaceMd),
                      OutlinedButton.icon(
                        onPressed: () => unawaited(
                          ref
                              .read(logNodeRepositoryProvider)
                              .ensureStarterSchemasSeeded(force: true),
                        ),
                        icon: const Icon(Icons.restore, size: 18),
                        label: const Text('Restore Starter Templates'),
                      ),
                    ],
                  ),
                )
              else
                for (var i = 0; i < visible.length; i++) ...[
                  _SchemaBundleCard(
                    bundle: visible[i],
                    canMoveUp: i > 0,
                    canMoveDown: i < visible.length - 1,
                    onEdit: () => unawaited(
                      SchemaEditorSheet.show(context, existing: visible[i]),
                    ),
                    onLogEntry: () => unawaited(
                      LogNodeEditorSheet.show(
                        context,
                        schemaId: visible[i].schema.id,
                      ),
                    ),
                    onTogglePinned: (pinned) => unawaited(
                      ref.read(logNodeRepositoryProvider).setSchemaPinned(
                            visible[i].schema.id,
                            pinned: pinned,
                          ),
                    ),
                    onMoveUp: () => unawaited(
                      _movePinnedSchema(allBundles, visible, i, i - 1),
                    ),
                    onMoveDown: () => unawaited(
                      _movePinnedSchema(allBundles, visible, i, i + 1),
                    ),
                    onToggleArchive: () => unawaited(
                      ref.read(logNodeRepositoryProvider).setSchemaArchived(
                            visible[i].schema.id,
                            archived: !visible[i].isArchived,
                          ),
                    ),
                    onDelete: () => unawaited(_confirmDeleteSchema(visible[i])),
                  ),
                  if (i != visible.length - 1) SizedBox(height: tokens.spaceSm),
                ],
            ],
          );
        },
      ),
    );
  }
}

class _SchemaBundleCard extends StatelessWidget {
  const _SchemaBundleCard({
    required this.bundle,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onEdit,
    required this.onLogEntry,
    required this.onTogglePinned,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onToggleArchive,
    required this.onDelete,
  });

  final LogSchemaBundle bundle;
  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback onEdit;
  final VoidCallback onLogEntry;
  final ValueChanged<bool> onTogglePinned;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onToggleArchive;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final schema = bundle.schema;
    final activeFieldCount = bundle.definition?.activeFields.length ?? 0;

    return PaperCard(
      onTap: onEdit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(tokens.spaceSm),
                decoration: BoxDecoration(
                  color: tokens.surfaceSubtle,
                  borderRadius: BorderRadius.circular(tokens.radiusSm),
                  border: Border.all(
                    color: tokens.hairline,
                    width: tokens.borderWidth,
                  ),
                ),
                child: Icon(
                  resolveLogSchemaIcon(schema.iconKey),
                  color: bundle.isArchived
                      ? tokens.inkMuted
                      : tokens.inkSecondary,
                ),
              ),
              SizedBox(width: tokens.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: tokens.spaceXs,
                      runSpacing: tokens.spaceXs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(schema.name, style: tokens.cardTitle),
                        AtlasBadge(label: 'v${schema.currentVersion}', muted: true),
                        if (bundle.nodeKind == LogNodeKind.appointment)
                          const AtlasBadge(
                            label: 'Appointment',
                            highlighted: true,
                          ),
                        if (schema.prefillLastValues)
                          const AtlasBadge(label: 'Repeat Last', muted: true),
                        if (bundle.isArchived)
                          const AtlasBadge(label: 'Archived', muted: true),
                      ],
                    ),
                    SizedBox(height: tokens.spaceXs / 2),
                    Text(
                      '${schema.slug} · $activeFieldCount '
                      '${activeFieldCount == 1 ? 'field' : 'fields'}',
                      style: tokens.mono,
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Schema options',
                onSelected: (action) {
                  switch (action) {
                    case 'log':
                      onLogEntry();
                    case 'edit':
                      onEdit();
                    case 'up':
                      onMoveUp();
                    case 'down':
                      onMoveDown();
                    case 'archive':
                      onToggleArchive();
                    case 'delete':
                      onDelete();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem<String>(
                    value: 'log',
                    child: Text('Log entry'),
                  ),
                  const PopupMenuItem<String>(
                    value: 'edit',
                    child: Text('Edit schema'),
                  ),
                  if (canMoveUp)
                    const PopupMenuItem<String>(
                      value: 'up',
                      child: Text('Move up'),
                    ),
                  if (canMoveDown)
                    const PopupMenuItem<String>(
                      value: 'down',
                      child: Text('Move down'),
                    ),
                  PopupMenuItem<String>(
                    value: 'archive',
                    child: Text(bundle.isArchived ? 'Restore' : 'Archive'),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem<String>(
                    value: 'delete',
                    child: Text('Delete schema'),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: tokens.spaceSm),
          Row(
            children: [
              Text('Quick-Add', style: tokens.caption),
              SizedBox(width: tokens.spaceSm),
              Switch(
                value: schema.pinnedQuickAdd,
                onChanged: bundle.isArchived ? null : onTogglePinned,
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: bundle.isArchived ? null : onLogEntry,
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Log'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
