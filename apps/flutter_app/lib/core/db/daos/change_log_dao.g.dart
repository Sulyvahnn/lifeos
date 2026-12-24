// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_log_dao.dart';

// ignore_for_file: type=lint
mixin _$ChangeLogDaoMixin on DatabaseAccessor<AppDatabase> {
  $ChangeLogEntriesTable get changeLogEntries =>
      attachedDatabase.changeLogEntries;
  ChangeLogDaoManager get managers => ChangeLogDaoManager(this);
}

class ChangeLogDaoManager {
  final _$ChangeLogDaoMixin _db;
  ChangeLogDaoManager(this._db);
  $$ChangeLogEntriesTableTableManager get changeLogEntries =>
      $$ChangeLogEntriesTableTableManager(
        _db.attachedDatabase,
        _db.changeLogEntries,
      );
}
