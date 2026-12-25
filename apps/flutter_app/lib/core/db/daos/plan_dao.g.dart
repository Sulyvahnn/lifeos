// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan_dao.dart';

// ignore_for_file: type=lint
mixin _$PlanDaoMixin on DatabaseAccessor<AppDatabase> {
  $TasksTable get tasks => attachedDatabase.tasks;
  $NotificationStatesTable get notificationStates =>
      attachedDatabase.notificationStates;
  $EntityLinksTable get entityLinks => attachedDatabase.entityLinks;
  $LogSchemasTable get logSchemas => attachedDatabase.logSchemas;
  $LogNodesTable get logNodes => attachedDatabase.logNodes;
  $AtlasRegionsTable get atlasRegions => attachedDatabase.atlasRegions;
  $AtlasGoalsTable get atlasGoals => attachedDatabase.atlasGoals;
  $AtlasMilestonesTable get atlasMilestones => attachedDatabase.atlasMilestones;
  PlanDaoManager get managers => PlanDaoManager(this);
}

class PlanDaoManager {
  final _$PlanDaoMixin _db;
  PlanDaoManager(this._db);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db.attachedDatabase, _db.tasks);
  $$NotificationStatesTableTableManager get notificationStates =>
      $$NotificationStatesTableTableManager(
        _db.attachedDatabase,
        _db.notificationStates,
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
}
