import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/sync/change_log_writer.dart';
import '../../../core/sync/uuid_v7.dart';
import '../../../core/time/logical_date.dart';
import '../../log_nodes/application/log_node_repository.dart';
import '../../log_nodes/domain/log_payload_validator.dart';
import '../../log_nodes/domain/log_schema_models.dart';
import '../../log_nodes/domain/log_summary_formatter.dart';
import '../domain/saved_view_models.dart';
import '../domain/table_engine.dart';

/// Transactional repository backing Data Centre Saved Views, inline table cell
/// edits, and atomic single-batch bulk mutations with canonical HLC
/// `change_log` auditing.
class DataCentreRepository {
  DataCentreRepository({
    required this._db,
    required this._changeLogWriter,
    required this._uuidV7,
    int Function()? nowMs,
    this.onAppointmentChanged,
  }) : _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch);

  final AppDatabase _db;
  final ChangeLogWriter _changeLogWriter;
  final UuidV7 _uuidV7;
  final int Function() _nowMs;
  final Future<void> Function(LogNode node)? onAppointmentChanged;

  String get _source => _changeLogWriter.defaultSource;

  // ---------------------------------------------------------------------------
  // Saved Views CRUD
  // ---------------------------------------------------------------------------

  Future<SavedView> createSavedView({
    required String name,
    required SavedViewKind kind,
    required String configJson,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Saved view name is required.');
    }
    final batchId = _uuidV7.generate();
    final id = _uuidV7.generate();

    return _db.transaction(() async {
      final sortOrder = await _db.dataCentreDao.nextSavedViewSortOrder();
      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'saved_view',
        entityId: id,
        batchId: batchId,
        fieldDeltas: <String, Object?>{
          'id': id,
          'name': trimmedName,
          'view_kind': kind.dbValue,
          'config_json': configJson,
          'sort_order': sortOrder,
          'deleted_at_utc': null,
        },
      );
      await _db.dataCentreDao.upsertSavedView(
        SavedViewsCompanion.insert(
          id: id,
          name: trimmedName,
          viewKind: kind.dbValue,
          configJson: configJson,
          sortOrder: Value<int>(sortOrder),
          updatedHlc: hlc.serialize(),
        ),
      );
      return (await _db.dataCentreDao.getSavedViewById(id))!;
    });
  }

  Future<SavedView> updateSavedView({
    required String id,
    String? name,
    String? configJson,
  }) async {
    final batchId = _uuidV7.generate();
    return _db.transaction(() async {
      final existing = await _db.dataCentreDao.getSavedViewById(id);
      if (existing == null) {
        throw StateError('Saved view not found: $id');
      }
      final nextName = name == null ? existing.name : name.trim();
      if (nextName.isEmpty) {
        throw ArgumentError.value(name, 'name', 'Saved view name is required.');
      }
      final nextConfig = configJson ?? existing.configJson;
      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'saved_view',
        entityId: id,
        batchId: batchId,
        previousSnapshot: _savedViewSnapshot(existing),
        fieldDeltas: <String, Object?>{
          'name': nextName,
          'config_json': nextConfig,
        },
      );
      await _db.dataCentreDao.updateSavedViewFields(
        id,
        SavedViewsCompanion(
          name: Value<String>(nextName),
          configJson: Value<String>(nextConfig),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
      return (await _db.dataCentreDao.getSavedViewById(id))!;
    });
  }

  Future<void> reorderSavedViews(List<String> orderedIds) async {
    if (orderedIds.isEmpty) {
      return;
    }
    final batchId = _uuidV7.generate();
    await _db.transaction(() async {
      for (var i = 0; i < orderedIds.length; i++) {
        final existing = await _db.dataCentreDao.getSavedViewById(orderedIds[i]);
        if (existing == null || existing.sortOrder == i) {
          continue;
        }
        final hlc = await _changeLogWriter.recordUpsert(
          entityType: 'saved_view',
          entityId: existing.id,
          batchId: batchId,
          previousSnapshot: _savedViewSnapshot(existing),
          fieldDeltas: <String, Object?>{'sort_order': i},
        );
        await _db.dataCentreDao.updateSavedViewFields(
          existing.id,
          SavedViewsCompanion(
            sortOrder: Value<int>(i),
            updatedHlc: Value<String>(hlc.serialize()),
          ),
        );
      }
    });
  }

  Future<void> softDeleteSavedView(String id) async {
    final batchId = _uuidV7.generate();
    final now = _nowMs();
    await _db.transaction(() async {
      final existing = await _db.dataCentreDao.getSavedViewById(id);
      if (existing == null) {
        return;
      }
      final hlc = await _changeLogWriter.recordDelete(
        entityType: 'saved_view',
        entityId: id,
        batchId: batchId,
        previousSnapshot: _savedViewSnapshot(existing),
      );
      await _db.dataCentreDao.updateSavedViewFields(
        id,
        SavedViewsCompanion(
          deletedAtUtc: Value<int?>(now),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Inline Table Cell Patch
  // ---------------------------------------------------------------------------

  /// Patches a single fixed or schema-payload cell on [logNodeId], validating
  /// payload edits against the entry's pinned `schemaVersion`.
  Future<LogNode> patchLogNodeCell({
    required String logNodeId,
    required String columnKey,
    required Object? newValue,
  }) async {
    final batchId = _uuidV7.generate();
    final updated = await _db.transaction(() async {
      final existing = await _db.logNodeDao.getLogNodeById(logNodeId);
      if (existing == null) {
        throw StateError('Log node not found: $logNodeId');
      }
      if (existing.encryptedPayload != null) {
        throw StateError('Encrypted entries cannot be inline-edited.');
      }

      if (columnKey == kColTitle) {
        final normalized = _normalizeOptionalString(newValue?.toString());
        final hlc = await _changeLogWriter.recordUpsert(
          entityType: 'log_node',
          entityId: logNodeId,
          batchId: batchId,
          previousSnapshot: _logNodeSnapshot(existing),
          fieldDeltas: <String, Object?>{
            'title': normalized,
            'source': _source,
          },
        );
        await _db.logNodeDao.updateLogNodeFields(
          logNodeId,
          LogNodesCompanion(
            title: Value<String?>(normalized),
            source: Value<String>(_source),
            updatedHlc: Value<String>(hlc.serialize()),
          ),
        );
      } else if (columnKey == kColLogicalDate) {
        if (newValue is! String) {
          throw const FormatException('Expected a YYYY-MM-DD logical date.');
        }
        final nextDate = LogicalDate.parse(newValue.trim());
        final nextIso = nextDate.toIsoString();
        final prevDate = LogicalDate.tryParse(existing.logicalDate);
        final deltaDays = prevDate == null ? 0 : prevDate.daysUntil(nextDate);
        final deltaMs = deltaDays * Duration.millisecondsPerDay;
        final nextOccurred = existing.occurredAtUtc + deltaMs;
        final nextEnd =
            existing.endAtUtc == null ? null : existing.endAtUtc! + deltaMs;
        final hlc = await _changeLogWriter.recordUpsert(
          entityType: 'log_node',
          entityId: logNodeId,
          batchId: batchId,
          previousSnapshot: _logNodeSnapshot(existing),
          fieldDeltas: <String, Object?>{
            'logical_date': nextIso,
            'occurred_at_utc': nextOccurred,
            'end_at_utc': nextEnd,
            'source': _source,
          },
        );
        await _db.logNodeDao.updateLogNodeFields(
          logNodeId,
          LogNodesCompanion(
            logicalDate: Value<String>(nextIso),
            occurredAtUtc: Value<int>(nextOccurred),
            endAtUtc: Value<int?>(nextEnd),
            source: Value<String>(_source),
            updatedHlc: Value<String>(hlc.serialize()),
          ),
        );
      } else if (columnKey == kColStatus) {
        final nextStatus = newValue is LogNodeStatus
            ? newValue
            : LogNodeStatus.fromDb(newValue?.toString() ?? 'logged');
        final hlc = await _changeLogWriter.recordUpsert(
          entityType: 'log_node',
          entityId: logNodeId,
          batchId: batchId,
          previousSnapshot: _logNodeSnapshot(existing),
          fieldDeltas: <String, Object?>{
            'status': nextStatus.dbValue,
            'source': _source,
          },
        );
        await _db.logNodeDao.updateLogNodeFields(
          logNodeId,
          LogNodesCompanion(
            status: Value<String>(nextStatus.dbValue),
            source: Value<String>(_source),
            updatedHlc: Value<String>(hlc.serialize()),
          ),
        );
      } else if (columnKey == kColPrivate) {
        if (newValue is! bool) {
          throw const FormatException('Privacy must be a boolean.');
        }
        final hlc = await _changeLogWriter.recordUpsert(
          entityType: 'log_node',
          entityId: logNodeId,
          batchId: batchId,
          previousSnapshot: _logNodeSnapshot(existing),
          fieldDeltas: <String, Object?>{
            'is_private': newValue,
            'source': _source,
          },
        );
        await _db.logNodeDao.updateLogNodeFields(
          logNodeId,
          LogNodesCompanion(
            isPrivate: Value<bool>(newValue),
            source: Value<String>(_source),
            updatedHlc: Value<String>(hlc.serialize()),
          ),
        );
      } else if (columnKey == kColNotes) {
        final nextNotes = (newValue?.toString() ?? '').trim();
        final hlc = await _changeLogWriter.recordUpsert(
          entityType: 'log_node',
          entityId: logNodeId,
          batchId: batchId,
          previousSnapshot: _logNodeSnapshot(existing),
          fieldDeltas: <String, Object?>{
            'notes_md': nextNotes,
            'source': _source,
          },
        );
        await _db.logNodeDao.updateLogNodeFields(
          logNodeId,
          LogNodesCompanion(
            notesMd: Value<String>(nextNotes),
            source: Value<String>(_source),
            updatedHlc: Value<String>(hlc.serialize()),
          ),
        );
      } else {
        // Dynamic schema payload field validated against the pinned version.
        final versionRow = await _db.logNodeDao.getSchemaVersion(
              existing.schemaId,
              existing.schemaVersion,
            ) ??
            await _db.logNodeDao.getLatestSchemaVersion(existing.schemaId);
        final definition =
            LogSchemaDefinition.tryParseJson(versionRow?.definitionJson);
        if (definition == null) {
          throw StateError(
            'Schema definition missing for ${existing.schemaId} v${existing.schemaVersion}',
          );
        }
        final mergedPayload = Map<String, Object?>.from(
          decodeLogPayloadJson(existing.payloadJson),
        );
        if (newValue == null) {
          mergedPayload.remove(columnKey);
        } else {
          mergedPayload[columnKey] = newValue;
        }
        final validation =
            validateAndNormalizePayload(definition, mergedPayload);
        if (!validation.isValid) {
          throw LogPayloadValidationException(validation.fieldErrors);
        }
        final payloadJson = jsonEncode(validation.normalizedPayload);
        final hlc = await _changeLogWriter.recordUpsert(
          entityType: 'log_node',
          entityId: logNodeId,
          batchId: batchId,
          previousSnapshot: _logNodeSnapshot(existing),
          fieldDeltas: <String, Object?>{
            'payload_json': payloadJson,
            'source': _source,
          },
        );
        await _db.logNodeDao.updateLogNodeFields(
          logNodeId,
          LogNodesCompanion(
            payloadJson: Value<String>(payloadJson),
            source: Value<String>(_source),
            updatedHlc: Value<String>(hlc.serialize()),
          ),
        );
      }

      return (await _db.logNodeDao.getLogNodeById(logNodeId))!;
    });

    if (updated.nodeKind == 'appointment' && onAppointmentChanged != null) {
      await onAppointmentChanged!(updated);
    }
    return updated;
  }

  // ---------------------------------------------------------------------------
  // Atomic Bulk Mutations (Single Batch ID per Operation)
  // ---------------------------------------------------------------------------

  Future<int> bulkUpdateStatus(
    Set<String> nodeIds,
    LogNodeStatus status,
  ) async {
    if (nodeIds.isEmpty) return 0;
    final batchId = _uuidV7.generate();
    final affectedAppointments = <LogNode>[];

    final count = await _db.transaction(() async {
      final nodes = await _db.dataCentreDao.getLiveLogNodesByIds(
        nodeIds.toList(growable: false),
      );
      var updated = 0;
      for (final node in nodes) {
        if (node.status == status.dbValue) continue;
        final hlc = await _changeLogWriter.recordUpsert(
          entityType: 'log_node',
          entityId: node.id,
          batchId: batchId,
          previousSnapshot: _logNodeSnapshot(node),
          fieldDeltas: <String, Object?>{
            'status': status.dbValue,
            'source': _source,
          },
        );
        await _db.logNodeDao.updateLogNodeFields(
          node.id,
          LogNodesCompanion(
            status: Value<String>(status.dbValue),
            source: Value<String>(_source),
            updatedHlc: Value<String>(hlc.serialize()),
          ),
        );
        updated += 1;
        if (node.nodeKind == 'appointment') {
          affectedAppointments.add(node.copyWith(status: status.dbValue));
        }
      }
      return updated;
    });

    if (onAppointmentChanged != null) {
      for (final appt in affectedAppointments) {
        await onAppointmentChanged!(appt);
      }
    }
    return count;
  }

  Future<int> bulkSetPrivacy(
    Set<String> nodeIds, {
    required bool isPrivate,
  }) async {
    if (nodeIds.isEmpty) return 0;
    final batchId = _uuidV7.generate();
    return _db.transaction(() async {
      final nodes = await _db.dataCentreDao.getLiveLogNodesByIds(
        nodeIds.toList(growable: false),
      );
      var updated = 0;
      for (final node in nodes) {
        if (node.isPrivate == isPrivate) continue;
        final hlc = await _changeLogWriter.recordUpsert(
          entityType: 'log_node',
          entityId: node.id,
          batchId: batchId,
          previousSnapshot: _logNodeSnapshot(node),
          fieldDeltas: <String, Object?>{
            'is_private': isPrivate,
            'source': _source,
          },
        );
        await _db.logNodeDao.updateLogNodeFields(
          node.id,
          LogNodesCompanion(
            isPrivate: Value<bool>(isPrivate),
            source: Value<String>(_source),
            updatedHlc: Value<String>(hlc.serialize()),
          ),
        );
        updated += 1;
      }
      return updated;
    });
  }

  Future<int> bulkShiftLogicalDate(
    Set<String> nodeIds, {
    String? targetIsoDate,
    int? deltaDays,
  }) async {
    if (nodeIds.isEmpty) return 0;
    if (targetIsoDate == null && (deltaDays == null || deltaDays == 0)) {
      return 0;
    }
    final targetDate =
        targetIsoDate == null ? null : LogicalDate.parse(targetIsoDate.trim());
    final batchId = _uuidV7.generate();
    final affectedAppointments = <LogNode>[];

    final count = await _db.transaction(() async {
      final nodes = await _db.dataCentreDao.getLiveLogNodesByIds(
        nodeIds.toList(growable: false),
      );
      var updated = 0;
      for (final node in nodes) {
        final prevDate = LogicalDate.tryParse(node.logicalDate);
        final LogicalDate nextDate;
        final int effectiveDeltaDays;
        if (targetDate != null) {
          nextDate = targetDate;
          effectiveDeltaDays =
              prevDate == null ? 0 : prevDate.daysUntil(targetDate);
        } else {
          if (prevDate == null) continue;
          effectiveDeltaDays = deltaDays!;
          nextDate = prevDate.addDays(effectiveDeltaDays);
        }
        final nextIso = nextDate.toIsoString();
        if (nextIso == node.logicalDate) continue;
        final deltaMs = effectiveDeltaDays * Duration.millisecondsPerDay;
        final nextOccurred = node.occurredAtUtc + deltaMs;
        final nextEnd = node.endAtUtc == null ? null : node.endAtUtc! + deltaMs;

        final hlc = await _changeLogWriter.recordUpsert(
          entityType: 'log_node',
          entityId: node.id,
          batchId: batchId,
          previousSnapshot: _logNodeSnapshot(node),
          fieldDeltas: <String, Object?>{
            'logical_date': nextIso,
            'occurred_at_utc': nextOccurred,
            'end_at_utc': nextEnd,
            'source': _source,
          },
        );
        await _db.logNodeDao.updateLogNodeFields(
          node.id,
          LogNodesCompanion(
            logicalDate: Value<String>(nextIso),
            occurredAtUtc: Value<int>(nextOccurred),
            endAtUtc: Value<int?>(nextEnd),
            source: Value<String>(_source),
            updatedHlc: Value<String>(hlc.serialize()),
          ),
        );
        updated += 1;
        if (node.nodeKind == 'appointment') {
          affectedAppointments.add(
            node.copyWith(
              logicalDate: nextIso,
              occurredAtUtc: nextOccurred,
              endAtUtc: Value<int?>(nextEnd),
            ),
          );
        }
      }
      return updated;
    });

    if (onAppointmentChanged != null) {
      for (final appt in affectedAppointments) {
        await onAppointmentChanged!(appt);
      }
    }
    return count;
  }

  Future<int> bulkLinkToGoal(Set<String> nodeIds, String goalId) async {
    if (nodeIds.isEmpty) return 0;
    final batchId = _uuidV7.generate();
    final now = _nowMs();

    return _db.transaction(() async {
      final goal = await _db.atlasDao.getGoalById(goalId);
      if (goal == null) {
        throw StateError('Atlas goal not found: $goalId');
      }
      final idList = nodeIds.toList(growable: false);
      final liveNodes = await _db.dataCentreDao.getLiveLogNodesByIds(idList);
      final liveNodeIds = liveNodes.map((n) => n.id).toList(growable: false);
      final existingLinks =
          await _db.dataCentreDao.getLiveLinksForLogNodes(liveNodeIds);
      final alreadyLinked = <String>{
        for (final link in existingLinks)
          if (link.targetType == 'goal' && link.targetId == goalId)
            link.sourceId,
      };

      var created = 0;
      for (final nodeId in liveNodeIds) {
        if (alreadyLinked.contains(nodeId)) {
          continue;
        }
        final linkId = _uuidV7.generate();
        final hlc = await _changeLogWriter.recordUpsert(
          entityType: 'entity_link',
          entityId: linkId,
          batchId: batchId,
          fieldDeltas: <String, Object?>{
            'id': linkId,
            'source_type': 'log_node',
            'source_id': nodeId,
            'target_type': 'goal',
            'target_id': goalId,
            'link_kind': 'progress_tag',
            'created_at_utc': now,
            'deleted_at_utc': null,
          },
        );
        await _db.logNodeDao.upsertEntityLink(
          EntityLinksCompanion.insert(
            id: linkId,
            sourceType: 'log_node',
            sourceId: nodeId,
            targetType: 'goal',
            targetId: goalId,
            linkKind: const Value<String>('progress_tag'),
            createdAtUtc: now,
            updatedHlc: hlc.serialize(),
          ),
        );
        created += 1;
      }
      return created;
    });
  }

  Future<int> bulkSoftDeleteLogNodes(Set<String> nodeIds) async {
    if (nodeIds.isEmpty) return 0;
    final batchId = _uuidV7.generate();
    final now = _nowMs();
    final affectedAppointments = <LogNode>[];

    final count = await _db.transaction(() async {
      final nodes = await _db.dataCentreDao.getLiveLogNodesByIds(
        nodeIds.toList(growable: false),
      );
      if (nodes.isEmpty) {
        return 0;
      }
      final ids = nodes.map((n) => n.id).toList(growable: false);
      final links = await _db.dataCentreDao.getLiveLinksForLogNodes(ids);
      for (final link in links) {
        final linkHlc = await _changeLogWriter.recordDelete(
          entityType: 'entity_link',
          entityId: link.id,
          batchId: batchId,
          previousSnapshot: _entityLinkSnapshot(link),
        );
        await _db.logNodeDao.updateEntityLinkFields(
          link.id,
          EntityLinksCompanion(
            deletedAtUtc: Value<int?>(now),
            updatedHlc: Value<String>(linkHlc.serialize()),
          ),
        );
      }

      for (final node in nodes) {
        final hlc = await _changeLogWriter.recordDelete(
          entityType: 'log_node',
          entityId: node.id,
          batchId: batchId,
          previousSnapshot: _logNodeSnapshot(node),
        );
        await _db.logNodeDao.updateLogNodeFields(
          node.id,
          LogNodesCompanion(
            deletedAtUtc: Value<int?>(now),
            source: Value<String>(_source),
            updatedHlc: Value<String>(hlc.serialize()),
          ),
        );
        if (node.nodeKind == 'appointment') {
          affectedAppointments.add(
            node.copyWith(deletedAtUtc: Value<int?>(now)),
          );
        }
      }
      return nodes.length;
    });

    if (onAppointmentChanged != null) {
      for (final appt in affectedAppointments) {
        await onAppointmentChanged!(appt);
      }
    }
    return count;
  }

  // ---------------------------------------------------------------------------
  // Snapshots & Helpers
  // ---------------------------------------------------------------------------

  String? _normalizeOptionalString(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Map<String, Object?> _savedViewSnapshot(SavedView row) => <String, Object?>{
        'id': row.id,
        'name': row.name,
        'view_kind': row.viewKind,
        'config_json': row.configJson,
        'sort_order': row.sortOrder,
        'updated_hlc': row.updatedHlc,
        'deleted_at_utc': row.deletedAtUtc,
      };

  Map<String, Object?> _logNodeSnapshot(LogNode row) => <String, Object?>{
        'id': row.id,
        'schema_id': row.schemaId,
        'schema_version': row.schemaVersion,
        'node_kind': row.nodeKind,
        'logical_date': row.logicalDate,
        'occurred_at_utc': row.occurredAtUtc,
        'end_at_utc': row.endAtUtc,
        'is_all_day': row.isAllDay,
        'timezone_offset_min': row.timezoneOffsetMin,
        'status': row.status,
        'title': row.title,
        'payload_json': row.payloadJson,
        'notes_md': row.notesMd,
        'reminder_offsets_json': row.reminderOffsetsJson,
        'is_private': row.isPrivate,
        'source': row.source,
        'created_at_utc': row.createdAtUtc,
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
