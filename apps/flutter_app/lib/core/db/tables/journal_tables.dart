import 'package:drift/drift.dart';

@DataClassName('JournalDay')
class JournalDays extends Table {
  @override
  String get tableName => 'journal_days';

  TextColumn get logicalDate => text().named('logical_date')();
  TextColumn get bodyMd => text().named('body_md').withDefault(const Constant(''))();
  BoolColumn get isPrivate =>
      boolean().named('is_private').withDefault(const Constant(false))();
  TextColumn get encryptedPayload => text().named('encrypted_payload').nullable()();
  IntColumn get wordCount => integer().named('word_count').withDefault(const Constant(0))();
  TextColumn get source => text().withDefault(const Constant('flutter-android'))();
  IntColumn get createdAtUtc => integer().named('created_at_utc')();
  IntColumn get updatedAtUtc => integer().named('updated_at_utc')();
  TextColumn get updatedHlc => text().named('updated_hlc')();
  IntColumn get deletedAtUtc => integer().named('deleted_at_utc').nullable()();

  @override
  Set<Column<Object>> get primaryKey => {logicalDate};
}

@DataClassName('JournalConflict')
class JournalConflicts extends Table {
  @override
  String get tableName => 'journal_conflicts';

  TextColumn get id => text()();
  TextColumn get logicalDate =>
      text().named('logical_date').references(JournalDays, #logicalDate)();
  TextColumn get conflictingBodyMd => text().named('conflicting_body_md')();
  TextColumn get sourceDevice => text().named('source_device')();
  TextColumn get sourceHlc => text().named('source_hlc')();
  IntColumn get resolvedAtUtc => integer().named('resolved_at_utc').nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
