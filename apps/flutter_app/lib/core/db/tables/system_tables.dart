import 'package:drift/drift.dart';

@DataClassName('EntityLink')
@TableIndex(
  name: 'idx_entity_links_source',
  columns: {#sourceType, #sourceId},
)
@TableIndex(
  name: 'idx_entity_links_target',
  columns: {#targetType, #targetId},
)
class EntityLinks extends Table {
  @override
  String get tableName => 'entity_links';

  TextColumn get id => text()();
  TextColumn get sourceType => text().named('source_type')();
  TextColumn get sourceId => text().named('source_id')();
  TextColumn get targetType => text().named('target_type')();
  TextColumn get targetId => text().named('target_id')();
  TextColumn get linkKind => text().named('link_kind').withDefault(const Constant('manual'))();
  IntColumn get createdAtUtc => integer().named('created_at_utc')();
  TextColumn get updatedHlc => text().named('updated_hlc')();
  IntColumn get deletedAtUtc => integer().named('deleted_at_utc').nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ChangeLogEntry')
@TableIndex(name: 'idx_change_log_synced_seq', columns: {#syncedAtUtc, #seq})
@TableIndex(
  name: 'idx_change_log_entity',
  columns: {#entityType, #entityId},
)
class ChangeLogEntries extends Table {
  @override
  String get tableName => 'change_log';

  IntColumn get seq => integer().autoIncrement()();
  TextColumn get changeId => text().named('change_id').unique()();
  TextColumn get batchId => text().named('batch_id').nullable()();
  TextColumn get entityType => text().named('entity_type')();
  TextColumn get entityId => text().named('entity_id')();
  TextColumn get op => text()();
  TextColumn get fieldDeltasJson => text().named('field_deltas_json')();
  TextColumn get previousSnapshotJson =>
      text().named('previous_snapshot_json').nullable()();
  TextColumn get hlc => text()();
  TextColumn get deviceId => text().named('device_id')();
  TextColumn get source => text()();
  IntColumn get syncedAtUtc => integer().named('synced_at_utc').nullable()();
}

@DataClassName('McpStagedProposal')
class McpStagedProposals extends Table {
  @override
  String get tableName => 'mcp_staged_proposals';

  TextColumn get id => text()();
  TextColumn get batchId => text().named('batch_id')();
  TextColumn get actionType => text().named('action_type')();
  TextColumn get entityType => text().named('entity_type')();
  TextColumn get entityId => text().named('entity_id').nullable()();
  TextColumn get proposedPayloadJson => text().named('proposed_payload_json')();
  TextColumn get diffSummary => text().named('diff_summary')();
  TextColumn get aiRationale => text().named('ai_rationale').withDefault(const Constant(''))();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  IntColumn get createdAtUtc => integer().named('created_at_utc')();
  IntColumn get resolvedAtUtc => integer().named('resolved_at_utc').nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('NotificationStateRow')
@TableIndex(
  name: 'idx_notification_state_status_fire',
  columns: {#status, #fireAtUtc},
)
class NotificationStates extends Table {
  @override
  String get tableName => 'notification_state';

  TextColumn get id => text()();
  TextColumn get entityType => text().named('entity_type')();
  TextColumn get entityId => text().named('entity_id')();
  TextColumn get occurrenceKey => text().named('occurrence_key')();
  IntColumn get fireAtUtc => integer().named('fire_at_utc')();
  TextColumn get status => text().withDefault(const Constant('scheduled'))();
  IntColumn get snoozedUntilUtc => integer().named('snoozed_until_utc').nullable()();
  TextColumn get updatedHlc => text().named('updated_hlc')();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('SavedView')
class SavedViews extends Table {
  @override
  String get tableName => 'saved_views';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get viewKind => text().named('view_kind')();
  TextColumn get configJson => text().named('config_json')();
  IntColumn get sortOrder => integer().named('sort_order').withDefault(const Constant(0))();
  TextColumn get updatedHlc => text().named('updated_hlc')();
  IntColumn get deletedAtUtc => integer().named('deleted_at_utc').nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('AppPreference')
class AppPreferences extends Table {
  @override
  String get tableName => 'app_preferences';

  TextColumn get key => text()();
  TextColumn get value => text()();
  IntColumn get updatedAtUtc => integer().named('updated_at_utc')();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
