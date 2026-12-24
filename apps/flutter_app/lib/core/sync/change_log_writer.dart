import 'dart:convert';

import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../db/daos/change_log_dao.dart';
import 'hlc.dart';
import 'uuid_v7.dart';

/// Appends structured field-level upsert/delete entries to the local
/// `change_log` table stamped with monotonic UUIDv7 IDs and HLC timestamps.
class ChangeLogWriter {
  ChangeLogWriter({
    required this._dao,
    required this._clock,
    required this._uuidV7,
    this.defaultSource = 'flutter-android',
  });

  final ChangeLogDao _dao;
  final HlcClock _clock;
  final UuidV7 _uuidV7;
  final String defaultSource;

  Future<HlcTimestamp> recordUpsert({
    required String entityType,
    required String entityId,
    required Map<String, Object?> fieldDeltas,
    Map<String, Object?>? previousSnapshot,
    String? batchId,
    String? source,
  }) async {
    final hlc = _clock.tick();
    await _dao.appendEntry(
      ChangeLogEntriesCompanion.insert(
        changeId: _uuidV7.generate(),
        batchId: Value<String?>(batchId),
        entityType: entityType,
        entityId: entityId,
        op: 'upsert',
        fieldDeltasJson: jsonEncode(fieldDeltas),
        previousSnapshotJson: Value<String?>(
          previousSnapshot == null ? null : jsonEncode(previousSnapshot),
        ),
        hlc: hlc.serialize(),
        deviceId: _clock.nodeId,
        source: source ?? defaultSource,
      ),
    );
    return hlc;
  }

  Future<HlcTimestamp> recordDelete({
    required String entityType,
    required String entityId,
    Map<String, Object?>? previousSnapshot,
    String? batchId,
    String? source,
  }) async {
    final hlc = _clock.tick();
    await _dao.appendEntry(
      ChangeLogEntriesCompanion.insert(
        changeId: _uuidV7.generate(),
        batchId: Value<String?>(batchId),
        entityType: entityType,
        entityId: entityId,
        op: 'delete',
        fieldDeltasJson: jsonEncode(const <String, Object?>{}),
        previousSnapshotJson: Value<String?>(
          previousSnapshot == null ? null : jsonEncode(previousSnapshot),
        ),
        hlc: hlc.serialize(),
        deviceId: _clock.nodeId,
        source: source ?? defaultSource,
      ),
    );
    return hlc;
  }
}
