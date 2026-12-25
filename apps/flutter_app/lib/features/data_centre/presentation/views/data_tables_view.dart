import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers.dart';
import '../../../../app/widgets/paper_card.dart';
import '../../../../core/db/app_database.dart';
import '../../../../core/theme/lifeos_tokens.dart';
import '../../../../core/time/logical_date.dart';
import '../../../atlas/application/atlas_providers.dart';
import '../../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../../log_nodes/application/log_node_providers.dart';
import '../../../log_nodes/domain/log_schema_models.dart';
import '../../../log_nodes/presentation/sheets/log_node_editor_sheet.dart';
import '../../application/data_centre_providers.dart';
import '../../domain/saved_view_models.dart';
import '../../domain/table_engine.dart';
import '../sheets/inline_cell_editor_dialog.dart';
import '../sheets/save_view_dialog.dart';
import '../sheets/table_field_filter_sheet.dart';

/// Filterable, sortable, virtualized per-schema spreadsheet table with inline
/// scalar cell editing, single-batch bulk actions, CSV copy, and Saved Views.
class DataTablesView extends ConsumerStatefulWidget {
  const DataTablesView({super.key});

  @override
  ConsumerState<DataTablesView> createState() => _DataTablesViewState();
}

class _DataTablesViewState extends ConsumerState<DataTablesView> {
  final TextEditingController _searchController = TextEditingController();
  bool _filtersExpanded = false;

  @override
  void initState() {
    super.initState();
    _searchController.text = ref.read(tableViewConfigProvider).searchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  LogicalDate _today() {
    return LogicalDate.today(
      rolloverHour: ref.read(dayRolloverHourProvider),
      clock: ref.read(atlasClockProvider),
    );
  }

  void _updateConfig(TableViewConfig next) {
    ref.read(tableViewConfigProvider.notifier).update(next);
  }

  Future<void> _saveTableView(LogSchemaBundle? bundle) async {
    final cfg = ref.read(tableViewConfigProvider).copyWith(
          schemaId: bundle?.schema.id,
          schemaSlug: bundle?.schema.slug,
        );
    final name = await SaveViewDialog.show(
      context,
      title: 'Save Table View',
      subtitle: cfg.summaryLabel(),
      initialName: bundle == null ? '' : '${bundle.schema.name} Table',
    );
    if (name == null || !mounted) return;
    final saved = await ref.read(dataCentreRepositoryProvider).createSavedView(
          name: name,
          kind: SavedViewKind.table,
          configJson: cfg.toJsonString(),
        );
    ref.read(activeSavedViewIdProvider.notifier).setId(saved.id);
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Saved view "$name".')));
    }
  }

  Future<void> _openFieldFilter(LogSchemaBundle? bundle) async {
    final fields =
        bundle?.definition?.activeFields ?? const <LogFieldDefinition>[];
    if (fields.isEmpty) return;
    final cfg = ref.read(tableViewConfigProvider);
    final filter = await TableFieldFilterSheet.show(
      context,
      fields: fields,
      initialFilter: cfg.fieldFilter,
    );
    if (filter != null && mounted) {
      _updateConfig(cfg.copyWith(fieldFilter: filter));
    }
  }

  Future<void> _handleCellTap(TableRowModel row, TableColumnDef col) async {
    if (row.isEncrypted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Encrypted entries cannot be inline-edited.'),
          ),
        );
      return;
    }

    if (!col.isEditableInline) {
      await LogNodeEditorSheet.show(
        context,
        schemaId: row.entryView.node.schemaId,
        existingNodeId: row.id,
      );
      return;
    }

    // Immediate 1-tap toggle for boolean columns.
    if (col.key == kColPrivate || col.fieldDef?.type == LogFieldType.boolean) {
      final current = col.key == kColPrivate
          ? row.entryView.node.isPrivate
          : (row.entryView.payload[col.key] is bool
              ? row.entryView.payload[col.key] as bool
              : false);
      try {
        await ref.read(dataCentreRepositoryProvider).patchLogNodeCell(
              logNodeId: row.id,
              columnKey: col.key,
              newValue: !current,
            );
      } on Object catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(e.toString())));
        }
      }
      return;
    }

    final initialValue = switch (col.key) {
      kColLogicalDate => row.entryView.node.logicalDate,
      kColTitle => row.entryView.node.title ?? '',
      kColStatus => row.entryView.status,
      kColNotes => row.entryView.node.notesMd,
      _ => row.entryView.payload[col.key],
    };

    await InlineCellEditorDialog.show(
      context,
      column: col,
      initialValue: initialValue,
      today: _today(),
      isAppointment: row.entryView.nodeKind == LogNodeKind.appointment,
      onCommit: (nextValue) =>
          ref.read(dataCentreRepositoryProvider).patchLogNodeCell(
                logNodeId: row.id,
                columnKey: col.key,
                newValue: nextValue,
              ),
    );
  }

  Future<void> _copyCsv(
    List<TableColumnDef> columns,
    List<TableRowModel> rows,
  ) async {
    final csv = exportTableToCsv(columns: columns, rows: rows);
    await Clipboard.setData(ClipboardData(text: csv));
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Copied ${rows.length} ${rows.length == 1 ? 'row' : 'rows'} as CSV.',
            ),
          ),
        );
    }
  }

  Future<void> _bulkStatus(Set<String> selectedIds) async {
    final status = await showDialog<LogNodeStatus>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text('Set status (${selectedIds.length})'),
        children: [
          for (final s in LogNodeStatus.values)
            SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop(s),
              child: Text(s.label),
            ),
        ],
      ),
    );
    if (status == null || !mounted) return;
    final count = await ref
        .read(dataCentreRepositoryProvider)
        .bulkUpdateStatus(selectedIds, status);
    ref.read(tableSelectionProvider.notifier).clear();
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Updated status on $count entries.')),
        );
    }
  }

  Future<void> _bulkPrivacy(Set<String> selectedIds) async {
    final isPrivate = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text('Set privacy (${selectedIds.length})'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Mark Private (No-MCP)'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Mark Public'),
          ),
        ],
      ),
    );
    if (isPrivate == null || !mounted) return;
    final count = await ref
        .read(dataCentreRepositoryProvider)
        .bulkSetPrivacy(selectedIds, isPrivate: isPrivate);
    ref.read(tableSelectionProvider.notifier).clear();
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Updated privacy on $count entries.')),
        );
    }
  }

  Future<void> _bulkLinkGoal(Set<String> selectedIds) async {
    final goals =
        ref.read(atlasGoalsStreamProvider).value ?? const <AtlasGoal>[];
    final activeGoals =
        goals.where((g) => g.deletedAtUtc == null).toList(growable: false);
    if (activeGoals.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Create an Atlas goal first.')),
        );
      return;
    }
    final goalId = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text('Link ${selectedIds.length} to goal'),
        children: [
          for (final g in activeGoals)
            SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop(g.id),
              child: Text(g.title),
            ),
        ],
      ),
    );
    if (goalId == null || !mounted) return;
    final count = await ref
        .read(dataCentreRepositoryProvider)
        .bulkLinkToGoal(selectedIds, goalId);
    ref.read(tableSelectionProvider.notifier).clear();
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Added $count goal links.')),
        );
    }
  }

  Future<void> _bulkShiftDate(Set<String> selectedIds) async {
    final action = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text('Shift date (${selectedIds.length})'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.of(dialogContext).pop('+1'),
            child: const Text('Shift +1 day'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.of(dialogContext).pop('-1'),
            child: const Text('Shift -1 day'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.of(dialogContext).pop('+7'),
            child: const Text('Shift +7 days'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.of(dialogContext).pop('pick'),
            child: const Text('Move to specific date…'),
          ),
        ],
      ),
    );
    if (action == null || !mounted) return;

    final repo = ref.read(dataCentreRepositoryProvider);
    int updated = 0;
    if (action == 'pick') {
      final picked = await pickAtlasLogicalDate(context, today: _today());
      if (picked == null || !mounted) return;
      updated = await repo.bulkShiftLogicalDate(
        selectedIds,
        targetIsoDate: picked,
      );
    } else {
      final delta = int.parse(action);
      updated = await repo.bulkShiftLogicalDate(selectedIds, deltaDays: delta);
    }
    ref.read(tableSelectionProvider.notifier).clear();
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Shifted dates on $updated entries.')),
        );
    }
  }

  Future<void> _bulkDelete(Set<String> selectedIds) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${selectedIds.length} entries?'),
        content: const Text(
          'Soft-deletes selected entries and removes their goal links.',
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
    if (confirmed != true || !mounted) return;
    final count = await ref
        .read(dataCentreRepositoryProvider)
        .bulkSoftDeleteLogNodes(selectedIds);
    ref.read(tableSelectionProvider.notifier).clear();
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Deleted $count entries.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final bundles =
        ref.watch(allLogSchemaBundlesProvider).value ?? const <LogSchemaBundle>[];
    final activeBundle = ref.watch(resolvedTableSchemaBundleProvider);
    final config = ref.watch(tableViewConfigProvider);
    final columns = ref.watch(tableColumnsProvider);
    final allRowsAsync = ref.watch(tableRowsProvider);
    final filteredAsync = ref.watch(filteredTableRowsProvider);
    final selectedIds = ref.watch(tableSelectionProvider);
    final summary = ref.watch(tableMetricSummaryProvider);

    // Keep search input synchronized when a Saved View hydrates table config.
    if (_searchController.text != config.searchQuery &&
        !FocusScope.of(context).hasPrimaryFocus) {
      _searchController.text = config.searchQuery;
    }

    if (bundles.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(tokens.spaceLg),
          child: PaperCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('No schemas yet', style: tokens.sectionTitle),
                SizedBox(height: tokens.spaceSm),
                Text(
                  'Log schemas appear here as filterable spreadsheets once created.',
                  style: tokens.bodySecondary,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final totalCount = allRowsAsync.value?.length ?? 0;
    final filteredRows = filteredAsync.value ?? const <TableRowModel>[];
    const checkboxColW = 44.0;
    const actionsColW = 46.0;
    final totalTableW = checkboxColW +
        actionsColW +
        columns.fold<double>(0, (sum, c) => sum + c.width);
    final allVisibleSelected = filteredRows.isNotEmpty &&
        filteredRows.every((r) => selectedIds.contains(r.id));

    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.spaceLg,
        tokens.spaceSm,
        tokens.spaceLg,
        tokens.spaceMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Schema switcher + actions row.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final bundle in bundles)
                  Padding(
                    padding: EdgeInsets.only(right: tokens.spaceXs),
                    child: ChoiceChip(
                      label: Text(bundle.schema.name),
                      selected: activeBundle?.schema.id == bundle.schema.id,
                      onSelected: (_) {
                        ref.read(tableSelectionProvider.notifier).clear();
                        ref.read(activeSavedViewIdProvider.notifier).setId(null);
                        _searchController.clear();
                        _updateConfig(
                          TableViewConfig(
                            schemaId: bundle.schema.id,
                            schemaSlug: bundle.schema.slug,
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: tokens.spaceSm),
          Wrap(
            spacing: tokens.spaceXs,
            runSpacing: tokens.spaceXs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilterChip(
                avatar: const Icon(Icons.tune_outlined, size: 16),
                label: Text(
                  config.activeFilterCount > 0
                      ? 'Filters (${config.activeFilterCount})'
                      : 'Filters',
                ),
                selected: _filtersExpanded || config.activeFilterCount > 0,
                onSelected: (v) => setState(() => _filtersExpanded = v),
              ),
              if (activeBundle != null)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.symmetric(horizontal: tokens.spaceSm),
                  ),
                  onPressed: () => unawaited(
                    LogNodeEditorSheet.show(
                      context,
                      schemaId: activeBundle.schema.id,
                    ),
                  ),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Entry'),
                ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.symmetric(horizontal: tokens.spaceSm),
                ),
                onPressed: () => unawaited(_saveTableView(activeBundle)),
                icon: const Icon(Icons.bookmark_add_outlined, size: 16),
                label: const Text('Save'),
              ),
            ],
          ),
          if (_filtersExpanded) ...[
            SizedBox(height: tokens.spaceSm),
            PaperCard(
              subtle: true,
              padding: EdgeInsets.all(tokens.spaceMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _searchController,
                    onChanged: (value) =>
                        _updateConfig(config.copyWith(searchQuery: value)),
                    decoration: InputDecoration(
                      labelText: 'Search rows',
                      prefixIcon: const Icon(Icons.search, size: 18),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _searchController.clear();
                                _updateConfig(config.copyWith(searchQuery: ''));
                              },
                              icon: const Icon(Icons.close, size: 18),
                            )
                          : null,
                    ),
                  ),
                  SizedBox(height: tokens.spaceSm),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final preset in const <DateRangePreset>[
                          DateRangePreset.all,
                          DateRangePreset.last14Days,
                          DateRangePreset.last30Days,
                          DateRangePreset.last90Days,
                          DateRangePreset.ytd,
                        ])
                          Padding(
                            padding: EdgeInsets.only(right: tokens.spaceXs),
                            child: ChoiceChip(
                              label: Text(preset.label),
                              selected: config.dateRange == preset,
                              onSelected: (_) =>
                                  _updateConfig(config.copyWith(dateRange: preset)),
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(height: tokens.spaceSm),
                  Wrap(
                    spacing: tokens.spaceSm,
                    runSpacing: tokens.spaceXs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 148,
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: config.statusFilter ?? '',
                          decoration: const InputDecoration(
                            labelText: 'Status',
                            isDense: true,
                          ),
                          items: [
                            const DropdownMenuItem<String>(
                              value: '',
                              child: Text(
                                'Any status',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            for (final s in LogNodeStatus.values)
                              DropdownMenuItem<String>(
                                value: s.dbValue,
                                child: Text(
                                  s.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (value) {
                            _updateConfig(
                              value == null || value.isEmpty
                                  ? config.copyWith(clearStatusFilter: true)
                                  : config.copyWith(statusFilter: value),
                            );
                          },
                        ),
                      ),
                      for (final p in PrivacyFilter.values)
                        ChoiceChip(
                          label: Text(p.label),
                          selected: config.privacyFilter == p,
                          onSelected: (_) =>
                              _updateConfig(config.copyWith(privacyFilter: p)),
                        ),
                      ActionChip(
                        avatar: const Icon(Icons.filter_alt_outlined, size: 16),
                        label: const Text('+ Field Filter'),
                        onPressed: () => unawaited(_openFieldFilter(activeBundle)),
                      ),
                      if (config.fieldFilter != null)
                        InputChip(
                          label: Text(config.fieldFilter!.toSummaryLabel()),
                          onDeleted: () =>
                              _updateConfig(config.copyWith(clearFieldFilter: true)),
                        ),
                      if (config.activeFilterCount > 0)
                        TextButton(
                          onPressed: () {
                            _searchController.clear();
                            _updateConfig(
                              TableViewConfig(
                                schemaId: activeBundle?.schema.id,
                                schemaSlug: activeBundle?.schema.slug,
                              ),
                            );
                          },
                          child: const Text('Reset'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          if (selectedIds.isNotEmpty) ...[
            SizedBox(height: tokens.spaceSm),
            PaperCard(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.spaceMd,
                vertical: tokens.spaceSm,
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    AtlasBadge(
                      label: '${selectedIds.length} selected',
                      highlighted: true,
                    ),
                    SizedBox(width: tokens.spaceSm),
                    TextButton(
                      onPressed: () => unawaited(_bulkStatus(selectedIds)),
                      child: const Text('Status'),
                    ),
                    TextButton(
                      onPressed: () => unawaited(_bulkPrivacy(selectedIds)),
                      child: const Text('Privacy'),
                    ),
                    TextButton(
                      onPressed: () => unawaited(_bulkLinkGoal(selectedIds)),
                      child: const Text('Link Goal'),
                    ),
                    TextButton(
                      onPressed: () => unawaited(_bulkShiftDate(selectedIds)),
                      child: const Text('Shift Date'),
                    ),
                    TextButton(
                      onPressed: () => unawaited(_bulkDelete(selectedIds)),
                      child: Text(
                        'Delete',
                        style: tokens.label.copyWith(color: tokens.accent),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Clear selection',
                      onPressed: () =>
                          ref.read(tableSelectionProvider.notifier).clear(),
                      icon: const Icon(Icons.close, size: 18),
                    ),
                  ],
                ),
              ),
            ),
          ],
          SizedBox(height: tokens.spaceSm),
          // Virtualized horizontally scrollable spreadsheet.
          Expanded(
            child: PaperCard(
              padding: EdgeInsets.zero,
              child: filteredRows.isEmpty && !filteredAsync.isLoading
                  ? Center(
                      child: Padding(
                        padding: EdgeInsets.all(tokens.spaceXl),
                        child: Text(
                          totalCount == 0
                              ? 'No ${activeBundle?.schema.name ?? ''} entries yet.'
                              : 'No rows match the current filters.',
                          style: tokens.bodySecondary,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: totalTableW,
                        child: Column(
                          children: [
                            // Sticky header row.
                            Container(
                              height: 44,
                              decoration: BoxDecoration(
                                color: tokens.surfaceSubtle,
                                border: Border(
                                  bottom: BorderSide(
                                    color: tokens.hairline,
                                    width: tokens.borderWidth,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: checkboxColW,
                                    child: Checkbox(
                                      value: allVisibleSelected,
                                      onChanged: (_) {
                                        final notifier = ref.read(
                                          tableSelectionProvider.notifier,
                                        );
                                        if (allVisibleSelected) {
                                          notifier.clear();
                                        } else {
                                          notifier.setAll(
                                            filteredRows.map((r) => r.id),
                                          );
                                        }
                                      },
                                    ),
                                  ),
                                  for (final col in columns)
                                    InkWell(
                                      onTap: () {
                                        final sameCol =
                                            config.sortColumnKey == col.key;
                                        _updateConfig(
                                          config.copyWith(
                                            sortColumnKey: col.key,
                                            sortAscending: sameCol
                                                ? !config.sortAscending
                                                : false,
                                          ),
                                        );
                                      },
                                      child: SizedBox(
                                        width: col.width,
                                        height: 44,
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: tokens.spaceSm,
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  col.label,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: tokens.label.copyWith(
                                                    color: config.sortColumnKey ==
                                                            col.key
                                                        ? tokens.inkPrimary
                                                        : tokens.inkSecondary,
                                                  ),
                                                ),
                                              ),
                                              if (config.sortColumnKey == col.key)
                                                Icon(
                                                  config.sortAscending
                                                      ? Icons.arrow_upward
                                                      : Icons.arrow_downward,
                                                  size: 14,
                                                  color: tokens.accent,
                                                ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  const SizedBox(width: actionsColW),
                                ],
                              ),
                            ),
                            Expanded(
                              child: ListView.builder(
                                itemCount: filteredRows.length,
                                itemExtent: 48,
                                itemBuilder: (context, index) {
                                  final row = filteredRows[index];
                                  final isSelected =
                                      selectedIds.contains(row.id);
                                  return Container(
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? tokens.accentSoft
                                              .withValues(alpha: 0.5)
                                          : (index.isEven
                                              ? tokens.canvas
                                              : tokens.surfaceSubtle),
                                      border: Border(
                                        bottom: BorderSide(
                                          color: tokens.hairline,
                                          width: tokens.borderWidth * 0.7,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: checkboxColW,
                                          child: Checkbox(
                                            value: isSelected,
                                            onChanged: (_) => ref
                                                .read(
                                                  tableSelectionProvider
                                                      .notifier,
                                                )
                                                .toggle(row.id),
                                          ),
                                        ),
                                        for (final col in columns)
                                          InkWell(
                                            onTap: () => unawaited(
                                              _handleCellTap(row, col),
                                            ),
                                            child: SizedBox(
                                              width: col.width,
                                              height: 48,
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: tokens.spaceSm,
                                                ),
                                                child: Align(
                                                  alignment: Alignment.centerLeft,
                                                  child: Text(
                                                    formatTableRowColumn(row, col),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: col.key ==
                                                            kColLogicalDate
                                                        ? tokens.mono
                                                        : tokens.bodySecondary
                                                            .copyWith(
                                                            color: col.key ==
                                                                    kColTitle
                                                                ? tokens
                                                                    .inkPrimary
                                                                : tokens
                                                                    .inkSecondary,
                                                          ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        SizedBox(
                                          width: actionsColW,
                                          child: IconButton(
                                            tooltip: 'Edit entry',
                                            iconSize: 18,
                                            onPressed: () => unawaited(
                                              LogNodeEditorSheet.show(
                                                context,
                                                schemaId:
                                                    row.entryView.node.schemaId,
                                                existingNodeId: row.id,
                                              ),
                                            ),
                                            icon: Icon(
                                              Icons.edit_outlined,
                                              color: tokens.inkMuted,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
          SizedBox(height: tokens.spaceSm),
          // Footer summary & CSV copy.
          Wrap(
            spacing: tokens.spaceSm,
            runSpacing: tokens.spaceXs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Showing ${filteredRows.length} of $totalCount',
                style: tokens.caption.copyWith(color: tokens.inkPrimary),
              ),
              if (summary != null)
                Text(
                  summary.formatCompact(),
                  style: tokens.caption,
                ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.symmetric(horizontal: tokens.spaceSm),
                ),
                onPressed: filteredRows.isEmpty
                    ? null
                    : () => unawaited(_copyCsv(columns, filteredRows)),
                icon: const Icon(Icons.copy_all_outlined, size: 16),
                label: const Text('Copy CSV'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
