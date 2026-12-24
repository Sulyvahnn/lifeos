import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/sync/change_log_writer.dart';
import '../../../core/sync/uuid_v7.dart';
import '../../../core/time/logical_date.dart';
import '../domain/atlas_models.dart';

/// Transactional repository managing all Atlas writes, cascades, validation,
/// and canonical HLC `change_log` entries.
class AtlasRepository {
  AtlasRepository({
    required this._db,
    required this._changeLogWriter,
    required this._uuidV7,
    int Function()? nowMs,
  }) : _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch);

  final AppDatabase _db;
  final ChangeLogWriter _changeLogWriter;
  final UuidV7 _uuidV7;
  final int Function() _nowMs;

  String get _source => _changeLogWriter.defaultSource;

  // ---------------------------------------------------------------------------
  // Regions
  // ---------------------------------------------------------------------------

  Future<AtlasRegion> createRegion({
    required String name,
    String description = '',
    String iconKey = 'explore',
    String? accentToken,
    int? sortOrder,
    String? batchId,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Region name is required.');
    }
    final trimmedDescription = description.trim();
    final normalizedAccent = _normalizeOptionalString(accentToken);

    return _db.transaction(() async {
      final id = _uuidV7.generate();
      final order = sortOrder ?? await _db.atlasDao.nextRegionSortOrder();
      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'atlas_region',
        entityId: id,
        batchId: batchId,
        fieldDeltas: <String, Object?>{
          'id': id,
          'name': trimmedName,
          'description': trimmedDescription,
          'icon_key': iconKey,
          'accent_token': normalizedAccent,
          'sort_order': order,
          'archived_at_utc': null,
          'source': _source,
          'deleted_at_utc': null,
        },
      );
      final hlcStr = hlc.serialize();
      await _db.atlasDao.upsertRegion(
        AtlasRegionsCompanion.insert(
          id: id,
          name: trimmedName,
          description: Value<String>(trimmedDescription),
          iconKey: Value<String>(iconKey),
          accentToken: Value<String?>(normalizedAccent),
          sortOrder: Value<int>(order),
          source: Value<String>(_source),
          updatedHlc: hlcStr,
        ),
      );
      return (await _db.atlasDao.getRegionById(id))!;
    });
  }

  Future<void> updateRegion({
    required String id,
    required String name,
    required String description,
    required String iconKey,
    required String? accentToken,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Region name is required.');
    }
    final trimmedDescription = description.trim();
    final normalizedAccent = _normalizeOptionalString(accentToken);

    await _db.transaction(() async {
      final existing = await _db.atlasDao.getRegionById(id);
      if (existing == null) {
        throw StateError('Region not found: $id');
      }
      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'atlas_region',
        entityId: id,
        previousSnapshot: _regionSnapshot(existing),
        fieldDeltas: <String, Object?>{
          'name': trimmedName,
          'description': trimmedDescription,
          'icon_key': iconKey,
          'accent_token': normalizedAccent,
          'source': _source,
        },
      );
      await _db.atlasDao.updateRegionFields(
        id,
        AtlasRegionsCompanion(
          name: Value<String>(trimmedName),
          description: Value<String>(trimmedDescription),
          iconKey: Value<String>(iconKey),
          accentToken: Value<String?>(normalizedAccent),
          source: Value<String>(_source),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
    });
  }

  Future<void> reorderRegions(List<String> orderedIds) async {
    if (orderedIds.isEmpty) {
      return;
    }
    final batchId = _uuidV7.generate();
    await _db.transaction(() async {
      for (var i = 0; i < orderedIds.length; i++) {
        final id = orderedIds[i];
        final existing = await _db.atlasDao.getRegionById(id);
        if (existing == null || existing.sortOrder == i) {
          continue;
        }
        final hlc = await _changeLogWriter.recordUpsert(
          entityType: 'atlas_region',
          entityId: id,
          batchId: batchId,
          previousSnapshot: _regionSnapshot(existing),
          fieldDeltas: <String, Object?>{
            'sort_order': i,
            'source': _source,
          },
        );
        await _db.atlasDao.updateRegionFields(
          id,
          AtlasRegionsCompanion(
            sortOrder: Value<int>(i),
            source: Value<String>(_source),
            updatedHlc: Value<String>(hlc.serialize()),
          ),
        );
      }
    });
  }

  Future<void> setRegionArchived(String id, {required bool archived}) async {
    await _db.transaction(() async {
      final existing = await _db.atlasDao.getRegionById(id);
      if (existing == null) {
        throw StateError('Region not found: $id');
      }
      final archivedAt = archived ? _nowMs() : null;
      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'atlas_region',
        entityId: id,
        previousSnapshot: _regionSnapshot(existing),
        fieldDeltas: <String, Object?>{
          'archived_at_utc': archivedAt,
          'source': _source,
        },
      );
      await _db.atlasDao.updateRegionFields(
        id,
        AtlasRegionsCompanion(
          archivedAtUtc: Value<int?>(archivedAt),
          source: Value<String>(_source),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
    });
  }

  /// Soft-deletes a region and cascades cleanly to child goals, milestones,
  /// and entity links while clearing `region_id` on linked Life Eras.
  Future<void> softDeleteRegion(String id) async {
    final batchId = _uuidV7.generate();
    final now = _nowMs();

    await _db.transaction(() async {
      final existing = await _db.atlasDao.getRegionById(id);
      if (existing == null) {
        return;
      }

      final goals = await _db.atlasDao.getGoalsByRegion(id);
      final goalIds = goals.map((g) => g.id).toList(growable: false);
      final milestoneIds = <String>[];

      for (final goal in goals) {
        final milestones = await _db.atlasDao.getMilestonesForGoal(goal.id);
        for (final milestone in milestones) {
          milestoneIds.add(milestone.id);
          await _softDeleteMilestoneInternal(
            milestone: milestone,
            now: now,
            batchId: batchId,
          );
        }
        await _softDeleteGoalOnlyInternal(
          goal: goal,
          now: now,
          batchId: batchId,
        );
      }

      await _softDeleteEntityLinksForTargets(
        targetType: 'goal',
        targetIds: goalIds,
        now: now,
        batchId: batchId,
      );
      await _softDeleteEntityLinksForTargets(
        targetType: 'milestone',
        targetIds: milestoneIds,
        now: now,
        batchId: batchId,
      );
      await _softDeleteEntityLinksForTargets(
        targetType: 'region',
        targetIds: <String>[id],
        now: now,
        batchId: batchId,
      );

      final eras = await _db.atlasDao.getErasByRegion(id);
      for (final era in eras) {
        final eraHlc = await _changeLogWriter.recordUpsert(
          entityType: 'atlas_era',
          entityId: era.id,
          batchId: batchId,
          previousSnapshot: _eraSnapshot(era),
          fieldDeltas: <String, Object?>{
            'region_id': null,
            'source': _source,
          },
        );
        await _db.atlasDao.updateEraFields(
          era.id,
          AtlasErasCompanion(
            regionId: const Value<String?>(null),
            source: Value<String>(_source),
            updatedHlc: Value<String>(eraHlc.serialize()),
          ),
        );
      }

      final hlc = await _changeLogWriter.recordDelete(
        entityType: 'atlas_region',
        entityId: id,
        batchId: batchId,
        previousSnapshot: _regionSnapshot(existing),
      );
      await _db.atlasDao.updateRegionFields(
        id,
        AtlasRegionsCompanion(
          deletedAtUtc: Value<int?>(now),
          source: Value<String>(_source),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
    });
  }

  /// Seeds 4 editable/deletable starter regions in a single change-log batch.
  /// No-op when any live region already exists unless [force] is `true`.
  Future<int> seedStarterRegions({bool force = false}) async {
    const starters = <({String name, String description, String iconKey, String? accent})>[
      (
        name: 'Health',
        description: 'Energy, strength, sleep, and longevity.',
        iconKey: 'favorite',
        accent: 'accent',
      ),
      (
        name: 'Craft',
        description: 'Career, deep work, and creative mastery.',
        iconKey: 'work',
        accent: null,
      ),
      (
        name: 'Relationships',
        description: 'Family, friendships, and community.',
        iconKey: 'groups',
        accent: null,
      ),
      (
        name: 'Growth',
        description: 'Learning, curiosity, and personal clarity.',
        iconKey: 'menu_book',
        accent: 'muted',
      ),
    ];

    final batchId = _uuidV7.generate();
    return _db.transaction(() async {
      final existing = await _db.atlasDao.getRegions(includeArchived: true);
      if (!force && existing.isNotEmpty) {
        return 0;
      }
      var nextOrder = await _db.atlasDao.nextRegionSortOrder();
      for (final starter in starters) {
        await createRegion(
          name: starter.name,
          description: starter.description,
          iconKey: starter.iconKey,
          accentToken: starter.accent,
          sortOrder: nextOrder++,
          batchId: batchId,
        );
      }
      return starters.length;
    });
  }

  // ---------------------------------------------------------------------------
  // Goals
  // ---------------------------------------------------------------------------

  Future<AtlasGoal> createGoal({
    required String regionId,
    required String title,
    String descriptionMd = '',
    GoalStatus status = GoalStatus.active,
    String? targetDate,
    GoalProgressMode progressMode = GoalProgressMode.manual,
    double manualProgressPct = 0.0,
    MetricRule? metricRule,
    bool isPrivate = false,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Goal title is required.');
    }
    final normalizedTarget = _validateOptionalDate(targetDate, 'targetDate');
    final clampedManual = manualProgressPct.clamp(0.0, 100.0);
    final encodedRule = _validateAndEncodeRule(progressMode, metricRule);

    return _db.transaction(() async {
      final id = _uuidV7.generate();
      final achievedAt = status == GoalStatus.achieved ? _nowMs() : null;
      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'atlas_goal',
        entityId: id,
        fieldDeltas: <String, Object?>{
          'id': id,
          'region_id': regionId,
          'title': trimmedTitle,
          'description_md': descriptionMd.trim(),
          'status': status.dbValue,
          'target_date': normalizedTarget,
          'achieved_at_utc': achievedAt,
          'progress_mode': progressMode.dbValue,
          'manual_progress_pct': clampedManual,
          'metric_rule_json': encodedRule,
          'is_private': isPrivate,
          'source': _source,
          'deleted_at_utc': null,
        },
      );
      await _db.atlasDao.upsertGoal(
        AtlasGoalsCompanion.insert(
          id: id,
          regionId: regionId,
          title: trimmedTitle,
          descriptionMd: Value<String>(descriptionMd.trim()),
          status: Value<String>(status.dbValue),
          targetDate: Value<String?>(normalizedTarget),
          achievedAtUtc: Value<int?>(achievedAt),
          progressMode: Value<String>(progressMode.dbValue),
          manualProgressPct: Value<double>(clampedManual),
          metricRuleJson: Value<String?>(encodedRule),
          isPrivate: Value<bool>(isPrivate),
          source: Value<String>(_source),
          updatedHlc: hlc.serialize(),
        ),
      );
      return (await _db.atlasDao.getGoalById(id))!;
    });
  }

  Future<void> updateGoal({
    required String id,
    required String regionId,
    required String title,
    required String descriptionMd,
    required GoalStatus status,
    required String? targetDate,
    required GoalProgressMode progressMode,
    required double manualProgressPct,
    required MetricRule? metricRule,
    required bool isPrivate,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Goal title is required.');
    }
    final normalizedTarget = _validateOptionalDate(targetDate, 'targetDate');
    final clampedManual = manualProgressPct.clamp(0.0, 100.0);
    final encodedRule = _validateAndEncodeRule(progressMode, metricRule);

    await _db.transaction(() async {
      final existing = await _db.atlasDao.getGoalById(id);
      if (existing == null) {
        throw StateError('Goal not found: $id');
      }
      final previousStatus = GoalStatus.fromDb(existing.status);
      final achievedAt = switch ((previousStatus, status)) {
        (_, GoalStatus.achieved) when existing.achievedAtUtc != null =>
          existing.achievedAtUtc,
        (_, GoalStatus.achieved) => _nowMs(),
        _ => null,
      };
      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'atlas_goal',
        entityId: id,
        previousSnapshot: _goalSnapshot(existing),
        fieldDeltas: <String, Object?>{
          'region_id': regionId,
          'title': trimmedTitle,
          'description_md': descriptionMd.trim(),
          'status': status.dbValue,
          'target_date': normalizedTarget,
          'achieved_at_utc': achievedAt,
          'progress_mode': progressMode.dbValue,
          'manual_progress_pct': clampedManual,
          'metric_rule_json': encodedRule,
          'is_private': isPrivate,
          'source': _source,
        },
      );
      await _db.atlasDao.updateGoalFields(
        id,
        AtlasGoalsCompanion(
          regionId: Value<String>(regionId),
          title: Value<String>(trimmedTitle),
          descriptionMd: Value<String>(descriptionMd.trim()),
          status: Value<String>(status.dbValue),
          targetDate: Value<String?>(normalizedTarget),
          achievedAtUtc: Value<int?>(achievedAt),
          progressMode: Value<String>(progressMode.dbValue),
          manualProgressPct: Value<double>(clampedManual),
          metricRuleJson: Value<String?>(encodedRule),
          isPrivate: Value<bool>(isPrivate),
          source: Value<String>(_source),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
    });
  }

  Future<void> updateManualProgress(String id, double pct) async {
    final clamped = pct.isFinite ? pct.clamp(0.0, 100.0) : 0.0;
    await _db.transaction(() async {
      final existing = await _db.atlasDao.getGoalById(id);
      if (existing == null) {
        throw StateError('Goal not found: $id');
      }
      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'atlas_goal',
        entityId: id,
        previousSnapshot: _goalSnapshot(existing),
        fieldDeltas: <String, Object?>{
          'manual_progress_pct': clamped,
          'source': _source,
        },
      );
      await _db.atlasDao.updateGoalFields(
        id,
        AtlasGoalsCompanion(
          manualProgressPct: Value<double>(clamped),
          source: Value<String>(_source),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
    });
  }

  Future<void> setGoalStatus(String id, GoalStatus status) async {
    await _db.transaction(() async {
      final existing = await _db.atlasDao.getGoalById(id);
      if (existing == null) {
        throw StateError('Goal not found: $id');
      }
      final achievedAt = switch (status) {
        GoalStatus.achieved => existing.achievedAtUtc ?? _nowMs(),
        _ => null,
      };
      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'atlas_goal',
        entityId: id,
        previousSnapshot: _goalSnapshot(existing),
        fieldDeltas: <String, Object?>{
          'status': status.dbValue,
          'achieved_at_utc': achievedAt,
          'source': _source,
        },
      );
      await _db.atlasDao.updateGoalFields(
        id,
        AtlasGoalsCompanion(
          status: Value<String>(status.dbValue),
          achievedAtUtc: Value<int?>(achievedAt),
          source: Value<String>(_source),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
    });
  }

  Future<void> setGoalPrivate(String id, {required bool isPrivate}) async {
    await _db.transaction(() async {
      final existing = await _db.atlasDao.getGoalById(id);
      if (existing == null) {
        throw StateError('Goal not found: $id');
      }
      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'atlas_goal',
        entityId: id,
        previousSnapshot: _goalSnapshot(existing),
        fieldDeltas: <String, Object?>{
          'is_private': isPrivate,
          'source': _source,
        },
      );
      await _db.atlasDao.updateGoalFields(
        id,
        AtlasGoalsCompanion(
          isPrivate: Value<bool>(isPrivate),
          source: Value<String>(_source),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
    });
  }

  /// Soft-deletes a goal, all its active milestones (preventing orphaned FTS5
  /// entries from `fts_atlas_goals_au`), and all direct/milestone links.
  Future<void> softDeleteGoal(String id) async {
    final batchId = _uuidV7.generate();
    final now = _nowMs();

    await _db.transaction(() async {
      final existing = await _db.atlasDao.getGoalById(id);
      if (existing == null) {
        return;
      }

      final milestones = await _db.atlasDao.getMilestonesForGoal(id);
      final milestoneIds = milestones.map((m) => m.id).toList(growable: false);
      for (final milestone in milestones) {
        await _softDeleteMilestoneInternal(
          milestone: milestone,
          now: now,
          batchId: batchId,
        );
      }

      await _softDeleteEntityLinksForTargets(
        targetType: 'milestone',
        targetIds: milestoneIds,
        now: now,
        batchId: batchId,
      );
      await _softDeleteEntityLinksForTargets(
        targetType: 'goal',
        targetIds: <String>[id],
        now: now,
        batchId: batchId,
      );

      await _softDeleteGoalOnlyInternal(
        goal: existing,
        now: now,
        batchId: batchId,
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Milestones
  // ---------------------------------------------------------------------------

  Future<AtlasMilestone> createMilestone({
    required String goalId,
    required String title,
    String description = '',
    String? targetDate,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Milestone title is required.');
    }
    final normalizedTarget = _validateOptionalDate(targetDate, 'targetDate');

    return _db.transaction(() async {
      final id = _uuidV7.generate();
      final order = await _db.atlasDao.nextMilestoneSortOrder(goalId);
      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'atlas_milestone',
        entityId: id,
        fieldDeltas: <String, Object?>{
          'id': id,
          'goal_id': goalId,
          'title': trimmedTitle,
          'description': description.trim(),
          'target_date': normalizedTarget,
          'completed_at_utc': null,
          'sort_order': order,
          'source': _source,
          'deleted_at_utc': null,
        },
      );
      await _db.atlasDao.upsertMilestone(
        AtlasMilestonesCompanion.insert(
          id: id,
          goalId: goalId,
          title: trimmedTitle,
          description: Value<String>(description.trim()),
          targetDate: Value<String?>(normalizedTarget),
          sortOrder: Value<int>(order),
          source: Value<String>(_source),
          updatedHlc: hlc.serialize(),
        ),
      );
      return (await _db.atlasDao.getMilestoneById(id))!;
    });
  }

  Future<void> updateMilestone({
    required String id,
    required String title,
    required String description,
    required String? targetDate,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Milestone title is required.');
    }
    final normalizedTarget = _validateOptionalDate(targetDate, 'targetDate');

    await _db.transaction(() async {
      final existing = await _db.atlasDao.getMilestoneById(id);
      if (existing == null) {
        throw StateError('Milestone not found: $id');
      }
      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'atlas_milestone',
        entityId: id,
        previousSnapshot: _milestoneSnapshot(existing),
        fieldDeltas: <String, Object?>{
          'title': trimmedTitle,
          'description': description.trim(),
          'target_date': normalizedTarget,
          'source': _source,
        },
      );
      await _db.atlasDao.updateMilestoneFields(
        id,
        AtlasMilestonesCompanion(
          title: Value<String>(trimmedTitle),
          description: Value<String>(description.trim()),
          targetDate: Value<String?>(normalizedTarget),
          source: Value<String>(_source),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
    });
  }

  Future<void> toggleMilestoneCompleted(
    String id, {
    required bool completed,
  }) async {
    await _db.transaction(() async {
      final existing = await _db.atlasDao.getMilestoneById(id);
      if (existing == null) {
        throw StateError('Milestone not found: $id');
      }
      final completedAt = completed ? (existing.completedAtUtc ?? _nowMs()) : null;
      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'atlas_milestone',
        entityId: id,
        previousSnapshot: _milestoneSnapshot(existing),
        fieldDeltas: <String, Object?>{
          'completed_at_utc': completedAt,
          'source': _source,
        },
      );
      await _db.atlasDao.updateMilestoneFields(
        id,
        AtlasMilestonesCompanion(
          completedAtUtc: Value<int?>(completedAt),
          source: Value<String>(_source),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
    });
  }

  Future<void> reorderMilestones(String goalId, List<String> orderedIds) async {
    if (orderedIds.isEmpty) {
      return;
    }
    final batchId = _uuidV7.generate();
    await _db.transaction(() async {
      for (var i = 0; i < orderedIds.length; i++) {
        final id = orderedIds[i];
        final existing = await _db.atlasDao.getMilestoneById(id);
        if (existing == null || existing.goalId != goalId || existing.sortOrder == i) {
          continue;
        }
        final hlc = await _changeLogWriter.recordUpsert(
          entityType: 'atlas_milestone',
          entityId: id,
          batchId: batchId,
          previousSnapshot: _milestoneSnapshot(existing),
          fieldDeltas: <String, Object?>{
            'sort_order': i,
            'source': _source,
          },
        );
        await _db.atlasDao.updateMilestoneFields(
          id,
          AtlasMilestonesCompanion(
            sortOrder: Value<int>(i),
            source: Value<String>(_source),
            updatedHlc: Value<String>(hlc.serialize()),
          ),
        );
      }
    });
  }

  Future<void> softDeleteMilestone(String id) async {
    final batchId = _uuidV7.generate();
    final now = _nowMs();
    await _db.transaction(() async {
      final existing = await _db.atlasDao.getMilestoneById(id);
      if (existing == null) {
        return;
      }
      await _softDeleteEntityLinksForTargets(
        targetType: 'milestone',
        targetIds: <String>[id],
        now: now,
        batchId: batchId,
      );
      await _softDeleteMilestoneInternal(
        milestone: existing,
        now: now,
        batchId: batchId,
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Life Eras / Chapters
  // ---------------------------------------------------------------------------

  Future<AtlasEra> createEra({
    required String title,
    String subtitle = '',
    required String startDate,
    String? endDate,
    String? regionId,
    String notesMd = '',
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Chapter title is required.');
    }
    final normalizedStart = LogicalDate.parse(startDate).toIsoString();
    final normalizedEnd = _validateOptionalDate(endDate, 'endDate');
    _assertEraRange(normalizedStart, normalizedEnd);
    final normalizedRegion = _normalizeOptionalString(regionId);

    return _db.transaction(() async {
      final id = _uuidV7.generate();
      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'atlas_era',
        entityId: id,
        fieldDeltas: <String, Object?>{
          'id': id,
          'title': trimmedTitle,
          'subtitle': subtitle.trim(),
          'start_date': normalizedStart,
          'end_date': normalizedEnd,
          'region_id': normalizedRegion,
          'notes_md': notesMd.trim(),
          'source': _source,
          'deleted_at_utc': null,
        },
      );
      await _db.atlasDao.upsertEra(
        AtlasErasCompanion.insert(
          id: id,
          title: trimmedTitle,
          subtitle: Value<String>(subtitle.trim()),
          startDate: normalizedStart,
          endDate: Value<String?>(normalizedEnd),
          regionId: Value<String?>(normalizedRegion),
          notesMd: Value<String>(notesMd.trim()),
          source: Value<String>(_source),
          updatedHlc: hlc.serialize(),
        ),
      );
      return (await _db.atlasDao.getEraById(id))!;
    });
  }

  Future<void> updateEra({
    required String id,
    required String title,
    required String subtitle,
    required String startDate,
    required String? endDate,
    required String? regionId,
    required String notesMd,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Chapter title is required.');
    }
    final normalizedStart = LogicalDate.parse(startDate).toIsoString();
    final normalizedEnd = _validateOptionalDate(endDate, 'endDate');
    _assertEraRange(normalizedStart, normalizedEnd);
    final normalizedRegion = _normalizeOptionalString(regionId);

    await _db.transaction(() async {
      final existing = await _db.atlasDao.getEraById(id);
      if (existing == null) {
        throw StateError('Life chapter not found: $id');
      }
      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'atlas_era',
        entityId: id,
        previousSnapshot: _eraSnapshot(existing),
        fieldDeltas: <String, Object?>{
          'title': trimmedTitle,
          'subtitle': subtitle.trim(),
          'start_date': normalizedStart,
          'end_date': normalizedEnd,
          'region_id': normalizedRegion,
          'notes_md': notesMd.trim(),
          'source': _source,
        },
      );
      await _db.atlasDao.updateEraFields(
        id,
        AtlasErasCompanion(
          title: Value<String>(trimmedTitle),
          subtitle: Value<String>(subtitle.trim()),
          startDate: Value<String>(normalizedStart),
          endDate: Value<String?>(normalizedEnd),
          regionId: Value<String?>(normalizedRegion),
          notesMd: Value<String>(notesMd.trim()),
          source: Value<String>(_source),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
    });
  }

  Future<void> softDeleteEra(String id) async {
    final now = _nowMs();
    await _db.transaction(() async {
      final existing = await _db.atlasDao.getEraById(id);
      if (existing == null) {
        return;
      }
      final hlc = await _changeLogWriter.recordDelete(
        entityType: 'atlas_era',
        entityId: id,
        previousSnapshot: _eraSnapshot(existing),
      );
      await _db.atlasDao.updateEraFields(
        id,
        AtlasErasCompanion(
          deletedAtUtc: Value<int?>(now),
          source: Value<String>(_source),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Internal helpers
  // ---------------------------------------------------------------------------

  Future<void> _softDeleteGoalOnlyInternal({
    required AtlasGoal goal,
    required int now,
    required String batchId,
  }) async {
    final hlc = await _changeLogWriter.recordDelete(
      entityType: 'atlas_goal',
      entityId: goal.id,
      batchId: batchId,
      previousSnapshot: _goalSnapshot(goal),
    );
    await _db.atlasDao.updateGoalFields(
      goal.id,
      AtlasGoalsCompanion(
        deletedAtUtc: Value<int?>(now),
        source: Value<String>(_source),
        updatedHlc: Value<String>(hlc.serialize()),
      ),
    );
  }

  Future<void> _softDeleteMilestoneInternal({
    required AtlasMilestone milestone,
    required int now,
    required String batchId,
  }) async {
    final hlc = await _changeLogWriter.recordDelete(
      entityType: 'atlas_milestone',
      entityId: milestone.id,
      batchId: batchId,
      previousSnapshot: _milestoneSnapshot(milestone),
    );
    await _db.atlasDao.updateMilestoneFields(
      milestone.id,
      AtlasMilestonesCompanion(
        deletedAtUtc: Value<int?>(now),
        source: Value<String>(_source),
        updatedHlc: Value<String>(hlc.serialize()),
      ),
    );
  }

  Future<void> _softDeleteEntityLinksForTargets({
    required String targetType,
    required List<String> targetIds,
    required int now,
    required String batchId,
  }) async {
    final links = await _db.atlasDao.getActiveEntityLinksForTargets(
      targetType: targetType,
      targetIds: targetIds,
    );
    for (final link in links) {
      final hlc = await _changeLogWriter.recordDelete(
        entityType: 'entity_link',
        entityId: link.id,
        batchId: batchId,
        previousSnapshot: _entityLinkSnapshot(link),
      );
      await _db.atlasDao.updateEntityLinkFields(
        link.id,
        EntityLinksCompanion(
          deletedAtUtc: Value<int?>(now),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
    }
  }

  String? _normalizeOptionalString(String? raw) {
    if (raw == null) {
      return null;
    }
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  String? _validateOptionalDate(String? raw, String fieldName) {
    final normalized = _normalizeOptionalString(raw);
    if (normalized == null) {
      return null;
    }
    final parsed = LogicalDate.tryParse(normalized);
    if (parsed == null) {
      throw ArgumentError.value(raw, fieldName, 'Expected YYYY-MM-DD date.');
    }
    return parsed.toIsoString();
  }

  void _assertEraRange(String startDate, String? endDate) {
    if (endDate == null) {
      return;
    }
    final start = LogicalDate.parse(startDate);
    final end = LogicalDate.parse(endDate);
    if (end < start) {
      throw ArgumentError.value(
        endDate,
        'endDate',
        'End date cannot be earlier than start date.',
      );
    }
  }

  String? _validateAndEncodeRule(
    GoalProgressMode mode,
    MetricRule? rule,
  ) {
    if (mode != GoalProgressMode.logMetric) {
      return rule?.toJsonString();
    }
    if (rule == null) {
      throw ArgumentError.value(
        rule,
        'metricRule',
        'A valid metric rule is required for log_metric progress mode.',
      );
    }
    final error = rule.validate();
    if (error != null) {
      throw ArgumentError.value(rule, 'metricRule', error);
    }
    return rule.toJsonString();
  }

  Map<String, Object?> _regionSnapshot(AtlasRegion row) => <String, Object?>{
        'id': row.id,
        'name': row.name,
        'description': row.description,
        'icon_key': row.iconKey,
        'accent_token': row.accentToken,
        'sort_order': row.sortOrder,
        'archived_at_utc': row.archivedAtUtc,
        'source': row.source,
        'updated_hlc': row.updatedHlc,
        'deleted_at_utc': row.deletedAtUtc,
      };

  Map<String, Object?> _goalSnapshot(AtlasGoal row) => <String, Object?>{
        'id': row.id,
        'region_id': row.regionId,
        'title': row.title,
        'description_md': row.descriptionMd,
        'status': row.status,
        'target_date': row.targetDate,
        'achieved_at_utc': row.achievedAtUtc,
        'progress_mode': row.progressMode,
        'manual_progress_pct': row.manualProgressPct,
        'metric_rule_json': row.metricRuleJson,
        'is_private': row.isPrivate,
        'source': row.source,
        'updated_hlc': row.updatedHlc,
        'deleted_at_utc': row.deletedAtUtc,
      };

  Map<String, Object?> _milestoneSnapshot(AtlasMilestone row) =>
      <String, Object?>{
        'id': row.id,
        'goal_id': row.goalId,
        'title': row.title,
        'description': row.description,
        'target_date': row.targetDate,
        'completed_at_utc': row.completedAtUtc,
        'sort_order': row.sortOrder,
        'source': row.source,
        'updated_hlc': row.updatedHlc,
        'deleted_at_utc': row.deletedAtUtc,
      };

  Map<String, Object?> _eraSnapshot(AtlasEra row) => <String, Object?>{
        'id': row.id,
        'title': row.title,
        'subtitle': row.subtitle,
        'start_date': row.startDate,
        'end_date': row.endDate,
        'region_id': row.regionId,
        'notes_md': row.notesMd,
        'source': row.source,
        'updated_hlc': row.updatedHlc,
        'deleted_at_utc': row.deletedAtUtc,
      };

  Map<String, Object?> _entityLinkSnapshot(EntityLink row) => <String, Object?>{
        'id': row.id,
        'source_type': row.sourceType,
        'source_id': row.sourceId,
        'target_type': row.targetType,
        'target_id': row.targetId,
        'link_kind': row.linkKind,
        'created_at_utc': row.createdAtUtc,
        'updated_hlc': row.updatedHlc,
        'deleted_at_utc': row.deletedAtUtc,
      };
}
