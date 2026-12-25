import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/db/app_database.dart';
import '../../../core/time/logical_date.dart';
import '../domain/atlas_models.dart';
import '../domain/goal_progress_engine.dart';
import 'atlas_repository.dart';

const String kPrefAtlasDriftEnabled = 'atlas_drift_enabled';

enum AtlasSubView { regions, eras, timeline }

enum AtlasGoalFilter { all, active, achieved, paused }

/// Clock provider for Atlas date/drift calculations (overridable in tests).
final atlasClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final atlasRepositoryProvider = Provider<AtlasRepository>((ref) {
  final clock = ref.watch(atlasClockProvider);
  return AtlasRepository(
    db: ref.watch(appDatabaseProvider),
    changeLogWriter: ref.watch(changeLogWriterProvider),
    uuidV7: ref.watch(uuidV7Provider),
    nowMs: () => clock().millisecondsSinceEpoch,
  );
});

class AtlasDriftEnabledNotifier extends Notifier<bool> {
  bool _hasLocalOverride = false;

  @override
  bool build() {
    _hasLocalOverride = false;
    unawaited(_loadPersisted());
    return true;
  }

  Future<void> _loadPersisted() async {
    final raw = await ref
        .read(appDatabaseProvider)
        .preferencesDao
        .getValue(kPrefAtlasDriftEnabled);
    if (!ref.mounted || _hasLocalOverride || raw == null) {
      return;
    }
    state = raw != 'false';
  }

  Future<void> setEnabled(bool enabled) async {
    _hasLocalOverride = true;
    state = enabled;
    await ref
        .read(appDatabaseProvider)
        .preferencesDao
        .setValue(kPrefAtlasDriftEnabled, enabled ? 'true' : 'false');
  }
}

final atlasDriftEnabledProvider =
    NotifierProvider<AtlasDriftEnabledNotifier, bool>(
  AtlasDriftEnabledNotifier.new,
);

class AtlasSubViewNotifier extends Notifier<AtlasSubView> {
  @override
  AtlasSubView build() => AtlasSubView.regions;

  void select(AtlasSubView view) => state = view;
}

final atlasSubViewProvider =
    NotifierProvider<AtlasSubViewNotifier, AtlasSubView>(
  AtlasSubViewNotifier.new,
);

class AtlasGoalFilterNotifier extends Notifier<AtlasGoalFilter> {
  @override
  AtlasGoalFilter build() => AtlasGoalFilter.all;

  void select(AtlasGoalFilter filter) => state = filter;
}

final atlasGoalFilterProvider =
    NotifierProvider<AtlasGoalFilterNotifier, AtlasGoalFilter>(
  AtlasGoalFilterNotifier.new,
);

class AtlasShowArchivedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setShowArchived(bool show) => state = show;
}

final atlasShowArchivedRegionsProvider =
    NotifierProvider<AtlasShowArchivedNotifier, bool>(
  AtlasShowArchivedNotifier.new,
);

// -----------------------------------------------------------------------------
// Raw Drift stream providers
// -----------------------------------------------------------------------------

final atlasAllRegionsStreamProvider = StreamProvider<List<AtlasRegion>>((ref) {
  return ref
      .watch(appDatabaseProvider)
      .atlasDao
      .watchRegions(includeArchived: true);
});

final atlasGoalsStreamProvider = StreamProvider<List<AtlasGoal>>((ref) {
  return ref.watch(appDatabaseProvider).atlasDao.watchGoals();
});

final atlasMilestonesStreamProvider =
    StreamProvider<List<AtlasMilestone>>((ref) {
  return ref.watch(appDatabaseProvider).atlasDao.watchAllActiveMilestones();
});

final atlasErasStreamProvider = StreamProvider<List<AtlasEra>>((ref) {
  return ref.watch(appDatabaseProvider).atlasDao.watchEras();
});

final atlasLogSchemasStreamProvider = StreamProvider<List<LogSchema>>((ref) {
  return ref.watch(appDatabaseProvider).atlasDao.watchActiveLogSchemas();
});

final atlasLogSchemaVersionsStreamProvider =
    StreamProvider<List<LogSchemaVersion>>((ref) {
  return ref.watch(appDatabaseProvider).atlasDao.watchAllLogSchemaVersions();
});

final atlasLogNodesStreamProvider = StreamProvider<List<LogNode>>((ref) {
  return ref.watch(appDatabaseProvider).atlasDao.watchActiveLogNodes();
});

final atlasGoalEntityLinksStreamProvider =
    StreamProvider<List<EntityLink>>((ref) {
  return ref.watch(appDatabaseProvider).atlasDao.watchActiveGoalEntityLinks();
});

final atlasGoalTouchSignalsStreamProvider =
    StreamProvider<List<GoalTouchSignal>>((ref) {
  return ref.watch(appDatabaseProvider).atlasDao.watchAllGoalTouchSignals();
});

final atlasGoalActivityStreamProvider =
    StreamProvider.family<List<GoalActivityItem>, String>((ref, goalId) {
  return ref
      .watch(appDatabaseProvider)
      .atlasDao
      .watchGoalActivityTimeline(goalId);
});

// -----------------------------------------------------------------------------
// Computed view-model providers
// -----------------------------------------------------------------------------

final atlasSchemaCatalogsProvider =
    Provider<AsyncValue<List<SchemaMetricCatalog>>>((ref) {
  final schemasAsync = ref.watch(atlasLogSchemasStreamProvider);
  final versionsAsync = ref.watch(atlasLogSchemaVersionsStreamProvider);

  if (schemasAsync.hasError) {
    return AsyncValue.error(schemasAsync.error!, schemasAsync.stackTrace!);
  }
  if (versionsAsync.hasError) {
    return AsyncValue.error(versionsAsync.error!, versionsAsync.stackTrace!);
  }
  if (!schemasAsync.hasValue || !versionsAsync.hasValue) {
    return const AsyncValue.loading();
  }

  final schemas = schemasAsync.requireValue;
  final versions = versionsAsync.requireValue;

  final latestDefBySchema = <String, String>{};
  for (final schema in schemas) {
    LogSchemaVersion? exact;
    LogSchemaVersion? highest;
    for (final v in versions) {
      if (v.schemaId != schema.id) {
        continue;
      }
      if (v.version == schema.currentVersion) {
        exact = v;
      }
      if (highest == null || v.version > highest.version) {
        highest = v;
      }
    }
    final picked = exact ?? highest;
    if (picked != null) {
      latestDefBySchema[schema.id] = picked.definitionJson;
    }
  }

  final catalogs = schemas
      .map((s) => parseSchemaMetricCatalog(s, latestDefBySchema[s.id]))
      .toList(growable: false);
  return AsyncValue.data(catalogs);
});

final atlasRegionsOverviewProvider =
    Provider<AsyncValue<List<AtlasRegionSummary>>>((ref) {
  final regionsAsync = ref.watch(atlasAllRegionsStreamProvider);
  final goalsAsync = ref.watch(atlasGoalsStreamProvider);
  final milestonesAsync = ref.watch(atlasMilestonesStreamProvider);
  final logNodesAsync = ref.watch(atlasLogNodesStreamProvider);
  final schemasAsync = ref.watch(atlasLogSchemasStreamProvider);
  final catalogsAsync = ref.watch(atlasSchemaCatalogsProvider);
  final linksAsync = ref.watch(atlasGoalEntityLinksStreamProvider);
  final signalsAsync = ref.watch(atlasGoalTouchSignalsStreamProvider);
  final rolloverHour = ref.watch(dayRolloverHourProvider);
  final clock = ref.watch(atlasClockProvider);

  final inputs = <AsyncValue<Object?>>[
    regionsAsync,
    goalsAsync,
    milestonesAsync,
    logNodesAsync,
    schemasAsync,
    catalogsAsync,
    linksAsync,
    signalsAsync,
  ];
  for (final input in inputs) {
    if (input.hasError) {
      return AsyncValue.error(input.error!, input.stackTrace!);
    }
  }
  if (inputs.any((input) => !input.hasValue)) {
    return const AsyncValue.loading();
  }

  final regions = regionsAsync.requireValue;
  final goals = goalsAsync.requireValue;
  final milestones = milestonesAsync.requireValue;
  final logNodes = logNodesAsync.requireValue;
  final schemas = schemasAsync.requireValue;
  final catalogs = catalogsAsync.requireValue;
  final links = linksAsync.requireValue;
  final signals = signalsAsync.requireValue;

  final today = LogicalDate.today(rolloverHour: rolloverHour, clock: clock);
  final slugToSchemaId = <String, String>{
    for (final s in schemas) s.slug: s.id,
  };
  final fieldUnits = _buildFieldUnitsMap(catalogs);

  final milestonesByGoal = <String, List<AtlasMilestone>>{};
  final milestoneToGoal = <String, String>{};
  for (final m in milestones) {
    milestonesByGoal.putIfAbsent(m.goalId, () => <AtlasMilestone>[]).add(m);
    milestoneToGoal[m.id] = m.goalId;
  }

  final linkedLogNodeIdsByGoal = _buildLinkedLogNodeIdsByGoal(
    links,
    milestoneToGoal,
  );
  final touchDatesByGoal = _buildTouchDatesByGoal(signals);

  final goalsByRegion = <String, List<AtlasGoal>>{};
  for (final g in goals) {
    goalsByRegion.putIfAbsent(g.regionId, () => <AtlasGoal>[]).add(g);
  }

  final summaries = <AtlasRegionSummary>[];
  for (final region in regions) {
    final regionGoals = goalsByRegion[region.id] ?? const <AtlasGoal>[];
    final goalSummaries = <AtlasGoalSummary>[];
    var activeCount = 0;
    var achievedCount = 0;

    for (final goal in regionGoals) {
      final status = GoalStatus.fromDb(goal.status);
      if (status == GoalStatus.active) {
        activeCount += 1;
      } else if (status == GoalStatus.achieved) {
        achievedCount += 1;
      }

      final linkedLogIds = linkedLogNodeIdsByGoal[goal.id] ?? const <String>{};
      final parsedRule = MetricRule.tryParseJson(goal.metricRuleJson);
      final progress = computeGoalProgress(
        goal: goal,
        milestones: milestonesByGoal[goal.id] ?? const <AtlasMilestone>[],
        logNodes: logNodes,
        slugToSchemaId: slugToSchemaId,
        linkedLogNodeIds: linkedLogIds,
        fieldUnitsBySchemaAndKey: fieldUnits,
      );

      final activityDates = <LogicalDate>[
        ...?touchDatesByGoal[goal.id],
        ..._matchingRuleActivityDates(
          goal: goal,
          rule: parsedRule,
          logNodes: logNodes,
          slugToSchemaId: slugToSchemaId,
          linkedLogNodeIds: linkedLogIds,
        ),
      ];
      final drift = computeGoalDrift(
        goal: goal,
        today: today,
        activityDates: activityDates,
        rolloverHour: rolloverHour,
      );

      goalSummaries.add(
        AtlasGoalSummary(
          goal: goal,
          region: region,
          progress: progress,
          drift: drift,
          parsedMetricRule: parsedRule,
        ),
      );
    }

    goalSummaries.sort(_compareGoalSummaries);

    summaries.add(
      AtlasRegionSummary(
        region: region,
        goals: goalSummaries,
        totalGoalCount: regionGoals.length,
        activeGoalCount: activeCount,
        achievedGoalCount: achievedCount,
      ),
    );
  }

  return AsyncValue.data(summaries);
});

final atlasErasOverviewProvider =
    Provider<AsyncValue<List<AtlasEraSummary>>>((ref) {
  final erasAsync = ref.watch(atlasErasStreamProvider);
  final regionsAsync = ref.watch(atlasAllRegionsStreamProvider);

  if (erasAsync.hasError) {
    return AsyncValue.error(erasAsync.error!, erasAsync.stackTrace!);
  }
  if (regionsAsync.hasError) {
    return AsyncValue.error(regionsAsync.error!, regionsAsync.stackTrace!);
  }
  if (!erasAsync.hasValue || !regionsAsync.hasValue) {
    return const AsyncValue.loading();
  }

  final regionMap = <String, AtlasRegion>{
    for (final r in regionsAsync.requireValue) r.id: r,
  };
  final items = erasAsync.requireValue
      .map(
        (era) => AtlasEraSummary(
          era: era,
          region: era.regionId == null ? null : regionMap[era.regionId!],
        ),
      )
      .toList(growable: false);
  return AsyncValue.data(items);
});

final atlasGoalDetailProvider =
    Provider.family<AsyncValue<AtlasGoalDetailData?>, String>((ref, goalId) {
  final regionsAsync = ref.watch(atlasAllRegionsStreamProvider);
  final goalsAsync = ref.watch(atlasGoalsStreamProvider);
  final milestonesAsync = ref.watch(atlasMilestonesStreamProvider);
  final logNodesAsync = ref.watch(atlasLogNodesStreamProvider);
  final schemasAsync = ref.watch(atlasLogSchemasStreamProvider);
  final catalogsAsync = ref.watch(atlasSchemaCatalogsProvider);
  final linksAsync = ref.watch(atlasGoalEntityLinksStreamProvider);
  final signalsAsync = ref.watch(atlasGoalTouchSignalsStreamProvider);
  final activityAsync = ref.watch(atlasGoalActivityStreamProvider(goalId));
  final rolloverHour = ref.watch(dayRolloverHourProvider);
  final clock = ref.watch(atlasClockProvider);

  final inputs = <AsyncValue<Object?>>[
    regionsAsync,
    goalsAsync,
    milestonesAsync,
    logNodesAsync,
    schemasAsync,
    catalogsAsync,
    linksAsync,
    signalsAsync,
    activityAsync,
  ];
  for (final input in inputs) {
    if (input.hasError) {
      return AsyncValue.error(input.error!, input.stackTrace!);
    }
  }
  if (inputs.any((input) => !input.hasValue)) {
    return const AsyncValue.loading();
  }

  AtlasGoal? goal;
  for (final candidate in goalsAsync.requireValue) {
    if (candidate.id == goalId) {
      goal = candidate;
      break;
    }
  }
  if (goal == null) {
    return const AsyncValue.data(null);
  }

  AtlasRegion? region;
  for (final candidate in regionsAsync.requireValue) {
    if (candidate.id == goal.regionId) {
      region = candidate;
      break;
    }
  }
  if (region == null) {
    return const AsyncValue.data(null);
  }

  final goalMilestones = milestonesAsync.requireValue
      .where((m) => m.goalId == goalId)
      .toList(growable: false);
  final milestoneToGoal = <String, String>{
    for (final m in goalMilestones) m.id: m.goalId,
  };
  final linkedLogIds = _buildLinkedLogNodeIdsByGoal(
        linksAsync.requireValue,
        milestoneToGoal,
      )[goalId] ??
      const <String>{};

  final schemas = schemasAsync.requireValue;
  final slugToSchemaId = <String, String>{
    for (final s in schemas) s.slug: s.id,
  };
  final catalogs = catalogsAsync.requireValue;
  final fieldUnits = _buildFieldUnitsMap(catalogs);
  final parsedRule = MetricRule.tryParseJson(goal.metricRuleJson);
  final logNodes = logNodesAsync.requireValue;

  final progress = computeGoalProgress(
    goal: goal,
    milestones: goalMilestones,
    logNodes: logNodes,
    slugToSchemaId: slugToSchemaId,
    linkedLogNodeIds: linkedLogIds,
    fieldUnitsBySchemaAndKey: fieldUnits,
  );

  final today = LogicalDate.today(rolloverHour: rolloverHour, clock: clock);
  final touchDatesByGoal = _buildTouchDatesByGoal(signalsAsync.requireValue);
  final activityDates = <LogicalDate>[
    ...?touchDatesByGoal[goalId],
    ..._matchingRuleActivityDates(
      goal: goal,
      rule: parsedRule,
      logNodes: logNodes,
      slugToSchemaId: slugToSchemaId,
      linkedLogNodeIds: linkedLogIds,
    ),
  ];
  final drift = computeGoalDrift(
    goal: goal,
    today: today,
    activityDates: activityDates,
    rolloverHour: rolloverHour,
  );

  String? metricSchemaLabel;
  String? metricUnit;
  if (parsedRule != null) {
    final resolvedId = slugToSchemaId[parsedRule.schemaId] ?? parsedRule.schemaId;
    for (final schema in schemas) {
      if (schema.id == resolvedId) {
        metricSchemaLabel = schema.name;
        break;
      }
    }
    metricUnit = fieldUnits['$resolvedId:${parsedRule.fieldKey}'];
  }

  return AsyncValue.data(
    AtlasGoalDetailData(
      goal: goal,
      region: region,
      milestones: goalMilestones,
      progress: progress,
      activity: activityAsync.requireValue,
      drift: drift,
      parsedMetricRule: parsedRule,
      metricSchemaLabel: metricSchemaLabel,
      metricUnit: metricUnit,
    ),
  );
});

Map<String, String> _buildFieldUnitsMap(List<SchemaMetricCatalog> catalogs) {
  final units = <String, String>{};
  for (final catalog in catalogs) {
    for (final field in catalog.allFields) {
      if (field.unit != null && field.unit!.isNotEmpty) {
        units['${catalog.schemaId}:${field.key}'] = field.unit!;
      }
    }
  }
  return units;
}

Map<String, Set<String>> _buildLinkedLogNodeIdsByGoal(
  List<EntityLink> links,
  Map<String, String> milestoneToGoal,
) {
  final result = <String, Set<String>>{};
  for (final link in links) {
    if (link.sourceType != 'log_node') {
      continue;
    }
    final String? goalId = switch (link.targetType) {
      'goal' => link.targetId,
      'milestone' => milestoneToGoal[link.targetId],
      _ => null,
    };
    if (goalId != null) {
      result.putIfAbsent(goalId, () => <String>{}).add(link.sourceId);
    }
  }
  return result;
}

Map<String, List<LogicalDate>> _buildTouchDatesByGoal(
  List<GoalTouchSignal> signals,
) {
  final result = <String, List<LogicalDate>>{};
  for (final signal in signals) {
    final parsed = LogicalDate.tryParse(signal.logicalDate);
    if (parsed != null) {
      result.putIfAbsent(signal.goalId, () => <LogicalDate>[]).add(parsed);
    }
  }
  return result;
}

Iterable<LogicalDate> _matchingRuleActivityDates({
  required AtlasGoal goal,
  required MetricRule? rule,
  required List<LogNode> logNodes,
  required Map<String, String> slugToSchemaId,
  required Set<String> linkedLogNodeIds,
}) {
  if (GoalProgressMode.fromDb(goal.progressMode) != GoalProgressMode.logMetric ||
      rule == null) {
    return const <LogicalDate>[];
  }
  final matches = matchingLogNodesForRule(
    rule: rule,
    logNodes: logNodes,
    slugToSchemaId: slugToSchemaId,
    linkedLogNodeIds: linkedLogNodeIds,
  );
  final dates = <LogicalDate>[];
  for (final node in matches) {
    final parsed = LogicalDate.tryParse(node.logicalDate);
    if (parsed != null) {
      dates.add(parsed);
    }
  }
  return dates;
}

int _goalStatusPriority(GoalStatus status) {
  return switch (status) {
    GoalStatus.active => 0,
    GoalStatus.paused => 1,
    GoalStatus.achieved => 2,
    GoalStatus.abandoned => 3,
  };
}

int _compareGoalSummaries(AtlasGoalSummary a, AtlasGoalSummary b) {
  final statusCmp =
      _goalStatusPriority(a.status).compareTo(_goalStatusPriority(b.status));
  if (statusCmp != 0) {
    return statusCmp;
  }
  final dateA = a.goal.targetDate;
  final dateB = b.goal.targetDate;
  if (dateA != null && dateB != null) {
    final dateCmp = dateA.compareTo(dateB);
    if (dateCmp != 0) {
      return dateCmp;
    }
  } else if (dateA != null) {
    return -1;
  } else if (dateB != null) {
    return 1;
  }
  return a.goal.title.toLowerCase().compareTo(b.goal.title.toLowerCase());
}

