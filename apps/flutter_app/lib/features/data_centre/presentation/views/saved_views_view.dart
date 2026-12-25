import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/widgets/paper_card.dart';
import '../../../../core/theme/lifeos_tokens.dart';
import '../../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../application/data_centre_providers.dart';
import '../../domain/saved_view_models.dart';
import '../sheets/save_view_dialog.dart';

/// Manages reusable Table, Chart, and Timeline Saved Views (open, rename,
/// reorder, and soft-delete).
class SavedViewsView extends ConsumerStatefulWidget {
  const SavedViewsView({super.key});

  @override
  ConsumerState<SavedViewsView> createState() => _SavedViewsViewState();
}

class _SavedViewsViewState extends ConsumerState<SavedViewsView> {
  SavedViewKind? _kindFilter;

  IconData _iconFor(SavedViewKind kind) {
    return switch (kind) {
      SavedViewKind.table => Icons.table_chart_outlined,
      SavedViewKind.chart => Icons.show_chart_outlined,
      SavedViewKind.timeline => Icons.timeline_outlined,
    };
  }

  Future<void> _renameView(SavedViewItem item) async {
    final nextName = await SaveViewDialog.show(
      context,
      title: 'Rename Saved View',
      initialName: item.name,
      confirmLabel: 'Rename',
    );
    if (nextName == null || nextName == item.name || !mounted) return;
    await ref
        .read(dataCentreRepositoryProvider)
        .updateSavedView(id: item.id, name: nextName);
  }

  Future<void> _deleteView(SavedViewItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete saved view?'),
        content: Text('Removes "${item.name}". Your underlying logs stay safe.'),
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
    if (confirmed != true || !mounted) return;
    if (ref.read(activeSavedViewIdProvider) == item.id) {
      ref.read(activeSavedViewIdProvider.notifier).setId(null);
    }
    await ref.read(dataCentreRepositoryProvider).softDeleteSavedView(item.id);
  }

  Future<void> _moveView(
    List<SavedViewItem> allItems,
    SavedViewItem target,
    int delta,
  ) async {
    final ids = allItems.map((i) => i.id).toList();
    final idx = ids.indexOf(target.id);
    final nextIdx = idx + delta;
    if (idx < 0 || nextIdx < 0 || nextIdx >= ids.length) return;
    final moved = ids.removeAt(idx);
    ids.insert(nextIdx, moved);
    await ref.read(dataCentreRepositoryProvider).reorderSavedViews(ids);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final viewsAsync = ref.watch(savedViewItemsProvider);
    final allItems = viewsAsync.value ?? const <SavedViewItem>[];
    final activeId = ref.watch(activeSavedViewIdProvider);

    final filtered = _kindFilter == null
        ? allItems
        : allItems.where((v) => v.kind == _kindFilter).toList(growable: false);

    return ListView(
      padding: EdgeInsets.fromLTRB(
        tokens.spaceLg,
        tokens.spaceSm,
        tokens.spaceLg,
        tokens.spaceXl,
      ),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: EdgeInsets.only(right: tokens.spaceXs),
                child: ChoiceChip(
                  label: Text('All (${allItems.length})'),
                  selected: _kindFilter == null,
                  onSelected: (_) => setState(() => _kindFilter = null),
                ),
              ),
              for (final kind in SavedViewKind.values)
                Padding(
                  padding: EdgeInsets.only(right: tokens.spaceXs),
                  child: ChoiceChip(
                    label: Text(kind.label),
                    selected: _kindFilter == kind,
                    onSelected: (_) => setState(() => _kindFilter = kind),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: tokens.spaceMd),
        if (filtered.isEmpty)
          PaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('No saved views yet', style: tokens.sectionTitle),
                SizedBox(height: tokens.spaceXs),
                Text(
                  'Save any filtered Table, Chart, or Timeline preset using '
                  'the bookmark icon to jump back in one tap.',
                  style: tokens.bodySecondary,
                ),
              ],
            ),
          )
        else
          for (var i = 0; i < filtered.length; i++) ...[
            Builder(
              builder: (context) {
                final item = filtered[i];
                final isActive = activeId == item.id;
                final globalIdx = allItems.indexWhere((e) => e.id == item.id);
                return PaperCard(
                  subtle: !isActive,
                  onTap: () => applySavedViewToProviders(ref, item),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(tokens.spaceSm),
                        decoration: BoxDecoration(
                          color: isActive ? tokens.accentSoft : tokens.canvas,
                          borderRadius: BorderRadius.circular(tokens.radiusSm),
                          border: Border.all(
                            color: isActive ? tokens.accent : tokens.hairline,
                            width: tokens.borderWidth,
                          ),
                        ),
                        child: Icon(
                          _iconFor(item.kind),
                          size: 18,
                          color: isActive ? tokens.accent : tokens.inkSecondary,
                        ),
                      ),
                      SizedBox(width: tokens.spaceMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name, style: tokens.cardTitle),
                            SizedBox(height: tokens.spaceXs / 2),
                            Text(
                              item.summary,
                              style: tokens.caption,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: tokens.spaceXs),
                            AtlasBadge(
                              label: item.kind.label,
                              highlighted: isActive,
                              muted: !isActive,
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'View actions',
                        onSelected: (action) {
                          switch (action) {
                            case 'open':
                              applySavedViewToProviders(ref, item);
                            case 'rename':
                              unawaited(_renameView(item));
                            case 'up':
                              unawaited(_moveView(allItems, item, -1));
                            case 'down':
                              unawaited(_moveView(allItems, item, 1));
                            case 'delete':
                              unawaited(_deleteView(item));
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(value: 'open', child: Text('Open')),
                          const PopupMenuItem(
                            value: 'rename',
                            child: Text('Rename'),
                          ),
                          if (globalIdx > 0)
                            const PopupMenuItem(
                              value: 'up',
                              child: Text('Move Up'),
                            ),
                          if (globalIdx >= 0 && globalIdx < allItems.length - 1)
                            const PopupMenuItem(
                              value: 'down',
                              child: Text('Move Down'),
                            ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Text('Delete'),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            if (i < filtered.length - 1) SizedBox(height: tokens.spaceSm),
          ],
      ],
    );
  }
}
