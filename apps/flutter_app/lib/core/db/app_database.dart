import 'package:drift/drift.dart';

import 'connection/connection.dart';
import 'daos/atlas_dao.dart';
import 'daos/change_log_dao.dart';
import 'daos/data_centre_dao.dart';
import 'daos/journal_dao.dart';
import 'daos/log_node_dao.dart';
import 'daos/plan_dao.dart';
import 'daos/preferences_dao.dart';
import 'daos/search_dao.dart';
import 'fts_schema.dart';
import 'tables/atlas_tables.dart';
import 'tables/journal_tables.dart';
import 'tables/log_node_tables.dart';
import 'tables/system_tables.dart';
import 'tables/task_tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    AtlasRegions,
    AtlasEras,
    AtlasGoals,
    AtlasMilestones,
    JournalDays,
    JournalConflicts,
    LogSchemas,
    LogSchemaVersions,
    LogNodes,
    Tasks,
    EntityLinks,
    ChangeLogEntries,
    McpStagedProposals,
    NotificationStates,
    SavedViews,
    AppPreferences,
  ],
  daos: [
    SearchDao,
    ChangeLogDao,
    PreferencesDao,
    AtlasDao,
    LogNodeDao,
    JournalDao,
    PlanDao,
    DataCentreDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          for (final statement in ftsCreateStatements) {
            await customStatement(statement);
          }
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(tasks, tasks.taskKind);
            await m.addColumn(tasks, tasks.maintenanceIntervalDays);
            await m.addColumn(tasks, tasks.maintenanceLeadDays);
            await m.addColumn(tasks, tasks.lastCompletedDate);
            await customStatement('''
UPDATE tasks
SET task_kind = CASE
  WHEN scheduled_date IS NULL AND due_date IS NULL THEN 'anytime'
  ELSE 'dated'
END
''');
            await customStatement('''
UPDATE tasks
SET scheduled_date = due_date
WHERE task_kind = 'dated' AND scheduled_date IS NULL AND due_date IS NOT NULL
''');
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_tasks_kind_status ON tasks (task_kind, status)',
            );
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
