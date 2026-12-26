import 'package:drift/drift.dart';

import '../../../features/atlas/domain/atlas_models.dart';
import '../../../features/journal/domain/journal_mention_parser.dart';
import '../../time/logical_date.dart';
import '../app_database.dart';
import '../tables/atlas_tables.dart';
import '../tables/journal_tables.dart';
import '../tables/log_node_tables.dart';
import '../tables/system_tables.dart';
import '../tables/task_tables.dart';

part 'atlas_dao.g.dart';

@DriftAccessor(
  tables: [
    AtlasRegions,
    AtlasEras,
    AtlasGoals,
    AtlasMilestones,
    EntityLinks,
    LogSchemas,
    LogSchemaVersions,
    LogNodes,
    JournalDays,
    Tasks,
  ],
)
class AtlasDao extends DatabaseAccessor<AppDatabase> with _$AtlasDaoMixin {
  AtlasDao(super.db);

  // ---------------------------------------------------------------------------
  // Regions
  // ---------------------------------------------------------------------------

  Stream<List<AtlasRegion>> watchRegions({bool includeArchived = false}) {
    final query = select(atlasRegions)
      ..where((t) {
        final live = t.deletedAtUtc.isNull();
        return includeArchived ? live : (live & t.archivedAtUtc.isNull());
      })
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.name),
      ]);
    return query.watch();
  }

  Future<List<AtlasRegion>> getRegions({bool includeArchived = false}) {
    final query = select(atlasRegions)
      ..where((t) {
        final live = t.deletedAtUtc.isNull();
        return includeArchived ? live : (live & t.archivedAtUtc.isNull());
      })
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.name),
      ]);
    return query.get();
  }

  Stream<AtlasRegion?> watchRegionById(String id) {
    final query = select(atlasRegions)
      ..where((t) => t.id.equals(id) & t.deletedAtUtc.isNull());
    return query.watchSingleOrNull();
  }

  Future<AtlasRegion?> getRegionById(String id) {
    final query = select(atlasRegions)
      ..where((t) => t.id.equals(id) & t.deletedAtUtc.isNull());
    return query.getSingleOrNull();
  }

  Future<void> upsertRegion(AtlasRegionsCompanion entry) {
    return into(atlasRegions).insertOnConflictUpdate(entry);
  }

  Future<int> updateRegionFields(String id, AtlasRegionsCompanion entry) {
    return (update(atlasRegions)..where((t) => t.id.equals(id))).write(entry);
  }

  Future<int> nextRegionSortOrder() async {
    final maxExpr = atlasRegions.sortOrder.max();
    final query = selectOnly(atlasRegions)
      ..addColumns([maxExpr])
      ..where(atlasRegions.deletedAtUtc.isNull());
    final row = await query.getSingle();
    final currentMax = row.read(maxExpr);
    return currentMax == null ? 0 : currentMax + 1;
  }

  // ---------------------------------------------------------------------------
  // Goals
  // ---------------------------------------------------------------------------

  Stream<List<AtlasGoal>> watchGoals({String? regionId}) {
    final query = select(atlasGoals)
      ..where((t) {
        final live = t.deletedAtUtc.isNull();
        return regionId == null ? live : (live & t.regionId.equals(regionId));
      })
      ..orderBy([
        (t) => OrderingTerm.asc(t.title),
      ]);
    return query.watch();
  }

  Stream<AtlasGoal?> watchGoalById(String id) {
    final query = select(atlasGoals)
      ..where((t) => t.id.equals(id) & t.deletedAtUtc.isNull());
    return query.watchSingleOrNull();
  }

  Future<AtlasGoal?> getGoalById(String id) {
    final query = select(atlasGoals)
      ..where((t) => t.id.equals(id) & t.deletedAtUtc.isNull());
    return query.getSingleOrNull();
  }

  Future<List<AtlasGoal>> getGoalsByRegion(String regionId) {
    final query = select(atlasGoals)
      ..where((t) => t.regionId.equals(regionId) & t.deletedAtUtc.isNull());
    return query.get();
  }

  Future<void> upsertGoal(AtlasGoalsCompanion entry) {
    return into(atlasGoals).insertOnConflictUpdate(entry);
  }

  Future<int> updateGoalFields(String id, AtlasGoalsCompanion entry) {
    return (update(atlasGoals)..where((t) => t.id.equals(id))).write(entry);
  }

  // ---------------------------------------------------------------------------
  // Milestones
  // ---------------------------------------------------------------------------

  Stream<List<AtlasMilestone>> watchMilestonesForGoal(String goalId) {
    final query = select(atlasMilestones)
      ..where((t) => t.goalId.equals(goalId) & t.deletedAtUtc.isNull())
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.title),
      ]);
    return query.watch();
  }

  Stream<List<AtlasMilestone>> watchAllActiveMilestones() {
    final query = select(atlasMilestones)
      ..where((t) => t.deletedAtUtc.isNull())
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.title),
      ]);
    return query.watch();
  }

  Future<List<AtlasMilestone>> getMilestonesForGoal(String goalId) {
    final query = select(atlasMilestones)
      ..where((t) => t.goalId.equals(goalId) & t.deletedAtUtc.isNull())
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.title),
      ]);
    return query.get();
  }

  Future<AtlasMilestone?> getMilestoneById(String id) {
    final query = select(atlasMilestones)
      ..where((t) => t.id.equals(id) & t.deletedAtUtc.isNull());
    return query.getSingleOrNull();
  }

  Future<void> upsertMilestone(AtlasMilestonesCompanion entry) {
    return into(atlasMilestones).insertOnConflictUpdate(entry);
  }

  Future<int> updateMilestoneFields(String id, AtlasMilestonesCompanion entry) {
    return (update(atlasMilestones)..where((t) => t.id.equals(id))).write(entry);
  }

  Future<int> nextMilestoneSortOrder(String goalId) async {
    final maxExpr = atlasMilestones.sortOrder.max();
    final query = selectOnly(atlasMilestones)
      ..addColumns([maxExpr])
      ..where(
        atlasMilestones.goalId.equals(goalId) &
            atlasMilestones.deletedAtUtc.isNull(),
      );
    final row = await query.getSingle();
    final currentMax = row.read(maxExpr);
    return currentMax == null ? 0 : currentMax + 1;
  }

  // ---------------------------------------------------------------------------
  // Life Eras / Chapters
  // ---------------------------------------------------------------------------

  Stream<List<AtlasEra>> watchEras() {
    final query = select(atlasEras)
      ..where((t) => t.deletedAtUtc.isNull())
      ..orderBy([
        (t) => OrderingTerm.asc(
              const CustomExpression<int>(
                "CASE WHEN end_date IS NULL OR end_date = '' THEN 0 ELSE 1 END",
              ),
            ),
        (t) => OrderingTerm.desc(t.startDate),
        (t) => OrderingTerm.asc(t.title),
      ]);
    return query.watch();
  }

  Stream<AtlasEra?> watchEraById(String id) {
    final query = select(atlasEras)
      ..where((t) => t.id.equals(id) & t.deletedAtUtc.isNull());
    return query.watchSingleOrNull();
  }

  Future<AtlasEra?> getEraById(String id) {
    final query = select(atlasEras)
      ..where((t) => t.id.equals(id) & t.deletedAtUtc.isNull());
    return query.getSingleOrNull();
  }

  Future<List<AtlasEra>> getErasByRegion(String regionId) {
    final query = select(atlasEras)
      ..where((t) => t.regionId.equals(regionId) & t.deletedAtUtc.isNull());
    return query.get();
  }

  Future<void> upsertEra(AtlasErasCompanion entry) {
    return into(atlasEras).insertOnConflictUpdate(entry);
  }

  Future<int> updateEraFields(String id, AtlasErasCompanion entry) {
    return (update(atlasEras)..where((t) => t.id.equals(id))).write(entry);
  }

  // ---------------------------------------------------------------------------
  // Metric & Schema Support
  // ---------------------------------------------------------------------------

  Stream<List<LogSchema>> watchActiveLogSchemas() {
    final query = select(logSchemas)
      ..where((t) => t.deletedAtUtc.isNull() & t.archivedAtUtc.isNull())
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return query.watch();
  }

  Stream<List<LogSchemaVersion>> watchAllLogSchemaVersions() {
    return select(logSchemaVersions).watch();
  }

  Stream<List<LogNode>> watchActiveLogNodes() {
    final query = select(logNodes)..where((t) => t.deletedAtUtc.isNull());
    return query.watch();
  }

  Stream<List<EntityLink>> watchActiveGoalEntityLinks() {
    final query = select(entityLinks)
      ..where(
        (t) =>
            t.deletedAtUtc.isNull() &
            t.targetType.isIn(const <String>['goal', 'milestone']),
      );
    return query.watch();
  }

  Future<List<EntityLink>> getActiveEntityLinksForTargets({
    required String targetType,
    required List<String> targetIds,
  }) {
    if (targetIds.isEmpty) {
      return Future<List<EntityLink>>.value(const <EntityLink>[]);
    }
    final query = select(entityLinks)
      ..where(
        (t) =>
            t.deletedAtUtc.isNull() &
            t.targetType.equals(targetType) &
            t.targetId.isIn(targetIds),
      );
    return query.get();
  }

  Future<int> updateEntityLinkFields(String id, EntityLinksCompanion entry) {
    return (update(entityLinks)..where((t) => t.id.equals(id))).write(entry);
  }

  // ---------------------------------------------------------------------------
  // Reverse Chronological Goal Activity Timeline
  // ---------------------------------------------------------------------------

  Stream<List<GoalActivityItem>> watchGoalActivityTimeline(String goalId) {
    const sql = '''
SELECT
  l.id AS link_id,
  l.source_type AS source_type,
  l.source_id AS source_id,
  l.link_kind AS link_kind,
  CASE WHEN l.target_type = 'goal' THEN 0 ELSE 1 END AS link_priority,
  m.title AS via_milestone_title,
  COALESCE(
    CASE WHEN l.source_type = 'journal_day' THEN j.logical_date END,
    CASE WHEN l.source_type = 'log_node' THEN n.logical_date END,
    CASE WHEN l.source_type = 'task' THEN COALESCE(t.scheduled_date, t.due_date, t.last_completed_date, '') END,
    ''
  ) AS logical_date,
  COALESCE(
    CASE WHEN l.source_type = 'journal_day' THEN j.updated_at_utc END,
    CASE WHEN l.source_type = 'log_node' THEN n.occurred_at_utc END,
    CASE WHEN l.source_type = 'task' THEN COALESCE(t.completed_at_utc, t.created_at_utc) END,
    l.created_at_utc
  ) AS sort_timestamp_utc,
  CASE
    WHEN l.source_type = 'journal_day' THEN 'Journal Entry'
    WHEN l.source_type = 'log_node' THEN COALESCE(NULLIF(TRIM(n.title), ''), s.name, 'Log Entry')
    WHEN l.source_type = 'task' THEN t.title
    ELSE l.source_id
  END AS item_title,
  CASE
    WHEN l.source_type = 'journal_day' THEN
      CASE WHEN j.encrypted_payload IS NOT NULL THEN '' ELSE j.body_md END
    WHEN l.source_type = 'log_node' THEN
      CASE WHEN n.encrypted_payload IS NOT NULL THEN '' ELSE COALESCE(n.notes_md, '') END
    WHEN l.source_type = 'task' THEN COALESCE(t.notes_md, '')
    ELSE ''
  END AS item_preview,
  CASE
    WHEN l.source_type = 'journal_day' THEN NULL
    WHEN l.source_type = 'log_node' THEN COALESCE(s.name, n.node_kind)
    WHEN l.source_type = 'task' THEN t.status
    ELSE NULL
  END AS item_subtitle,
  CASE
    WHEN l.source_type = 'journal_day' THEN j.is_private
    WHEN l.source_type = 'log_node' THEN n.is_private
    WHEN l.source_type = 'task' THEN t.is_private
    ELSE 0
  END AS is_private,
  CASE
    WHEN l.source_type = 'journal_day' THEN CASE WHEN j.encrypted_payload IS NOT NULL THEN 1 ELSE 0 END
    WHEN l.source_type = 'log_node' THEN CASE WHEN n.encrypted_payload IS NOT NULL THEN 1 ELSE 0 END
    ELSE 0
  END AS is_encrypted
FROM entity_links l
LEFT JOIN atlas_milestones m
  ON l.target_type = 'milestone'
 AND l.target_id = m.id
 AND m.deleted_at_utc IS NULL
LEFT JOIN journal_days j
  ON l.source_type = 'journal_day'
 AND l.source_id = j.logical_date
 AND j.deleted_at_utc IS NULL
LEFT JOIN log_nodes n
  ON l.source_type = 'log_node'
 AND l.source_id = n.id
 AND n.deleted_at_utc IS NULL
LEFT JOIN log_schemas s
  ON n.schema_id = s.id
LEFT JOIN tasks t
  ON l.source_type = 'task'
 AND l.source_id = t.id
 AND t.deleted_at_utc IS NULL
WHERE l.deleted_at_utc IS NULL
  AND (
    (l.target_type = 'goal' AND l.target_id = ?)
    OR (
      l.target_type = 'milestone'
      AND m.goal_id = ?
    )
  )
  AND (
    (l.source_type = 'journal_day' AND j.logical_date IS NOT NULL)
    OR (l.source_type = 'log_node' AND n.id IS NOT NULL)
    OR (l.source_type = 'task' AND t.id IS NOT NULL)
  )
''';

    return customSelect(
      sql,
      variables: [
        Variable.withString(goalId),
        Variable.withString(goalId),
      ],
      readsFrom: {
        entityLinks,
        atlasMilestones,
        journalDays,
        logNodes,
        logSchemas,
        tasks,
      },
    ).watch().map((rows) {
      final bySource = <String, ({int priority, GoalActivityItem item})>{};

      for (final row in rows) {
        final sourceType = row.read<String>('source_type');
        final sourceId = row.read<String>('source_id');
        final priority = row.read<int>('link_priority');
        final rawDate = row.read<String>('logical_date');
        final sortTs = row.read<int>('sort_timestamp_utc');
        final logicalDate = rawDate.isNotEmpty
            ? rawDate
            : LogicalDate.fromDateTime(
                DateTime.fromMillisecondsSinceEpoch(sortTs),
              ).toIsoString();
        final isEncrypted = row.read<int>('is_encrypted') != 0;
        final rawPreview = row.read<String>('item_preview').trim();
        final preview = isEncrypted
            ? 'Encrypted private entry'
            : _condensePreview(rawPreview);
        final item = GoalActivityItem(
          id: row.read<String>('link_id'),
          sourceType: sourceType,
          sourceId: sourceId,
          linkKind: row.read<String>('link_kind'),
          logicalDate: logicalDate,
          sortTimestampUtc: sortTs,
          title: row.read<String>('item_title'),
          preview: preview,
          subtitle: row.readNullable<String>('item_subtitle'),
          viaMilestoneTitle: row.readNullable<String>('via_milestone_title'),
          isPrivate: row.read<int>('is_private') != 0,
          isEncrypted: isEncrypted,
        );

        final dedupKey = '$sourceType:$sourceId';
        final existing = bySource[dedupKey];
        if (existing == null || priority < existing.priority) {
          bySource[dedupKey] = (priority: priority, item: item);
        } else if (existing.item.viaMilestoneTitle == null &&
            item.viaMilestoneTitle != null &&
            priority == existing.priority) {
          bySource[dedupKey] = (priority: priority, item: item);
        }
      }

      final items = bySource.values.map((entry) => entry.item).toList();
      items.sort((a, b) {
        final dateCmp = b.logicalDate.compareTo(a.logicalDate);
        if (dateCmp != 0) {
          return dateCmp;
        }
        final tsCmp = b.sortTimestampUtc.compareTo(a.sortTimestampUtc);
        if (tsCmp != 0) {
          return tsCmp;
        }
        return b.id.compareTo(a.id);
      });
      return items;
    });
  }

  // ---------------------------------------------------------------------------
  // Overview Goal Touch Signals (Drift Indicators)
  // ---------------------------------------------------------------------------

  Stream<List<GoalTouchSignal>> watchAllGoalTouchSignals() {
    const sql = '''
SELECT
  CASE WHEN l.target_type = 'goal' THEN l.target_id ELSE m.goal_id END AS goal_id,
  j.logical_date AS logical_date,
  NULL AS fallback_ms
FROM entity_links l
LEFT JOIN atlas_milestones m
  ON l.target_type = 'milestone'
 AND l.target_id = m.id
 AND m.deleted_at_utc IS NULL
JOIN journal_days j
  ON l.source_type = 'journal_day'
 AND l.source_id = j.logical_date
 AND j.deleted_at_utc IS NULL
WHERE l.deleted_at_utc IS NULL
  AND (l.target_type = 'goal' OR (l.target_type = 'milestone' AND m.goal_id IS NOT NULL))

UNION ALL

SELECT
  CASE WHEN l.target_type = 'goal' THEN l.target_id ELSE m.goal_id END AS goal_id,
  n.logical_date AS logical_date,
  n.occurred_at_utc AS fallback_ms
FROM entity_links l
LEFT JOIN atlas_milestones m
  ON l.target_type = 'milestone'
 AND l.target_id = m.id
 AND m.deleted_at_utc IS NULL
JOIN log_nodes n
  ON l.source_type = 'log_node'
 AND l.source_id = n.id
 AND n.deleted_at_utc IS NULL
 AND n.status != 'canceled'
WHERE l.deleted_at_utc IS NULL
  AND (l.target_type = 'goal' OR (l.target_type = 'milestone' AND m.goal_id IS NOT NULL))

UNION ALL

SELECT
  CASE WHEN l.target_type = 'goal' THEN l.target_id ELSE m.goal_id END AS goal_id,
  CASE WHEN t.completed_at_utc IS NOT NULL THEN '' ELSE COALESCE(t.scheduled_date, t.due_date, t.last_completed_date, '') END AS logical_date,
  t.completed_at_utc AS fallback_ms
FROM entity_links l
LEFT JOIN atlas_milestones m
  ON l.target_type = 'milestone'
 AND l.target_id = m.id
 AND m.deleted_at_utc IS NULL
JOIN tasks t
  ON l.source_type = 'task'
 AND l.source_id = t.id
 AND t.deleted_at_utc IS NULL
 AND t.status = 'done'
WHERE l.deleted_at_utc IS NULL
  AND (l.target_type = 'goal' OR (l.target_type = 'milestone' AND m.goal_id IS NOT NULL))

UNION ALL

SELECT
  m.goal_id AS goal_id,
  '' AS logical_date,
  m.completed_at_utc AS fallback_ms
FROM atlas_milestones m
WHERE m.deleted_at_utc IS NULL
  AND m.completed_at_utc IS NOT NULL
''';

    return customSelect(
      sql,
      readsFrom: {
        entityLinks,
        atlasMilestones,
        journalDays,
        logNodes,
        tasks,
      },
    ).watch().map((rows) {
      final signals = <GoalTouchSignal>[];
      for (final row in rows) {
        final goalId = row.read<String>('goal_id');
        final rawDate = row.read<String>('logical_date');
        final fallbackMs = row.readNullable<int>('fallback_ms');
        String resolvedDate = rawDate;
        if (resolvedDate.isEmpty && fallbackMs != null) {
          resolvedDate = LogicalDate.fromDateTime(
            DateTime.fromMillisecondsSinceEpoch(fallbackMs),
          ).toIsoString();
        }
        if (resolvedDate.isNotEmpty) {
          signals.add(
            GoalTouchSignal(
              goalId: goalId,
              logicalDate: resolvedDate,
            ),
          );
        }
      }
      return signals;
    });
  }

  static String _condensePreview(String text) {
    if (text.isEmpty) {
      return '';
    }
    final plain = JournalMentionParser.toPlainDisplayText(text);
    final collapsed = plain.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (collapsed.length <= 160) {
      return collapsed;
    }
    return '${collapsed.substring(0, 157)}…';
  }
}
