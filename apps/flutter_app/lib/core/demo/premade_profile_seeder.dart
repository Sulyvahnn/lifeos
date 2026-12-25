import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../sync/hlc.dart';
import '../time/logical_date.dart';
import 'owen_mercer_modules.dart';
import 'premade_profile_manifest.dart';
import 'premade_profile_module.dart';

/// Orchestrates extensible "Basic Profile Fill" and safe, selective
/// "Clear Premade Profile" operations.
///
/// ## Adding Future Feature Content
/// 1. Implement a new [PremadeProfileModule] (or expand an existing one in
///    `owen_mercer_modules.dart`).
/// 2. Register it in [defaultModules].
/// 3. Increment [kCurrentPremadeProfileVersion] so existing Settings UIs offer
///    "Update Premade Profile".
class PremadeProfileSeeder {
  PremadeProfileSeeder({
    required this._db,
    required this._clock,
    int Function()? nowMs,
    int Function()? rolloverHour,
    List<PremadeProfileModule>? modules,
    this.source = 'flutter-demo',
  })  : _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch),
        _rolloverHour = rolloverHour ?? (() => 0),
        modules = modules ?? defaultModules;

  /// Ordered contributor registry executed on fill/update.
  static final List<PremadeProfileModule> defaultModules =
      <PremadeProfileModule>[
    ProfilePrefsDemoModule(),
    AtlasDemoModule(),
    AtlasActivityDemoModule(),
    LogNodeEngineDemoModule(),
    SparseJournalDemoModule(),
    PlanModuleDemoModule(),
    DataCentreDemoModule(),
  ];

  final AppDatabase _db;
  final HlcClock _clock;
  final int Function() _nowMs;
  final int Function() _rolloverHour;
  final List<PremadeProfileModule> modules;
  final String source;

  Future<PremadeProfileStatus> getStatus() async {
    final raw = await _db.preferencesDao.getValue(kPrefPremadeProfileManifest);
    final manifest = PremadeProfileManifest.tryParseJson(raw);
    if (manifest == null) {
      return const PremadeProfileStatus(
        isLoaded: false,
        latestVersion: kCurrentPremadeProfileVersion,
      );
    }
    return PremadeProfileStatus(
      isLoaded: true,
      installedVersion: manifest.version,
      latestVersion: kCurrentPremadeProfileVersion,
      totalEntities: manifest.totalEntities,
    );
  }

  /// Populates or refreshes every registered [PremadeProfileModule] inside a
  /// single transaction, saving the merged [PremadeProfileManifest].
  Future<PremadeProfileStatus> fillOrUpdate() async {
    final nowMs = _nowMs();
    final today = LogicalDate.fromDateTime(
      DateTime.fromMillisecondsSinceEpoch(nowMs),
      rolloverHour: _rolloverHour(),
    );
    final hlc = _clock.tick().serialize();

    return _db.transaction(() async {
      final rawPrev =
          await _db.preferencesDao.getValue(kPrefPremadeProfileManifest);
      final previous = PremadeProfileManifest.tryParseJson(rawPrev);

      final ctx = PremadeSeedContext(
        db: _db,
        today: today,
        nowMs: nowMs,
        hlc: hlc,
        source: source,
        previousManifest: previous,
      );

      for (final module in modules) {
        await module.seed(ctx);
      }

      final newEntityMap = ctx.buildEntityMap();
      if (previous != null) {
        final staleByBucket = <String, Set<String>>{};
        for (final bucket in previous.entityIds.keys) {
          final currentIds = (newEntityMap[bucket] ?? const <String>[]).toSet();
          final staleIds = previous.idsFor(bucket).difference(currentIds);
          if (staleIds.isNotEmpty) {
            staleByBucket[bucket] = staleIds;
          }
        }
        if (staleByBucket.isNotEmpty) {
          await _deleteTrackedSubset(staleByBucket);
        }
      }

      final manifest = PremadeProfileManifest(
        version: kCurrentPremadeProfileVersion,
        personaId: kPremadePersonaId,
        seededAtUtc: nowMs,
        entityIds: newEntityMap,
      );
      await _db.preferencesDao.setValue(
        kPrefPremadeProfileManifest,
        manifest.toJsonString(),
        nowMs: nowMs,
      );

      return PremadeProfileStatus(
        isLoaded: true,
        installedVersion: manifest.version,
        latestVersion: kCurrentPremadeProfileVersion,
        totalEntities: manifest.totalEntities,
      );
    });
  }

  /// Removes only premade entities tracked in [PremadeProfileManifest] in
  /// strict reverse foreign-key order while preserving any user-created data,
  /// custom goals added inside premade regions, and pre-existing schemas.
  Future<ClearPremadeResult> clear() async {
    return _db.transaction(() async {
      final raw =
          await _db.preferencesDao.getValue(kPrefPremadeProfileManifest);
      final manifest = PremadeProfileManifest.tryParseJson(raw);
      if (manifest == null) {
        return const ClearPremadeResult(
          removedEntities: 0,
          preservedRegions: 0,
          preservedSchemas: 0,
        );
      }

      final idsByBucket = <String, Set<String>>{
        for (final bucket in manifest.entityIds.keys)
          bucket: manifest.idsFor(bucket),
      };
      final result = await _deleteTrackedSubset(idsByBucket);
      await _db.preferencesDao.deleteValue(kPrefPremadeProfileManifest);
      return result;
    });
  }

  Future<ClearPremadeResult> _deleteTrackedSubset(
    Map<String, Set<String>> idsByBucket,
  ) async {
    var removed = 0;
    var preservedRegions = 0;
    var preservedSchemas = 0;

    Set<String> idsFor(String bucket) => idsByBucket[bucket] ?? const <String>{};

    final linkIds = idsFor(PremadeBuckets.entityLinks);
    final savedViewIds = idsFor(PremadeBuckets.savedViews);
    final notificationIds = idsFor(PremadeBuckets.notificationStates);
    final journalDates = idsFor(PremadeBuckets.journalDays);
    final taskIds = idsFor(PremadeBuckets.tasks);
    final logNodeIds = idsFor(PremadeBuckets.logNodes);
    final schemaIds = idsFor(PremadeBuckets.logSchemas);
    final milestoneIds = idsFor(PremadeBuckets.atlasMilestones);
    final goalIds = idsFor(PremadeBuckets.atlasGoals);
    final eraIds = idsFor(PremadeBuckets.atlasEras);
    final regionIds = idsFor(PremadeBuckets.atlasRegions);
    final prefKeys = idsFor(PremadeBuckets.preferences);

    // -1. saved_views.
    if (savedViewIds.isNotEmpty) {
      removed += await (_db.delete(_db.savedViews)
            ..where((t) => t.id.isIn(savedViewIds)))
          .go();
    }

    // 0. notification_state (tracked + any reminders referencing premade tasks/appointments).
    if (notificationIds.isNotEmpty) {
      removed += await (_db.delete(_db.notificationStates)
            ..where((t) => t.id.isIn(notificationIds)))
          .go();
    }
    if (taskIds.isNotEmpty) {
      await (_db.delete(_db.notificationStates)
            ..where(
              (t) => t.entityType.equals('task') & t.entityId.isIn(taskIds),
            ))
          .go();
    }
    if (logNodeIds.isNotEmpty) {
      await (_db.delete(_db.notificationStates)
            ..where(
              (t) =>
                  t.entityType.equals('log_node') &
                  t.entityId.isIn(logNodeIds),
            ))
          .go();
    }

    // 1. entity_links (tracked links + any links pointing to premade targets).
    if (linkIds.isNotEmpty) {
      removed += await (_db.delete(_db.entityLinks)
            ..where((t) => t.id.isIn(linkIds)))
          .go();
    }
    if (goalIds.isNotEmpty) {
      await (_db.delete(_db.entityLinks)
            ..where(
              (t) => t.targetType.equals('goal') & t.targetId.isIn(goalIds),
            ))
          .go();
    }
    if (milestoneIds.isNotEmpty) {
      await (_db.delete(_db.entityLinks)
            ..where(
              (t) =>
                  t.targetType.equals('milestone') &
                  t.targetId.isIn(milestoneIds),
            ))
          .go();
    }
    if (regionIds.isNotEmpty) {
      await (_db.delete(_db.entityLinks)
            ..where(
              (t) =>
                  t.targetType.equals('region') & t.targetId.isIn(regionIds),
            ))
          .go();
    }
    if (eraIds.isNotEmpty) {
      await (_db.delete(_db.entityLinks)
            ..where(
              (t) => t.targetType.equals('era') & t.targetId.isIn(eraIds),
            ))
          .go();
    }

    // 2. journal_conflicts & journal_days.
    if (journalDates.isNotEmpty) {
      await (_db.delete(_db.journalConflicts)
            ..where((t) => t.logicalDate.isIn(journalDates)))
          .go();
      removed += await (_db.delete(_db.journalDays)
            ..where((t) => t.logicalDate.isIn(journalDates)))
          .go();
    }

    // 3. tasks.
    if (taskIds.isNotEmpty) {
      removed += await (_db.delete(_db.tasks)
            ..where((t) => t.id.isIn(taskIds)))
          .go();
    }

    // 4. log_nodes.
    if (logNodeIds.isNotEmpty) {
      removed += await (_db.delete(_db.logNodes)
            ..where((t) => t.id.isIn(logNodeIds)))
          .go();
    }

    // 5. log_schema_versions & log_schemas (preserve if user logs reference them).
    for (final schemaId in schemaIds) {
      final remaining = await (_db.select(_db.logNodes)
            ..where((t) => t.schemaId.equals(schemaId)))
          .get();
      if (remaining.isNotEmpty) {
        preservedSchemas += 1;
        continue;
      }
      await (_db.delete(_db.logSchemaVersions)
            ..where((t) => t.schemaId.equals(schemaId)))
          .go();
      removed += await (_db.delete(_db.logSchemas)
            ..where((t) => t.id.equals(schemaId)))
          .go();
    }

    // 6. atlas_milestones (belonging to premade goals + tracked IDs).
    if (goalIds.isNotEmpty) {
      final childMilestones = await (_db.select(_db.atlasMilestones)
            ..where((t) => t.goalId.isIn(goalIds)))
          .get();
      final childIds = childMilestones.map((m) => m.id).toSet();
      if (childIds.isNotEmpty) {
        await (_db.delete(_db.entityLinks)
              ..where(
                (t) =>
                    t.targetType.equals('milestone') &
                    t.targetId.isIn(childIds),
              ))
            .go();
      }
      removed += await (_db.delete(_db.atlasMilestones)
            ..where((t) => t.goalId.isIn(goalIds)))
          .go();
    }
    if (milestoneIds.isNotEmpty) {
      removed += await (_db.delete(_db.atlasMilestones)
            ..where((t) => t.id.isIn(milestoneIds)))
          .go();
    }

    // 7. atlas_goals.
    if (goalIds.isNotEmpty) {
      removed += await (_db.delete(_db.atlasGoals)
            ..where((t) => t.id.isIn(goalIds)))
          .go();
    }

    // 8. atlas_eras & unlink non-premade eras referencing premade regions.
    if (eraIds.isNotEmpty) {
      removed += await (_db.delete(_db.atlasEras)
            ..where((t) => t.id.isIn(eraIds)))
          .go();
    }
    if (regionIds.isNotEmpty) {
      await (_db.update(_db.atlasEras)
            ..where((t) => t.regionId.isIn(regionIds)))
          .write(const AtlasErasCompanion(regionId: Value<String?>(null)));
    }

    // 9. atlas_regions (preserve if non-premade user goals remain inside).
    for (final regionId in regionIds) {
      final remainingGoals = await (_db.select(_db.atlasGoals)
            ..where((t) => t.regionId.equals(regionId)))
          .get();
      if (remainingGoals.isNotEmpty) {
        preservedRegions += 1;
        continue;
      }
      removed += await (_db.delete(_db.atlasRegions)
            ..where((t) => t.id.equals(regionId)))
          .go();
    }

    // 10. Tracked preferences.
    for (final key in prefKeys) {
      await _db.preferencesDao.deleteValue(key);
      removed += 1;
    }

    return ClearPremadeResult(
      removedEntities: removed,
      preservedRegions: preservedRegions,
      preservedSchemas: preservedSchemas,
    );
  }
}
