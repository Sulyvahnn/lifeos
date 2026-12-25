import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers.dart';
import '../../../../app/widgets/paper_card.dart';
import '../../../../core/theme/lifeos_tokens.dart';
import '../../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../application/log_node_providers.dart';
import '../../domain/log_schema_models.dart';
import '../../domain/starter_log_schemas.dart';
import '../sheets/log_node_editor_sheet.dart';
import '../sheets/schema_editor_sheet.dart';

/// Embeddable read-first Log Types manager rendered inside `Data → Types`.
/// Shows clean Log Type cards by default; toggling Edit mode in the top ribbon
/// reveals pinning, reordering, archive/restore, delete, and creation controls.
class LogTypesView extends ConsumerStatefulWidget {
  const LogTypesView({super.key});

  @override
  ConsumerState<LogTypesView> createState() => _LogTypesViewState();
}

class _LogTypesViewState extends ConsumerState<LogTypesView> {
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
        title: const Text('Delete log type?'),
        content: Text(
          'Soft-deletes "${bundle.schema.name}". Existing entries stay preserved '
          'in SQLite and you can restore starter types anytime.',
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
    final isEditing = ref.watch(logTypesEditModeProvider);

    return bundlesAsync.when(
      loading: () => Center(
        child: CircularProgressIndicator(color: tokens.accent),
      ),
      error: (error, _) => Center(
        child: Padding(
          padding: EdgeInsets.all(tokens.spaceLg),
          child: Text(
            'Unable to load log types: $error',
            style: tokens.bodySecondary,
          ),
        ),
      ),
      data: (allBundles) {
        final hasArchived = allBundles.any((b) => b.isArchived);
        final visible = isEditing && _showArchived
            ? allBundles
            : allBundles.where((b) => !b.isArchived).toList(growable: false);

        return ListView(
          padding: EdgeInsets.fromLTRB(
            tokens.spaceLg,
            tokens.spaceSm,
            tokens.spaceLg,
            tokens.space2xl,
          ),
          children: [
            if (isEditing) ...[
              Wrap(
                spacing: tokens.spaceSm,
                runSpacing: tokens.spaceXs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilledButton.icon(
                    key: const Key('add_log_type_button'),
                    style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () => unawaited(SchemaEditorSheet.show(context)),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Log Type'),
                  ),
                  if (hasArchived)
                    FilterChip(
                      visualDensity: VisualDensity.compact,
                      label: const Text('Show archived'),
                      selected: _showArchived,
                      onSelected: (v) => setState(() => _showArchived = v),
                    ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () => unawaited(
                      ref
                          .read(logNodeRepositoryProvider)
                          .ensureStarterSchemasSeeded(force: true),
                    ),
                    icon: const Icon(Icons.restore, size: 16),
                    label: const Text('Restore Starters'),
                  ),
                ],
              ),
              SizedBox(height: tokens.spaceSm),
              Text(
                'Editing fields creates a new version so past entries stay intact.',
                style: tokens.caption,
              ),
              SizedBox(height: tokens.spaceMd),
            ],
            if (visible.isEmpty)
              PaperCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('No active log types', style: tokens.cardTitle),
                    SizedBox(height: tokens.spaceXs),
                    Text(
                      'Create a custom log type or restore the 4 starter types.',
                      style: tokens.bodySecondary,
                    ),
                    SizedBox(height: tokens.spaceMd),
                    Wrap(
                      spacing: tokens.spaceSm,
                      runSpacing: tokens.spaceSm,
                      children: [
                        FilledButton.icon(
                          onPressed: () =>
                              unawaited(SchemaEditorSheet.show(context)),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('New Log Type'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => unawaited(
                            ref
                                .read(logNodeRepositoryProvider)
                                .ensureStarterSchemasSeeded(force: true),
                          ),
                          icon: const Icon(Icons.restore, size: 18),
                          label: const Text('Restore Starter Types'),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            else
              for (var i = 0; i < visible.length; i++) ...[
                _LogTypeBundleCard(
                  bundle: visible[i],
                  isEditing: isEditing,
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
    );
  }
}

/// Thin standalone page wrapper for [LogTypesView] when pushed directly.
class SchemaStudioPage extends ConsumerWidget {
  const SchemaStudioPage({super.key});

  static Future<void> push(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => const SchemaStudioPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEditing = ref.watch(logTypesEditModeProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Types'),
        actions: [
          IconButton(
            tooltip: isEditing ? 'Done editing' : 'Edit Log Types',
            onPressed: () =>
                ref.read(logTypesEditModeProvider.notifier).toggle(),
            icon: Icon(isEditing ? Icons.check : Icons.edit_outlined),
          ),
        ],
      ),
      body: const LogTypesView(),
    );
  }
}

class _LogTypeBundleCard extends StatelessWidget {
  const _LogTypeBundleCard({
    required this.bundle,
    required this.isEditing,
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
  final bool isEditing;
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
    final fields = bundle.definition?.activeFields ?? const [];
    final activeFieldCount = fields.length;
    final fieldPreview = fields.isEmpty
        ? '$activeFieldCount fields'
        : fields.take(3).map((f) => f.label).join(', ') +
            (fields.length > 3 ? ' & more' : '');

    return PaperCard(
      onTap: isEditing ? onEdit : (bundle.isArchived ? null : onLogEntry),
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
                        if (isEditing)
                          AtlasBadge(
                            label: 'v${schema.currentVersion}',
                            muted: true,
                          ),
                        if (bundle.nodeKind == LogNodeKind.appointment)
                          const AtlasBadge(
                            label: 'Appointment',
                            highlighted: true,
                          ),
                        if (schema.pinnedQuickAdd)
                          const AtlasBadge(
                            label: 'Pinned',
                            muted: true,
                          ),
                        if (schema.prefillLastValues)
                          const AtlasBadge(label: 'Repeat Last', muted: true),
                        if (bundle.isArchived)
                          const AtlasBadge(label: 'Archived', muted: true),
                      ],
                    ),
                    SizedBox(height: tokens.spaceXs / 2),
                    Text(
                      isEditing
                          ? '${schema.slug} · $activeFieldCount '
                              '${activeFieldCount == 1 ? 'field' : 'fields'}'
                          : fieldPreview,
                      style: isEditing ? tokens.mono : tokens.caption,
                    ),
                  ],
                ),
              ),
              if (isEditing)
                PopupMenuButton<String>(
                  tooltip: 'Log type options',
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
                      child: Text('Edit log type'),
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
                      child: Text('Delete log type'),
                    ),
                  ],
                )
              else
                Icon(Icons.chevron_right, color: tokens.inkMuted),
            ],
          ),
          if (isEditing) ...[
            SizedBox(height: tokens.spaceSm),
            Row(
              children: [
                Flexible(
                  child: Text(
                    'Pin to Quick Add',
                    style: tokens.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: tokens.spaceXs),
                Switch(
                  value: schema.pinnedQuickAdd,
                  onChanged: bundle.isArchived ? null : onTogglePinned,
                ),
                const Spacer(),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
