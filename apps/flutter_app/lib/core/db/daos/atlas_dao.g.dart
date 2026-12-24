// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'atlas_dao.dart';

// ignore_for_file: type=lint
mixin _$AtlasDaoMixin on DatabaseAccessor<AppDatabase> {
  $AtlasRegionsTable get atlasRegions => attachedDatabase.atlasRegions;
  $AtlasErasTable get atlasEras => attachedDatabase.atlasEras;
  $AtlasGoalsTable get atlasGoals => attachedDatabase.atlasGoals;
  $AtlasMilestonesTable get atlasMilestones => attachedDatabase.atlasMilestones;
  $EntityLinksTable get entityLinks => attachedDatabase.entityLinks;
  $LogSchemasTable get logSchemas => attachedDatabase.logSchemas;
  $LogSchemaVersionsTable get logSchemaVersions =>
      attachedDatabase.logSchemaVersions;
  $LogNodesTable get logNodes => attachedDatabase.logNodes;
  $JournalDaysTable get journalDays => attachedDatabase.journalDays;
  $TasksTable get tasks => attachedDatabase.tasks;
  AtlasDaoManager get managers => AtlasDaoManager(this);
}

class AtlasDaoManager {
  final _$AtlasDaoMixin _db;
  AtlasDaoManager(this._db);
  $$AtlasRegionsTableTableManager get atlasRegions =>
      $$AtlasRegionsTableTableManager(_db.attachedDatabase, _db.atlasRegions);
  $$AtlasErasTableTableManager get atlasEras =>
      $$AtlasErasTableTableManager(_db.attachedDatabase, _db.atlasEras);
  $$AtlasGoalsTableTableManager get atlasGoals =>
      $$AtlasGoalsTableTableManager(_db.attachedDatabase, _db.atlasGoals);
  $$AtlasMilestonesTableTableManager get atlasMilestones =>
      $$AtlasMilestonesTableTableManager(
        _db.attachedDatabase,
        _db.atlasMilestones,
      );
  $$EntityLinksTableTableManager get entityLinks =>
      $$EntityLinksTableTableManager(_db.attachedDatabase, _db.entityLinks);
  $$LogSchemasTableTableManager get logSchemas =>
      $$LogSchemasTableTableManager(_db.attachedDatabase, _db.logSchemas);
  $$LogSchemaVersionsTableTableManager get logSchemaVersions =>
      $$LogSchemaVersionsTableTableManager(
        _db.attachedDatabase,
        _db.logSchemaVersions,
      );
  $$LogNodesTableTableManager get logNodes =>
      $$LogNodesTableTableManager(_db.attachedDatabase, _db.logNodes);
  $$JournalDaysTableTableManager get journalDays =>
      $$JournalDaysTableTableManager(_db.attachedDatabase, _db.journalDays);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db.attachedDatabase, _db.tasks);
}
