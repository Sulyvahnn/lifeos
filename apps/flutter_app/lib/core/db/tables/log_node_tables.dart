import 'package:drift/drift.dart';

@DataClassName('LogSchema')
class LogSchemas extends Table {
  @override
  String get tableName => 'log_schemas';

  TextColumn get id => text()();
  TextColumn get slug => text().unique()();
  TextColumn get name => text()();
  TextColumn get iconKey => text().named('icon_key').withDefault(const Constant('notes'))();
  TextColumn get nodeKind => text().named('node_kind').withDefault(const Constant('log'))();
  IntColumn get currentVersion =>
      integer().named('current_version').withDefault(const Constant(1))();
  BoolColumn get pinnedQuickAdd =>
      boolean().named('pinned_quick_add').withDefault(const Constant(false))();
  IntColumn get quickAddOrder =>
      integer().named('quick_add_order').withDefault(const Constant(0))();
  BoolColumn get prefillLastValues =>
      boolean().named('prefill_last_values').withDefault(const Constant(false))();
  IntColumn get archivedAtUtc => integer().named('archived_at_utc').nullable()();
  TextColumn get source => text().withDefault(const Constant('flutter-android'))();
  TextColumn get updatedHlc => text().named('updated_hlc')();
  IntColumn get deletedAtUtc => integer().named('deleted_at_utc').nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('LogSchemaVersion')
class LogSchemaVersions extends Table {
  @override
  String get tableName => 'log_schema_versions';

  TextColumn get schemaId =>
      text().named('schema_id').references(LogSchemas, #id)();
  IntColumn get version => integer()();
  TextColumn get definitionJson => text().named('definition_json')();
  IntColumn get createdAtUtc => integer().named('created_at_utc')();
  TextColumn get updatedHlc => text().named('updated_hlc')();

  @override
  Set<Column<Object>> get primaryKey => {schemaId, version};
}

@DataClassName('LogNode')
@TableIndex(name: 'idx_log_nodes_logical_date', columns: {#logicalDate})
@TableIndex(name: 'idx_log_nodes_occurred_at_utc', columns: {#occurredAtUtc})
@TableIndex(
  name: 'idx_log_nodes_schema_date',
  columns: {#schemaId, #logicalDate},
)
class LogNodes extends Table {
  @override
  String get tableName => 'log_nodes';

  TextColumn get id => text()();
  TextColumn get schemaId =>
      text().named('schema_id').references(LogSchemas, #id)();
  IntColumn get schemaVersion => integer().named('schema_version')();
  TextColumn get nodeKind => text().named('node_kind').withDefault(const Constant('log'))();
  TextColumn get logicalDate => text().named('logical_date')();
  IntColumn get occurredAtUtc => integer().named('occurred_at_utc')();
  IntColumn get endAtUtc => integer().named('end_at_utc').nullable()();
  BoolColumn get isAllDay =>
      boolean().named('is_all_day').withDefault(const Constant(false))();
  IntColumn get timezoneOffsetMin =>
      integer().named('timezone_offset_min').withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('logged'))();
  TextColumn get title => text().nullable()();
  TextColumn get payloadJson => text().named('payload_json').withDefault(const Constant('{}'))();
  TextColumn get notesMd => text().named('notes_md').withDefault(const Constant(''))();
  TextColumn get reminderOffsetsJson =>
      text().named('reminder_offsets_json').nullable()();
  BoolColumn get isPrivate =>
      boolean().named('is_private').withDefault(const Constant(false))();
  TextColumn get encryptedPayload => text().named('encrypted_payload').nullable()();
  TextColumn get source => text().withDefault(const Constant('flutter-android'))();
  IntColumn get createdAtUtc => integer().named('created_at_utc')();
  TextColumn get updatedHlc => text().named('updated_hlc')();
  IntColumn get deletedAtUtc => integer().named('deleted_at_utc').nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
