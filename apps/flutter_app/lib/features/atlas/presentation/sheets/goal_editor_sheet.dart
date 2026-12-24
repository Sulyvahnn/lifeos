import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers.dart';
import '../../../../app/widgets/paper_card.dart';
import '../../../../core/db/app_database.dart';
import '../../../../core/theme/lifeos_tokens.dart';
import '../../../../core/time/logical_date.dart';
import '../../application/atlas_providers.dart';
import '../../domain/atlas_models.dart';
import '../../domain/goal_progress_engine.dart';
import '../widgets/atlas_progress_bar.dart';

const String _kCustomSchemaValue = '__custom_schema__';

/// Modal bottom sheet for creating or editing an Atlas Goal across `manual`,
/// `milestones`, and `log_metric` progress modes.
class GoalEditorSheet extends ConsumerStatefulWidget {
  const GoalEditorSheet({
    super.key,
    required this.availableRegions,
    this.initialRegionId,
    this.existing,
  });

  final List<AtlasRegion> availableRegions;
  final String? initialRegionId;
  final AtlasGoal? existing;

  static Future<AtlasGoal?> show(
    BuildContext context, {
    required List<AtlasRegion> availableRegions,
    String? initialRegionId,
    AtlasGoal? existing,
  }) {
    return showModalBottomSheet<AtlasGoal>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => GoalEditorSheet(
        availableRegions: availableRegions,
        initialRegionId: initialRegionId,
        existing: existing,
      ),
    );
  }

  @override
  ConsumerState<GoalEditorSheet> createState() => _GoalEditorSheetState();
}

class _GoalEditorSheetState extends ConsumerState<GoalEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _schemaIdController;
  late final TextEditingController _fieldKeyController;
  late final TextEditingController _targetValueController;

  late String _regionId;
  late GoalStatus _status;
  String? _targetDate;
  late GoalProgressMode _progressMode;
  late double _manualProgressPct;
  late bool _isPrivate;

  late MetricAggregation _aggregation;
  String? _windowStart;
  String? _windowEnd;
  late bool _onlyLinked;
  bool _forceCustomSchema = false;

  bool _saving = false;
  String? _errorText;

  bool get _isEditing => widget.existing != null;

  void _onMetricFieldChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final parsedRule = MetricRule.tryParseJson(existing?.metricRuleJson);

    _titleController = TextEditingController(text: existing?.title ?? '');
    _descriptionController =
        TextEditingController(text: existing?.descriptionMd ?? '');
    _schemaIdController = TextEditingController(text: parsedRule?.schemaId ?? '');
    _fieldKeyController = TextEditingController(text: parsedRule?.fieldKey ?? '');
    _targetValueController = TextEditingController(
      text: parsedRule == null ? '' : formatMetricNumber(parsedRule.targetValue),
    );
    _schemaIdController.addListener(_onMetricFieldChanged);
    _fieldKeyController.addListener(_onMetricFieldChanged);

    final candidateRegion = existing?.regionId ?? widget.initialRegionId;
    if (candidateRegion != null &&
        widget.availableRegions.any((r) => r.id == candidateRegion)) {
      _regionId = candidateRegion;
    } else {
      _regionId = widget.availableRegions.first.id;
    }

    _status = existing == null
        ? GoalStatus.active
        : GoalStatus.fromDb(existing.status);
    _targetDate = existing?.targetDate;
    _progressMode = existing == null
        ? GoalProgressMode.manual
        : GoalProgressMode.fromDb(existing.progressMode);
    _manualProgressPct =
        (existing?.manualProgressPct ?? 0.0).clamp(0.0, 100.0);
    _isPrivate = existing?.isPrivate ?? false;

    _aggregation = parsedRule?.aggregation ?? MetricAggregation.sum;
    _windowStart = parsedRule?.windowStart;
    _windowEnd = parsedRule?.windowEnd;
    _onlyLinked = parsedRule?.onlyLinked ?? false;
  }

  @override
  void dispose() {
    _schemaIdController.removeListener(_onMetricFieldChanged);
    _fieldKeyController.removeListener(_onMetricFieldChanged);
    _titleController.dispose();
    _descriptionController.dispose();
    _schemaIdController.dispose();
    _fieldKeyController.dispose();
    _targetValueController.dispose();
    super.dispose();
  }

  LogicalDate _today() {
    return LogicalDate.today(
      rolloverHour: ref.read(dayRolloverHourProvider),
      clock: ref.read(atlasClockProvider),
    );
  }

  Future<void> _pickDate(
    String? current,
    ValueChanged<String?> onPicked,
  ) async {
    final picked = await pickAtlasLogicalDate(
      context,
      initialIsoDate: current,
      today: _today(),
    );
    if (picked != null && mounted) {
      setState(() {
        onPicked(picked);
        _errorText = null;
      });
    }
  }

  Future<void> _save() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    MetricRule? rule;
    if (_progressMode == GoalProgressMode.logMetric) {
      final parsedTarget = double.tryParse(_targetValueController.text.trim());
      if (parsedTarget == null || !parsedTarget.isFinite || parsedTarget <= 0) {
        setState(() => _errorText = 'Enter a target value greater than 0.');
        return;
      }
      rule = MetricRule(
        schemaId: _schemaIdController.text.trim(),
        fieldKey: _fieldKeyController.text.trim(),
        aggregation: _aggregation,
        targetValue: parsedTarget,
        windowStart: _windowStart,
        windowEnd: _windowEnd,
        onlyLinked: _onlyLinked,
      );
      final validationError = rule.validate();
      if (validationError != null) {
        setState(() => _errorText = validationError);
        return;
      }
    }

    setState(() {
      _saving = true;
      _errorText = null;
    });

    final repo = ref.read(atlasRepositoryProvider);
    try {
      AtlasGoal? result;
      if (_isEditing) {
        await repo.updateGoal(
          id: widget.existing!.id,
          regionId: _regionId,
          title: _titleController.text,
          descriptionMd: _descriptionController.text,
          status: _status,
          targetDate: _targetDate,
          progressMode: _progressMode,
          manualProgressPct: _manualProgressPct,
          metricRule: rule,
          isPrivate: _isPrivate,
        );
        result = widget.existing;
      } else {
        result = await repo.createGoal(
          regionId: _regionId,
          title: _titleController.text,
          descriptionMd: _descriptionController.text,
          status: _status,
          targetDate: _targetDate,
          progressMode: _progressMode,
          manualProgressPct: _manualProgressPct,
          metricRule: rule,
          isPrivate: _isPrivate,
        );
      }
      if (mounted) {
        Navigator.of(context).pop(result);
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

  Widget _buildMetricRuleSection(
    LifeOsTokens tokens,
    List<SchemaMetricCatalog> catalogs,
  ) {
    SchemaMetricCatalog? matchedCatalog;
    final currentSchemaText = _schemaIdController.text.trim();
    for (final catalog in catalogs) {
      if (catalog.schemaId == currentSchemaText ||
          catalog.slug == currentSchemaText) {
        matchedCatalog = catalog;
        break;
      }
    }
    final effectiveDropdownValue = _forceCustomSchema
        ? _kCustomSchemaValue
        : (matchedCatalog?.slug ?? _kCustomSchemaValue);

    return PaperCard(
      subtle: true,
      padding: EdgeInsets.all(tokens.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Metric Rollup Rule', style: tokens.cardTitle),
          SizedBox(height: tokens.spaceXs),
          Text(
            'Automatically aggregates numeric fields from active log entries.',
            style: tokens.caption,
          ),
          SizedBox(height: tokens.spaceMd),
          if (catalogs.isNotEmpty) ...[
            DropdownButtonFormField<String>(
              key: ValueKey<String>('metric_schema_dd_$effectiveDropdownValue'),
              initialValue: effectiveDropdownValue,
              decoration: const InputDecoration(
                labelText: 'Log schema',
              ),
              items: [
                for (final catalog in catalogs)
                  DropdownMenuItem<String>(
                    value: catalog.slug,
                    child: Text('${catalog.name} (${catalog.slug})'),
                  ),
                const DropdownMenuItem<String>(
                  value: _kCustomSchemaValue,
                  child: Text('Custom schema slug or ID'),
                ),
              ],
              onChanged: (value) {
                if (value == null) {
                  return;
                }
                setState(() {
                  if (value == _kCustomSchemaValue) {
                    _forceCustomSchema = true;
                  } else {
                    _forceCustomSchema = false;
                    _schemaIdController.text = value;
                    final picked = catalogs.firstWhere((c) => c.slug == value);
                    if (picked.numericFields.isNotEmpty) {
                      _fieldKeyController.text = picked.numericFields.first.key;
                    }
                  }
                });
              },
            ),
            SizedBox(height: tokens.spaceMd),
          ] else ...[
            Wrap(
              spacing: tokens.spaceSm,
              runSpacing: tokens.spaceXs,
              children: [
                ActionChip(
                  label: const Text('sleep'),
                  onPressed: () => setState(() {
                    _forceCustomSchema = false;
                    _schemaIdController.text = 'sleep';
                    if (_fieldKeyController.text.trim().isEmpty) {
                      _fieldKeyController.text = 'duration_hrs';
                    }
                  }),
                ),
                ActionChip(
                  label: const Text('workout'),
                  onPressed: () => setState(() {
                    _forceCustomSchema = false;
                    _schemaIdController.text = 'workout';
                    if (_fieldKeyController.text.trim().isEmpty) {
                      _fieldKeyController.text = 'duration_min';
                    }
                  }),
                ),
              ],
            ),
            SizedBox(height: tokens.spaceSm),
          ],
          TextFormField(
            controller: _schemaIdController,
            onChanged: (_) {
              if (_forceCustomSchema) {
                _forceCustomSchema = false;
              }
            },
            decoration: const InputDecoration(
              labelText: 'Schema ID or slug',
              hintText: 'e.g. workout or sleep',
            ),
            validator: (value) {
              if (_progressMode != GoalProgressMode.logMetric) {
                return null;
              }
              if (value == null || value.trim().isEmpty) {
                return 'Enter a schema ID or slug.';
              }
              return null;
            },
          ),
          SizedBox(height: tokens.spaceMd),
          if (matchedCatalog != null && matchedCatalog.numericFields.isNotEmpty) ...[
            Wrap(
              spacing: tokens.spaceSm,
              runSpacing: tokens.spaceXs,
              children: [
                for (final field in matchedCatalog.numericFields)
                  ChoiceChip(
                    label: Text(
                      field.unit == null
                          ? field.label
                          : '${field.label} (${field.unit})',
                    ),
                    selected: _fieldKeyController.text.trim() == field.key,
                    onSelected: (_) =>
                        setState(() => _fieldKeyController.text = field.key),
                  ),
              ],
            ),
            SizedBox(height: tokens.spaceSm),
          ],
          TextFormField(
            controller: _fieldKeyController,
            decoration: const InputDecoration(
              labelText: 'Field key (snake_case)',
              hintText: 'e.g. distance_km, duration_hrs',
            ),
            validator: (value) {
              if (_progressMode != GoalProgressMode.logMetric) {
                return null;
              }
              final trimmed = value?.trim() ?? '';
              if (!MetricRule.fieldKeyPattern.hasMatch(trimmed)) {
                return 'Use lowercase letters, digits, and underscores.';
              }
              return null;
            },
          ),
          SizedBox(height: tokens.spaceMd),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<MetricAggregation>(
                  initialValue: _aggregation,
                  decoration: const InputDecoration(
                    labelText: 'Aggregation',
                  ),
                  items: [
                    for (final agg in MetricAggregation.values)
                      DropdownMenuItem<MetricAggregation>(
                        value: agg,
                        child: Text(agg.label),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _aggregation = value);
                    }
                  },
                ),
              ),
              SizedBox(width: tokens.spaceMd),
              Expanded(
                child: TextFormField(
                  controller: _targetValueController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Target value',
                    hintText: 'e.g. 500',
                  ),
                  validator: (value) {
                    if (_progressMode != GoalProgressMode.logMetric) {
                      return null;
                    }
                    final parsed = double.tryParse(value?.trim() ?? '');
                    if (parsed == null || !parsed.isFinite || parsed <= 0) {
                      return 'Must be > 0.';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.spaceMd),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _saving
                      ? null
                      : () => unawaited(
                            _pickDate(_windowStart, (v) => _windowStart = v),
                          ),
                  icon: const Icon(Icons.date_range_outlined, size: 18),
                  label: Text(
                    _windowStart ?? 'Start (any)',
                    style: _windowStart == null ? null : tokens.mono,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              SizedBox(width: tokens.spaceSm),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _saving
                      ? null
                      : () => unawaited(
                            _pickDate(_windowEnd, (v) => _windowEnd = v),
                          ),
                  icon: const Icon(Icons.date_range_outlined, size: 18),
                  label: Text(
                    _windowEnd ?? 'End (any)',
                    style: _windowEnd == null ? null : tokens.mono,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          if (_windowStart != null || _windowEnd != null) ...[
            SizedBox(height: tokens.spaceXs),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _saving
                    ? null
                    : () => setState(() {
                          _windowStart = null;
                          _windowEnd = null;
                        }),
                child: const Text('Clear date window'),
              ),
            ),
          ],
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Only linked logs', style: tokens.body),
            subtitle: Text(
              'Count only log entries explicitly linked to this goal.',
              style: tokens.caption,
            ),
            value: _onlyLinked,
            onChanged: _saving
                ? null
                : (value) => setState(() => _onlyLinked = value),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final catalogs =
        ref.watch(atlasSchemaCatalogsProvider).value ?? const <SchemaMetricCatalog>[];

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
              _isEditing ? 'Edit Goal' : 'New Goal',
              style: tokens.sectionTitle,
            ),
            SizedBox(height: tokens.spaceLg),
            DropdownButtonFormField<String>(
              initialValue: _regionId,
              decoration: const InputDecoration(
                labelText: 'Region',
              ),
              items: [
                for (final region in widget.availableRegions)
                  DropdownMenuItem<String>(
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
                  : (value) {
                      if (value != null) {
                        setState(() => _regionId = value);
                      }
                    },
            ),
            SizedBox(height: tokens.spaceMd),
            TextFormField(
              controller: _titleController,
              autofocus: !_isEditing,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'e.g. Run a Marathon',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a goal title.';
                }
                return null;
              },
            ),
            SizedBox(height: tokens.spaceMd),
            TextFormField(
              controller: _descriptionController,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Description (Markdown, optional)',
                hintText: 'Why this goal matters and what done looks like.',
              ),
            ),
            SizedBox(height: tokens.spaceMd),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<GoalStatus>(
                    initialValue: _status,
                    decoration: const InputDecoration(
                      labelText: 'Status',
                    ),
                    items: [
                      for (final status in GoalStatus.values)
                        DropdownMenuItem<GoalStatus>(
                          value: status,
                          child: Text(status.label),
                        ),
                    ],
                    onChanged: _saving
                        ? null
                        : (value) {
                            if (value != null) {
                              setState(() => _status = value);
                            }
                          },
                  ),
                ),
                SizedBox(width: tokens.spaceMd),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _saving
                        ? null
                        : () => unawaited(
                              _pickDate(_targetDate, (v) => _targetDate = v),
                            ),
                    icon: const Icon(Icons.event_outlined, size: 18),
                    label: Text(
                      _targetDate ?? 'Target date',
                      style: _targetDate == null ? null : tokens.mono,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
            if (_targetDate != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed:
                      _saving ? null : () => setState(() => _targetDate = null),
                  child: const Text('Clear target date'),
                ),
              ),
            SizedBox(height: tokens.spaceLg),
            Text('Progress mode', style: tokens.label),
            SizedBox(height: tokens.spaceSm),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<GoalProgressMode>(
                segments: const [
                  ButtonSegment<GoalProgressMode>(
                    value: GoalProgressMode.manual,
                    label: Text('Manual'),
                  ),
                  ButtonSegment<GoalProgressMode>(
                    value: GoalProgressMode.milestones,
                    label: Text('Milestones'),
                  ),
                  ButtonSegment<GoalProgressMode>(
                    value: GoalProgressMode.logMetric,
                    label: Text('Log Metric'),
                  ),
                ],
                selected: <GoalProgressMode>{_progressMode},
                onSelectionChanged: _saving
                    ? null
                    : (selection) => setState(() {
                          _progressMode = selection.first;
                          _errorText = null;
                        }),
              ),
            ),
            SizedBox(height: tokens.spaceMd),
            if (_progressMode == GoalProgressMode.manual)
              PaperCard(
                subtle: true,
                padding: EdgeInsets.all(tokens.spaceMd),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Current progress', style: tokens.label),
                        Text(
                          '${formatMetricNumber(_manualProgressPct)}%',
                          style: tokens.cardTitle,
                        ),
                      ],
                    ),
                    Slider(
                      value: _manualProgressPct,
                      min: 0,
                      max: 100,
                      divisions: 20,
                      label: '${_manualProgressPct.round()}%',
                      onChanged: _saving
                          ? null
                          : (value) =>
                              setState(() => _manualProgressPct = value),
                    ),
                  ],
                ),
              )
            else if (_progressMode == GoalProgressMode.milestones)
              PaperCard(
                subtle: true,
                padding: EdgeInsets.all(tokens.spaceMd),
                child: Text(
                  'Progress updates automatically as you complete milestones '
                  'on this goal.',
                  style: tokens.bodySecondary,
                ),
              )
            else
              _buildMetricRuleSection(tokens, catalogs),
            SizedBox(height: tokens.spaceMd),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Private / No-MCP', style: tokens.body),
              subtitle: Text(
                'Hard-excluded from MCP tools, resources, and AI search.',
                style: tokens.caption,
              ),
              value: _isPrivate,
              onChanged: _saving
                  ? null
                  : (value) => setState(() => _isPrivate = value),
            ),
            if (_errorText != null) ...[
              SizedBox(height: tokens.spaceSm),
              Text(
                _errorText!,
                style: tokens.caption.copyWith(color: tokens.accent),
              ),
            ],
            SizedBox(height: tokens.spaceLg),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _saving ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                SizedBox(width: tokens.spaceSm),
                FilledButton(
                  onPressed: _saving ? null : () => unawaited(_save()),
                  child: Text(_isEditing ? 'Save Goal' : 'Create Goal'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
