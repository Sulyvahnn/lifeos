// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_centre_dao.dart';

// ignore_for_file: type=lint
mixin _$DataCentreDaoMixin on DatabaseAccessor<AppDatabase> {
  $SavedViewsTable get savedViews => attachedDatabase.savedViews;
  $LogSchemasTable get logSchemas => attachedDatabase.logSchemas;
  $LogNodesTable get logNodes => attachedDatabase.logNodes;
  $LogSchemaVersionsTable get logSchemaVersions =>
      attachedDatabase.logSchemaVersions;
  $AtlasRegionsTable get atlasRegions => attachedDatabase.atlasRegions;
  $AtlasErasTable get atlasEras => attachedDatabase.atlasEras;
  $AtlasGoalsTable get atlasGoals => attachedDatabase.atlasGoals;
  $AtlasMilestonesTable get atlasMilestones => attachedDatabase.atlasMilestones;
  $JournalDaysTable get journalDays => attachedDatabase.journalDays;
  $TasksTable get tasks => attachedDatabase.tasks;
  $EntityLinksTable get entityLinks => attachedDatabase.entityLinks;
  DataCentreDaoManager get managers => DataCentreDaoManager(this);
}

class DataCentreDaoManager {
  final _$DataCentreDaoMixin _db;
  DataCentreDaoManager(this._db);
  $$SavedViewsTableTableManager get savedViews =>
      $$SavedViewsTableTableManager(_db.attachedDatabase, _db.savedViews);
  $$LogSchemasTableTableManager get logSchemas =>
      $$LogSchemasTableTableManager(_db.attachedDatabase, _db.logSchemas);
  $$LogNodesTableTableManager get logNodes =>
      $$LogNodesTableTableManager(_db.attachedDatabase, _db.logNodes);
  $$LogSchemaVersionsTableTableManager get logSchemaVersions =>
      $$LogSchemaVersionsTableTableManager(
        _db.attachedDatabase,
        _db.logSchemaVersions,
      );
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
  $$JournalDaysTableTableManager get journalDays =>
      $$JournalDaysTableTableManager(_db.attachedDatabase, _db.journalDays);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db.attachedDatabase, _db.tasks);
  $$EntityLinksTableTableManager get entityLinks =>
      $$EntityLinksTableTableManager(_db.attachedDatabase, _db.entityLinks);
}
