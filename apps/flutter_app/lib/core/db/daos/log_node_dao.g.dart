// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'log_node_dao.dart';

// ignore_for_file: type=lint
mixin _$LogNodeDaoMixin on DatabaseAccessor<AppDatabase> {
  $LogSchemasTable get logSchemas => attachedDatabase.logSchemas;
  $LogSchemaVersionsTable get logSchemaVersions =>
      attachedDatabase.logSchemaVersions;
  $LogNodesTable get logNodes => attachedDatabase.logNodes;
  $EntityLinksTable get entityLinks => attachedDatabase.entityLinks;
  $AtlasRegionsTable get atlasRegions => attachedDatabase.atlasRegions;
  $AtlasGoalsTable get atlasGoals => attachedDatabase.atlasGoals;
  $AtlasMilestonesTable get atlasMilestones => attachedDatabase.atlasMilestones;
  LogNodeDaoManager get managers => LogNodeDaoManager(this);
}

class LogNodeDaoManager {
  final _$LogNodeDaoMixin _db;
  LogNodeDaoManager(this._db);
  $$LogSchemasTableTableManager get logSchemas =>
      $$LogSchemasTableTableManager(_db.attachedDatabase, _db.logSchemas);
  $$LogSchemaVersionsTableTableManager get logSchemaVersions =>
      $$LogSchemaVersionsTableTableManager(
        _db.attachedDatabase,
        _db.logSchemaVersions,
      );
  $$LogNodesTableTableManager get logNodes =>
      $$LogNodesTableTableManager(_db.attachedDatabase, _db.logNodes);
  $$EntityLinksTableTableManager get entityLinks =>
      $$EntityLinksTableTableManager(_db.attachedDatabase, _db.entityLinks);
  $$AtlasRegionsTableTableManager get atlasRegions =>
      $$AtlasRegionsTableTableManager(_db.attachedDatabase, _db.atlasRegions);
  $$AtlasGoalsTableTableManager get atlasGoals =>
      $$AtlasGoalsTableTableManager(_db.attachedDatabase, _db.atlasGoals);
  $$AtlasMilestonesTableTableManager get atlasMilestones =>
      $$AtlasMilestonesTableTableManager(
        _db.attachedDatabase,
        _db.atlasMilestones,
      );
}
