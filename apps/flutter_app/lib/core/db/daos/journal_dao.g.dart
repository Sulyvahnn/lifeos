// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal_dao.dart';

// ignore_for_file: type=lint
mixin _$JournalDaoMixin on DatabaseAccessor<AppDatabase> {
  $JournalDaysTable get journalDays => attachedDatabase.journalDays;
  $JournalConflictsTable get journalConflicts =>
      attachedDatabase.journalConflicts;
  $EntityLinksTable get entityLinks => attachedDatabase.entityLinks;
  $LogSchemasTable get logSchemas => attachedDatabase.logSchemas;
  $LogNodesTable get logNodes => attachedDatabase.logNodes;
  $AtlasRegionsTable get atlasRegions => attachedDatabase.atlasRegions;
  $AtlasGoalsTable get atlasGoals => attachedDatabase.atlasGoals;
  $AtlasMilestonesTable get atlasMilestones => attachedDatabase.atlasMilestones;
  $AtlasErasTable get atlasEras => attachedDatabase.atlasEras;
  $TasksTable get tasks => attachedDatabase.tasks;
  JournalDaoManager get managers => JournalDaoManager(this);
}

class JournalDaoManager {
  final _$JournalDaoMixin _db;
  JournalDaoManager(this._db);
  $$JournalDaysTableTableManager get journalDays =>
      $$JournalDaysTableTableManager(_db.attachedDatabase, _db.journalDays);
  $$JournalConflictsTableTableManager get journalConflicts =>
      $$JournalConflictsTableTableManager(
        _db.attachedDatabase,
        _db.journalConflicts,
      );
  $$EntityLinksTableTableManager get entityLinks =>
      $$EntityLinksTableTableManager(_db.attachedDatabase, _db.entityLinks);
  $$LogSchemasTableTableManager get logSchemas =>
      $$LogSchemasTableTableManager(_db.attachedDatabase, _db.logSchemas);
  $$LogNodesTableTableManager get logNodes =>
      $$LogNodesTableTableManager(_db.attachedDatabase, _db.logNodes);
  $$AtlasRegionsTableTableManager get atlasRegions =>
      $$AtlasRegionsTableTableManager(_db.attachedDatabase, _db.atlasRegions);
  $$AtlasGoalsTableTableManager get atlasGoals =>
      $$AtlasGoalsTableTableManager(_db.attachedDatabase, _db.atlasGoals);
  $$AtlasMilestonesTableTableManager get atlasMilestones =>
      $$AtlasMilestonesTableTableManager(
        _db.attachedDatabase,
        _db.atlasMilestones,
      );
  $$AtlasErasTableTableManager get atlasEras =>
      $$AtlasErasTableTableManager(_db.attachedDatabase, _db.atlasEras);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db.attachedDatabase, _db.tasks);
}
