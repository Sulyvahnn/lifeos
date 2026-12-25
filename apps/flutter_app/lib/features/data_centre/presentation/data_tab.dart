import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/lifeos_tokens.dart';
import '../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../timeline/application/timeline_providers.dart';
import '../../timeline/presentation/life_timeline_view.dart';
import '../application/data_centre_providers.dart';
import '../domain/saved_view_models.dart';
import 'views/data_charts_view.dart';
import 'views/data_tables_view.dart';
import 'views/saved_views_view.dart';

/// Phase 2 Data Centre & Birth-to-Future Life Timeline workspace.
class DataTab extends ConsumerWidget {
  const DataTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final subView = ref.watch(dataTabSubViewProvider);
    final activeViewId = ref.watch(activeSavedViewIdProvider);
    final savedItems =
        ref.watch(savedViewItemsProvider).value ?? const <SavedViewItem>[];
    SavedViewItem? activeView;
    if (activeViewId != null) {
      for (final item in savedItems) {
        if (item.id == activeViewId) {
          activeView = item;
          break;
        }
      }
    }

    Future<void> updateActiveSavedView() async {
      final view = activeView;
      if (view == null) return;
      final configJson = switch (view.kind) {
        SavedViewKind.table =>
          ref.read(tableViewConfigProvider).toJsonString(),
        SavedViewKind.chart =>
          ref.read(chartViewConfigProvider).toJsonString(),
        SavedViewKind.timeline =>
          ref.read(timelineViewConfigProvider).toJsonString(),
      };
      await ref.read(dataCentreRepositoryProvider).updateSavedView(
            id: view.id,
            configJson: configJson,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text('Updated "${view.name}".')),
          );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            tokens.spaceLg,
            tokens.spaceLg,
            tokens.spaceLg,
            tokens.spaceSm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Data', style: tokens.displayTitle),
                  ),
                ],
              ),
              SizedBox(height: tokens.spaceSm),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<DataTabSubView>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment<DataTabSubView>(
                      value: DataTabSubView.timeline,
                      label: Text('Timeline'),
                    ),
                    ButtonSegment<DataTabSubView>(
                      value: DataTabSubView.tables,
                      label: Text('Tables'),
                    ),
                    ButtonSegment<DataTabSubView>(
                      value: DataTabSubView.charts,
                      label: Text('Charts'),
                    ),
                    ButtonSegment<DataTabSubView>(
                      value: DataTabSubView.views,
                      label: Text('Views'),
                    ),
                  ],
                  selected: <DataTabSubView>{subView},
                  onSelectionChanged: (selection) {
                    ref
                        .read(dataTabSubViewProvider.notifier)
                        .select(selection.first);
                  },
                ),
              ),
              if (activeView != null && subView != DataTabSubView.views) ...[
                SizedBox(height: tokens.spaceSm),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: tokens.spaceSm,
                    vertical: tokens.spaceXs,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.accentSoft,
                    borderRadius: BorderRadius.circular(tokens.radiusSm),
                    border: Border.all(
                      color: tokens.accent.withValues(alpha: 0.4),
                      width: tokens.borderWidth,
                    ),
                  ),
                  child: Row(
                    children: [
                      const AtlasBadge(label: 'View', highlighted: true),
                      SizedBox(width: tokens.spaceSm),
                      Expanded(
                        child: Text(
                          activeView.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tokens.caption.copyWith(
                            color: tokens.inkPrimary,
                          ),
                        ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.symmetric(
                            horizontal: tokens.spaceSm,
                          ),
                        ),
                        onPressed: () => unawaited(updateActiveSavedView()),
                        child: const Text('Update'),
                      ),
                      IconButton(
                        tooltip: 'Dismiss active view',
                        iconSize: 16,
                        visualDensity: VisualDensity.compact,
                        onPressed: () => ref
                            .read(activeSavedViewIdProvider.notifier)
                            .setId(null),
                        icon: Icon(Icons.close, color: tokens.inkSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: switch (subView) {
            DataTabSubView.timeline => const LifeTimelineView(),
            DataTabSubView.tables => const DataTablesView(),
            DataTabSubView.charts => const DataChartsView(),
            DataTabSubView.views => const SavedViewsView(),
          },
        ),
      ],
    );
  }
}
