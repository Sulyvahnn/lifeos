import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/sync/change_log_writer.dart';
import '../../../core/sync/uuid_v7.dart';
import '../../../core/time/logical_date.dart';
import '../domain/journal_mention_parser.dart';
import '../domain/journal_models.dart';

/// Transactional repository managing sparse-on-demand `journal_days`, inline
/// `@goal` / `#milestone` `entity_links` reconciliation, offline prose
/// conflict resolution, and canonical HLC `change_log` entries.
class JournalRepository {
  JournalRepository({
    required this._db,
    required this._changeLogWriter,
    required this._uuidV7,
    int Function()? nowMs,
  }) : _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch);

  final AppDatabase _db;
  final ChangeLogWriter _changeLogWriter;
  final UuidV7 _uuidV7;
  final int Function() _nowMs;

  String get _source => _changeLogWriter.defaultSource;

  /// Saves a journal day for [logicalDate], enforcing the sparse-on-demand
  /// invariant: whitespace-only bodies never create a row, and clearing an
  /// existing row soft-deletes it along with its live links.
  Future<JournalDay?> saveJournalDay({
    required String logicalDate,
    required String bodyMd,
    bool? isPrivate,
  }) async {
    final normalizedDate = LogicalDate.parse(logicalDate).toIsoString();
    final now = _nowMs();
    final batchId = _uuidV7.generate();

    return _db.transaction(() async {
      final existing = await _db.journalDao.getJournalDay(
        normalizedDate,
        includeDeleted: true,
      );
      final isLive = existing != null && existing.deletedAtUtc == null;

      if (bodyMd.trim().isEmpty) {
        if (!isLive) {
          return null;
        }
        await _softDeleteDayInTx(
          existing: existing,
          now: now,
          batchId: batchId,
        );
        return null;
      }

      final effectivePrivate = isPrivate ?? (isLive ? existing.isPrivate : false);
      if (isLive &&
          existing.bodyMd == bodyMd &&
          existing.isPrivate == effectivePrivate) {
        return existing;
      }

      return _upsertLiveDayInTx(
        normalizedDate: normalizedDate,
        existing: existing,
        bodyMd: bodyMd,
        isPrivate: effectivePrivate,
        now: now,
        batchId: batchId,
      );
    });
  }

  /// Appends [snippetMd] to [logicalDate] separated by a blank line when the
  /// day already has prose, recording `append_delta` in `change_log`.
  Future<JournalDay?> appendSnippet({
    required String logicalDate,
    required String snippetMd,
    bool? isPrivate,
  }) async {
    final normalizedDate = LogicalDate.parse(logicalDate).toIsoString();
    final trimmedSnippet = snippetMd.trim();
    final now = _nowMs();
    final batchId = _uuidV7.generate();

    return _db.transaction(() async {
      final existing = await _db.journalDao.getJournalDay(
        normalizedDate,
        includeDeleted: true,
      );
      final isLive = existing != null && existing.deletedAtUtc == null;
      if (trimmedSnippet.isEmpty) {
        return isLive ? existing : null;
      }

      final mergedBody = isLive && existing.bodyMd.trim().isNotEmpty
          ? '${existing.bodyMd.trimRight()}\n\n$trimmedSnippet'
          : trimmedSnippet;
      final effectivePrivate =
          isPrivate ?? (isLive ? existing.isPrivate : false);

      return _upsertLiveDayInTx(
        normalizedDate: normalizedDate,
        existing: existing,
        bodyMd: mergedBody,
        isPrivate: effectivePrivate,
        now: now,
        batchId: batchId,
        appendDelta: trimmedSnippet,
      );
    });
  }

  /// Updates `is_private` on an existing live journal row. No-op for virtual
  /// days so toggling privacy never materializes an empty row.
  Future<void> setJournalPrivate({
    required String logicalDate,
    required bool isPrivate,
  }) async {
    final normalizedDate = LogicalDate.parse(logicalDate).toIsoString();
    final now = _nowMs();

    await _db.transaction(() async {
      final existing = await _db.journalDao.getJournalDay(normalizedDate);
      if (existing == null || existing.isPrivate == isPrivate) {
        return;
      }
      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'journal_day',
        entityId: normalizedDate,
        previousSnapshot: _journalSnapshot(existing),
        fieldDeltas: <String, Object?>{
          'is_private': isPrivate,
          'updated_at_utc': now,
          'source': _source,
        },
      );
      await _db.journalDao.updateJournalDayFields(
        normalizedDate,
        JournalDaysCompanion(
          isPrivate: Value<bool>(isPrivate),
          updatedAtUtc: Value<int>(now),
          source: Value<String>(_source),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
    });
  }

  /// Soft-deletes a journal day and all live `entity_links` originating from it.
  Future<void> softDeleteJournalDay(String logicalDate) async {
    final normalizedDate = LogicalDate.parse(logicalDate).toIsoString();
    final now = _nowMs();
    final batchId = _uuidV7.generate();

    await _db.transaction(() async {
      final existing = await _db.journalDao.getJournalDay(normalizedDate);
      if (existing == null) {
        return;
      }
      await _softDeleteDayInTx(
        existing: existing,
        now: now,
        batchId: batchId,
      );
    });
  }

  /// Marks an offline prose conflict resolved and applies [mergedBodyMd] to its
  /// journal day inside a single transaction.
  Future<JournalDay?> resolveConflict({
    required String conflictId,
    required String mergedBodyMd,
  }) async {
    final now = _nowMs();
    final batchId = _uuidV7.generate();

    return _db.transaction(() async {
      final conflict = await _db.journalDao.getConflictById(conflictId);
      if (conflict == null) {
        return null;
      }
      final normalizedDate =
          LogicalDate.parse(conflict.logicalDate).toIsoString();
      await _db.journalDao.markConflictResolved(conflictId, now);

      final existing = await _db.journalDao.getJournalDay(
        normalizedDate,
        includeDeleted: true,
      );
      final isLive = existing != null && existing.deletedAtUtc == null;

      if (mergedBodyMd.trim().isEmpty) {
        if (!isLive) {
          return null;
        }
        await _softDeleteDayInTx(
          existing: existing,
          now: now,
          batchId: batchId,
        );
        return null;
      }

      return _upsertLiveDayInTx(
        normalizedDate: normalizedDate,
        existing: existing,
        bodyMd: mergedBodyMd,
        isPrivate: isLive ? existing.isPrivate : false,
        now: now,
        batchId: batchId,
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Internal transactional helpers
  // ---------------------------------------------------------------------------

  Future<JournalDay> _upsertLiveDayInTx({
    required String normalizedDate,
    required JournalDay? existing,
    required String bodyMd,
    required bool isPrivate,
    required int now,
    required String batchId,
    String? appendDelta,
  }) async {
    final isLive = existing != null && existing.deletedAtUtc == null;
    final wordCount = JournalMentionParser.countWords(bodyMd);
    final createdAtUtc = isLive ? existing.createdAtUtc : now;

    final fieldDeltas = <String, Object?>{
      'logical_date': normalizedDate,
      'body_md': bodyMd,
      'is_private': isPrivate,
      'word_count': wordCount,
      'source': _source,
      'created_at_utc': createdAtUtc,
      'updated_at_utc': now,
      'deleted_at_utc': null,
      'append_delta': ?appendDelta,
    };

    final hlc = await _changeLogWriter.recordUpsert(
      entityType: 'journal_day',
      entityId: normalizedDate,
      batchId: batchId,
      previousSnapshot: isLive ? _journalSnapshot(existing) : null,
      fieldDeltas: fieldDeltas,
    );

    final serializedHlc = hlc.serialize();
    await _db.journalDao.upsertJournalDay(
      JournalDaysCompanion.insert(
        logicalDate: normalizedDate,
        bodyMd: Value<String>(bodyMd),
        isPrivate: Value<bool>(isPrivate),
        wordCount: Value<int>(wordCount),
        source: Value<String>(_source),
        createdAtUtc: createdAtUtc,
        updatedAtUtc: now,
        updatedHlc: serializedHlc,
        deletedAtUtc: const Value<int?>(null),
      ),
    );

    await _reconcileInlineMentionsInTx(
      logicalDate: normalizedDate,
      bodyMd: bodyMd,
      now: now,
      batchId: batchId,
    );

    return (await _db.journalDao.getJournalDay(normalizedDate))!;
  }

  Future<void> _softDeleteDayInTx({
    required JournalDay existing,
    required int now,
    required String batchId,
  }) async {
    final links = await _db.journalDao.getAllLiveLinksForDay(existing.logicalDate);
    for (final link in links) {
      final linkHlc = await _changeLogWriter.recordDelete(
        entityType: 'entity_link',
        entityId: link.id,
        batchId: batchId,
        previousSnapshot: _entityLinkSnapshot(link),
      );
      await _db.journalDao.updateEntityLinkFields(
        link.id,
        EntityLinksCompanion(
          deletedAtUtc: Value<int?>(now),
          updatedHlc: Value<String>(linkHlc.serialize()),
        ),
      );
    }

    final hlc = await _changeLogWriter.recordDelete(
      entityType: 'journal_day',
      entityId: existing.logicalDate,
      batchId: batchId,
      previousSnapshot: _journalSnapshot(existing),
    );
    await _db.journalDao.updateJournalDayFields(
      existing.logicalDate,
      JournalDaysCompanion(
        deletedAtUtc: Value<int?>(now),
        updatedAtUtc: Value<int>(now),
        source: Value<String>(_source),
        updatedHlc: Value<String>(hlc.serialize()),
      ),
    );
  }

  Future<void> _reconcileInlineMentionsInTx({
    required String logicalDate,
    required String bodyMd,
    required int now,
    required String batchId,
  }) async {
    final rawTargets = JournalMentionParser.extractUniqueTargets(bodyMd);
    final goalIdsToCheck = rawTargets
        .where((t) => t.type == JournalMentionType.goal)
        .map((t) => t.targetId);
    final milestoneIdsToCheck = rawTargets
        .where((t) => t.type == JournalMentionType.milestone)
        .map((t) => t.targetId);

    final validGoalIds =
        await _db.journalDao.getExistingLiveGoalIds(goalIdsToCheck);
    final validMilestoneIds =
        await _db.journalDao.getExistingLiveMilestoneIds(milestoneIdsToCheck);

    final desiredTargets = <String, ({JournalMentionType type, String targetId})>{};
    for (final target in rawTargets) {
      final exists = switch (target.type) {
        JournalMentionType.goal => validGoalIds.contains(target.targetId),
        JournalMentionType.milestone =>
          validMilestoneIds.contains(target.targetId),
      };
      if (exists) {
        desiredTargets['${target.type.dbValue}:${target.targetId}'] = target;
      }
    }

    final existingLinks =
        await _db.journalDao.getInlineMentionLinksForDay(logicalDate);
    final existingByKey = <String, EntityLink>{};
    for (final link in existingLinks) {
      final key = '${link.targetType}:${link.targetId}';
      if (!desiredTargets.containsKey(key) || existingByKey.containsKey(key)) {
        final delHlc = await _changeLogWriter.recordDelete(
          entityType: 'entity_link',
          entityId: link.id,
          batchId: batchId,
          previousSnapshot: _entityLinkSnapshot(link),
        );
        await _db.journalDao.updateEntityLinkFields(
          link.id,
          EntityLinksCompanion(
            deletedAtUtc: Value<int?>(now),
            updatedHlc: Value<String>(delHlc.serialize()),
          ),
        );
      } else {
        existingByKey[key] = link;
      }
    }

    for (final entry in desiredTargets.entries) {
      if (existingByKey.containsKey(entry.key)) {
        continue;
      }
      final linkId = _uuidV7.generate();
      final linkHlc = await _changeLogWriter.recordUpsert(
        entityType: 'entity_link',
        entityId: linkId,
        batchId: batchId,
        fieldDeltas: <String, Object?>{
          'id': linkId,
          'source_type': 'journal_day',
          'source_id': logicalDate,
          'target_type': entry.value.type.dbValue,
          'target_id': entry.value.targetId,
          'link_kind': 'inline_mention',
          'created_at_utc': now,
          'deleted_at_utc': null,
        },
      );
      await _db.journalDao.upsertEntityLink(
        EntityLinksCompanion.insert(
          id: linkId,
          sourceType: 'journal_day',
          sourceId: logicalDate,
          targetType: entry.value.type.dbValue,
          targetId: entry.value.targetId,
          linkKind: const Value<String>('inline_mention'),
          createdAtUtc: now,
          updatedHlc: linkHlc.serialize(),
        ),
      );
    }
  }

  Map<String, Object?> _journalSnapshot(JournalDay row) => <String, Object?>{
        'logical_date': row.logicalDate,
        'body_md': row.bodyMd,
        'is_private': row.isPrivate,
        'word_count': row.wordCount,
        'source': row.source,
        'created_at_utc': row.createdAtUtc,
        'updated_at_utc': row.updatedAtUtc,
        'updated_hlc': row.updatedHlc,
        'deleted_at_utc': row.deletedAtUtc,
      };

  Map<String, Object?> _entityLinkSnapshot(EntityLink row) => <String, Object?>{
        'id': row.id,
        'source_type': row.sourceType,
        'source_id': row.sourceId,
        'target_type': row.targetType,
        'target_id': row.targetId,
        'link_kind': row.linkKind,
        'created_at_utc': row.createdAtUtc,
        'updated_hlc': row.updatedHlc,
        'deleted_at_utc': row.deletedAtUtc,
      };
}
