import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/sync/change_log_writer.dart';
import '../../../core/sync/uuid_v7.dart';
import '../../../core/time/logical_date.dart';
import '../domain/log_payload_validator.dart';
import '../domain/log_schema_models.dart';
import '../domain/starter_log_schemas.dart';

/// Preference flag recording that starter Log Node schemas were bootstrapped at
/// least once so deleting a starter schema never resurrects it on next launch.
const String kPrefStarterSchemasSeeded = 'starter_log_schemas_seeded';

/// Thrown when saving a `LogNode` payload fails schema validation.
class LogPayloadValidationException implements Exception {
  const LogPayloadValidationException(this.fieldErrors);

  final Map<String, String> fieldErrors;

  @override
  String toString() {
    if (fieldErrors.isEmpty) {
      return 'Invalid log entry payload.';
    }
    return fieldErrors.values.join(' ');
  }
}

/// Transactional repository managing versioned Log Schemas, field-key
/// immutability, Log Nodes (including future Appointments), Atlas goal links,
/// and canonical HLC `change_log` entries.
class LogNodeRepository {
  LogNodeRepository({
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
  // Starter Schema Bootstrapping
  // ---------------------------------------------------------------------------

  /// Seeds the 4 editable/deletable starter schemas (`sleep`, `workout`,
  /// `appointment`, `life_event`) on first run. When [force] is `false`,
  /// respects [kPrefStarterSchemasSeeded] so deleted starters stay deleted.
  Future<int> ensureStarterSchemasSeeded({bool force = false}) async {
    final batchId = _uuidV7.generate();
    final now = _nowMs();

    return _db.transaction(() async {
      final alreadySeeded =
          await _db.preferencesDao.getValue(kPrefStarterSchemasSeeded);
      if (!force && alreadySeeded == 'true') {
        return 0;
      }

      var touched = 0;
      for (final seed in kStarterLogSchemaSeeds) {
        final existing = await _db.logNodeDao.getSchemaBySlug(
          seed.slug,
          includeDeleted: true,
        );
        if (existing != null) {
          if (force &&
              (existing.deletedAtUtc != null || existing.archivedAtUtc != null)) {
            final hlc = await _changeLogWriter.recordUpsert(
              entityType: 'log_schema',
              entityId: existing.id,
              batchId: batchId,
              previousSnapshot: _schemaSnapshot(existing),
              fieldDeltas: <String, Object?>{
                'deleted_at_utc': null,
                'archived_at_utc': null,
                'source': _source,
              },
            );
            await _db.logNodeDao.updateSchemaFields(
              existing.id,
              LogSchemasCompanion(
                deletedAtUtc: const Value<int?>(null),
                archivedAtUtc: const Value<int?>(null),
                source: Value<String>(_source),
                updatedHlc: Value<String>(hlc.serialize()),
              ),
            );
            touched += 1;
          }
          continue;
        }

        final id = _uuidV7.generate();
        final definitionJson = seed.definition.toJsonString();
        final schemaHlc = await _changeLogWriter.recordUpsert(
          entityType: 'log_schema',
          entityId: id,
          batchId: batchId,
          fieldDeltas: <String, Object?>{
            'id': id,
            'slug': seed.slug,
            'name': seed.name,
            'icon_key': seed.iconKey,
            'node_kind': seed.nodeKind.dbValue,
            'current_version': 1,
            'pinned_quick_add': seed.pinnedQuickAdd,
            'quick_add_order': seed.quickAddOrder,
            'prefill_last_values': seed.prefillLastValues,
            'archived_at_utc': null,
            'source': _source,
            'deleted_at_utc': null,
          },
        );
        await _db.logNodeDao.upsertSchema(
          LogSchemasCompanion.insert(
            id: id,
            slug: seed.slug,
            name: seed.name,
            iconKey: Value<String>(seed.iconKey),
            nodeKind: Value<String>(seed.nodeKind.dbValue),
            currentVersion: const Value<int>(1),
            pinnedQuickAdd: Value<bool>(seed.pinnedQuickAdd),
            quickAddOrder: Value<int>(seed.quickAddOrder),
            prefillLastValues: Value<bool>(seed.prefillLastValues),
            source: Value<String>(_source),
            updatedHlc: schemaHlc.serialize(),
          ),
        );

        final versionHlc = await _changeLogWriter.recordUpsert(
          entityType: 'log_schema_version',
          entityId: '$id:1',
          batchId: batchId,
          fieldDeltas: <String, Object?>{
            'schema_id': id,
            'version': 1,
            'definition_json': definitionJson,
            'created_at_utc': now,
          },
        );
        await _db.logNodeDao.upsertSchemaVersion(
          LogSchemaVersionsCompanion.insert(
            schemaId: id,
            version: 1,
            definitionJson: definitionJson,
            createdAtUtc: now,
            updatedHlc: versionHlc.serialize(),
          ),
        );
        touched += 1;
      }

      await _db.preferencesDao.setValue(
        kPrefStarterSchemasSeeded,
        'true',
        nowMs: now,
      );
      return touched;
    });
  }

  // ---------------------------------------------------------------------------
  // Schema CRUD & Immutable Versioning
  // ---------------------------------------------------------------------------

  Future<LogSchema> createSchema({
    required String slug,
    required String name,
    String iconKey = 'notes',
    LogNodeKind nodeKind = LogNodeKind.log,
    bool pinnedQuickAdd = false,
    int? quickAddOrder,
    bool prefillLastValues = false,
    required LogSchemaDefinition definition,
  }) async {
    final normalizedSlug = slug.trim().toLowerCase();
    if (!kLogIdentifierPattern.hasMatch(normalizedSlug)) {
      throw ArgumentError.value(
        slug,
        'slug',
        'Slug must be lowercase snake_case (e.g. caffeine_intake).',
      );
    }
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Schema name is required.');
    }
    final defError = definition.validate();
    if (defError != null) {
      throw ArgumentError.value(definition, 'definition', defError);
    }

    final batchId = _uuidV7.generate();
    final now = _nowMs();
    final definitionJson = definition.toJsonString();

    return _db.transaction(() async {
      final conflict = await _db.logNodeDao.getSchemaBySlug(
        normalizedSlug,
        includeDeleted: true,
      );
      if (conflict != null && conflict.deletedAtUtc == null) {
        throw ArgumentError.value(
          normalizedSlug,
          'slug',
          'A schema with slug "$normalizedSlug" already exists.',
        );
      }
      if (conflict != null && conflict.deletedAtUtc != null) {
        throw ArgumentError.value(
          normalizedSlug,
          'slug',
          'Slug "$normalizedSlug" was previously used. Choose a different slug or restore it.',
        );
      }

      final id = _uuidV7.generate();
      final order = quickAddOrder ?? await _db.logNodeDao.nextQuickAddOrder();
      final schemaHlc = await _changeLogWriter.recordUpsert(
        entityType: 'log_schema',
        entityId: id,
        batchId: batchId,
        fieldDeltas: <String, Object?>{
          'id': id,
          'slug': normalizedSlug,
          'name': trimmedName,
          'icon_key': iconKey,
          'node_kind': nodeKind.dbValue,
          'current_version': 1,
          'pinned_quick_add': pinnedQuickAdd,
          'quick_add_order': order,
          'prefill_last_values': prefillLastValues,
          'archived_at_utc': null,
          'source': _source,
          'deleted_at_utc': null,
        },
      );
      await _db.logNodeDao.upsertSchema(
        LogSchemasCompanion.insert(
          id: id,
          slug: normalizedSlug,
          name: trimmedName,
          iconKey: Value<String>(iconKey),
          nodeKind: Value<String>(nodeKind.dbValue),
          currentVersion: const Value<int>(1),
          pinnedQuickAdd: Value<bool>(pinnedQuickAdd),
          quickAddOrder: Value<int>(order),
          prefillLastValues: Value<bool>(prefillLastValues),
          source: Value<String>(_source),
          updatedHlc: schemaHlc.serialize(),
        ),
      );

      final versionHlc = await _changeLogWriter.recordUpsert(
        entityType: 'log_schema_version',
        entityId: '$id:1',
        batchId: batchId,
        fieldDeltas: <String, Object?>{
          'schema_id': id,
          'version': 1,
          'definition_json': definitionJson,
          'created_at_utc': now,
        },
      );
      await _db.logNodeDao.upsertSchemaVersion(
        LogSchemaVersionsCompanion.insert(
          schemaId: id,
          version: 1,
          definitionJson: definitionJson,
          createdAtUtc: now,
          updatedHlc: versionHlc.serialize(),
        ),
      );

      return (await _db.logNodeDao.getSchemaById(id))!;
    });
  }

  /// Updates schema metadata and publishes `version + 1` whenever the field
  /// definition changes, strictly enforcing field-key immutability:
  /// - Existing field keys cannot change `type`.
  /// - Removed existing fields are automatically retained with `deprecated: true`.
  /// Returns the resulting `currentVersion`.
  Future<int> updateSchema({
    required String id,
    required String name,
    required String iconKey,
    required LogNodeKind nodeKind,
    required bool pinnedQuickAdd,
    required bool prefillLastValues,
    required LogSchemaDefinition definition,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Schema name is required.');
    }
    final defError = definition.validate();
    if (defError != null) {
      throw ArgumentError.value(definition, 'definition', defError);
    }

    final batchId = _uuidV7.generate();
    final now = _nowMs();

    return _db.transaction(() async {
      final existing = await _db.logNodeDao.getSchemaById(id);
      if (existing == null) {
        throw StateError('Log schema not found: $id');
      }

      final currentVersionRow =
          await _db.logNodeDao.getSchemaVersion(id, existing.currentVersion) ??
              await _db.logNodeDao.getLatestSchemaVersion(id);
      final currentDef =
          LogSchemaDefinition.tryParseJson(currentVersionRow?.definitionJson);

      final reconciledDef = currentDef == null
          ? definition
          : _enforceFieldKeyImmutability(
              previous: currentDef,
              proposed: definition,
            );
      final reconciledError = reconciledDef.validate();
      if (reconciledError != null) {
        throw ArgumentError.value(reconciledDef, 'definition', reconciledError);
      }

      final normalizedJson = reconciledDef.toJsonString();
      final defChanged = currentVersionRow == null ||
          currentVersionRow.definitionJson != normalizedJson;
      final nextVersion =
          defChanged ? existing.currentVersion + 1 : existing.currentVersion;

      if (defChanged) {
        final versionHlc = await _changeLogWriter.recordUpsert(
          entityType: 'log_schema_version',
          entityId: '$id:$nextVersion',
          batchId: batchId,
          fieldDeltas: <String, Object?>{
            'schema_id': id,
            'version': nextVersion,
            'definition_json': normalizedJson,
            'created_at_utc': now,
          },
        );
        await _db.logNodeDao.upsertSchemaVersion(
          LogSchemaVersionsCompanion.insert(
            schemaId: id,
            version: nextVersion,
            definitionJson: normalizedJson,
            createdAtUtc: now,
            updatedHlc: versionHlc.serialize(),
          ),
        );
      }

      final schemaHlc = await _changeLogWriter.recordUpsert(
        entityType: 'log_schema',
        entityId: id,
        batchId: batchId,
        previousSnapshot: _schemaSnapshot(existing),
        fieldDeltas: <String, Object?>{
          'name': trimmedName,
          'icon_key': iconKey,
          'node_kind': nodeKind.dbValue,
          'current_version': nextVersion,
          'pinned_quick_add': pinnedQuickAdd,
          'prefill_last_values': prefillLastValues,
          'source': _source,
        },
      );
      await _db.logNodeDao.updateSchemaFields(
        id,
        LogSchemasCompanion(
          name: Value<String>(trimmedName),
          iconKey: Value<String>(iconKey),
          nodeKind: Value<String>(nodeKind.dbValue),
          currentVersion: Value<int>(nextVersion),
          pinnedQuickAdd: Value<bool>(pinnedQuickAdd),
          prefillLastValues: Value<bool>(prefillLastValues),
          source: Value<String>(_source),
          updatedHlc: Value<String>(schemaHlc.serialize()),
        ),
      );
      return nextVersion;
    });
  }

  LogSchemaDefinition _enforceFieldKeyImmutability({
    required LogSchemaDefinition previous,
    required LogSchemaDefinition proposed,
  }) {
    final previousByKey = <String, LogFieldDefinition>{
      for (final f in previous.fields) f.key: f,
    };
    final proposedByKey = <String, LogFieldDefinition>{
      for (final f in proposed.fields) f.key: f,
    };

    final mergedFields = <LogFieldDefinition>[];
    for (final field in proposed.fields) {
      final old = previousByKey[field.key];
      if (old != null) {
        if (old.type != field.type) {
          throw ArgumentError.value(
            field.type.dbValue,
            'fields.${field.key}.type',
            'Field "${field.key}" cannot change type from ${old.type.dbValue} '
                'to ${field.type.dbValue}. Create a new field key instead.',
          );
        }
        if (old.type == LogFieldType.repeatableGroup &&
            old.subFields != null &&
            field.subFields != null) {
          mergedFields.add(
            field.copyWith(
              subFields: _mergeSubFields(
                previousSubs: old.subFields!,
                proposedSubs: field.subFields!,
                parentKey: field.key,
              ),
            ),
          );
          continue;
        }
      }
      mergedFields.add(field);
    }

    // Retain any omitted previous keys as deprecated so keys stay immutable.
    for (final old in previous.fields) {
      if (!proposedByKey.containsKey(old.key)) {
        mergedFields.add(old.copyWith(deprecated: true, required: false));
      }
    }

    return proposed.copyWith(fields: mergedFields);
  }

  List<LogFieldDefinition> _mergeSubFields({
    required List<LogFieldDefinition> previousSubs,
    required List<LogFieldDefinition> proposedSubs,
    required String parentKey,
  }) {
    final prevByKey = <String, LogFieldDefinition>{
      for (final s in previousSubs) s.key: s,
    };
    final propByKey = <String, LogFieldDefinition>{
      for (final s in proposedSubs) s.key: s,
    };
    final merged = <LogFieldDefinition>[];
    for (final sub in proposedSubs) {
      final old = prevByKey[sub.key];
      if (old != null && old.type != sub.type) {
        throw ArgumentError.value(
          sub.type.dbValue,
          'fields.$parentKey.subFields.${sub.key}.type',
          'Sub-field "$parentKey.${sub.key}" cannot change type from '
              '${old.type.dbValue} to ${sub.type.dbValue}.',
        );
      }
      merged.add(sub);
    }
    for (final old in previousSubs) {
      if (!propByKey.containsKey(old.key)) {
        merged.add(old.copyWith(deprecated: true, required: false));
      }
    }
    return merged;
  }

  Future<void> reorderQuickAddSchemas(List<String> orderedSchemaIds) async {
    if (orderedSchemaIds.isEmpty) {
      return;
    }
    final batchId = _uuidV7.generate();
    await _db.transaction(() async {
      for (var i = 0; i < orderedSchemaIds.length; i++) {
        final id = orderedSchemaIds[i];
        final existing = await _db.logNodeDao.getSchemaById(id);
        if (existing == null || existing.quickAddOrder == i) {
          continue;
        }
        final hlc = await _changeLogWriter.recordUpsert(
          entityType: 'log_schema',
          entityId: id,
          batchId: batchId,
          previousSnapshot: _schemaSnapshot(existing),
          fieldDeltas: <String, Object?>{
            'quick_add_order': i,
            'source': _source,
          },
        );
        await _db.logNodeDao.updateSchemaFields(
          id,
          LogSchemasCompanion(
            quickAddOrder: Value<int>(i),
            source: Value<String>(_source),
            updatedHlc: Value<String>(hlc.serialize()),
          ),
        );
      }
    });
  }

  Future<void> setSchemaPinned(String id, {required bool pinned}) async {
    await _db.transaction(() async {
      final existing = await _db.logNodeDao.getSchemaById(id);
      if (existing == null) {
        throw StateError('Log schema not found: $id');
      }
      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'log_schema',
        entityId: id,
        previousSnapshot: _schemaSnapshot(existing),
        fieldDeltas: <String, Object?>{
          'pinned_quick_add': pinned,
          'source': _source,
        },
      );
      await _db.logNodeDao.updateSchemaFields(
        id,
        LogSchemasCompanion(
          pinnedQuickAdd: Value<bool>(pinned),
          source: Value<String>(_source),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
    });
  }

  Future<void> setSchemaArchived(String id, {required bool archived}) async {
    await _db.transaction(() async {
      final existing = await _db.logNodeDao.getSchemaById(id);
      if (existing == null) {
        throw StateError('Log schema not found: $id');
      }
      final archivedAt = archived ? _nowMs() : null;
      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'log_schema',
        entityId: id,
        previousSnapshot: _schemaSnapshot(existing),
        fieldDeltas: <String, Object?>{
          'archived_at_utc': archivedAt,
          'source': _source,
        },
      );
      await _db.logNodeDao.updateSchemaFields(
        id,
        LogSchemasCompanion(
          archivedAtUtc: Value<int?>(archivedAt),
          source: Value<String>(_source),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
    });
  }

  Future<void> softDeleteSchema(String id) async {
    final now = _nowMs();
    await _db.transaction(() async {
      final existing = await _db.logNodeDao.getSchemaById(id);
      if (existing == null) {
        return;
      }
      final hlc = await _changeLogWriter.recordDelete(
        entityType: 'log_schema',
        entityId: id,
        previousSnapshot: _schemaSnapshot(existing),
      );
      await _db.logNodeDao.updateSchemaFields(
        id,
        LogSchemasCompanion(
          deletedAtUtc: Value<int?>(now),
          source: Value<String>(_source),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Log Node & Appointment CRUD
  // ---------------------------------------------------------------------------

  Future<LogNode> createLogNode({
    required String schemaId,
    String? title,
    String? logicalDate,
    int? occurredAtUtc,
    int? endAtUtc,
    bool isAllDay = false,
    int? timezoneOffsetMin,
    LogNodeStatus? status,
    required Map<String, Object?> payload,
    String notesMd = '',
    List<int>? reminderOffsetsMin,
    bool isPrivate = false,
    Set<String> linkedGoalIds = const <String>{},
    int rolloverHour = 0,
    String? batchId,
  }) async {
    final effectiveBatchId = batchId ?? _uuidV7.generate();
    final now = _nowMs();
    final effectiveOccurred = occurredAtUtc ?? now;
    final resolvedDate = _resolveLogicalDate(
      logicalDate: logicalDate,
      occurredAtUtc: effectiveOccurred,
      rolloverHour: rolloverHour,
    );
    final tzOffset = timezoneOffsetMin ??
        DateTime.fromMillisecondsSinceEpoch(effectiveOccurred)
            .timeZoneOffset
            .inMinutes;

    final created = await _db.transaction(() async {
      final schema = await _db.logNodeDao.getSchemaById(schemaId);
      if (schema == null) {
        throw StateError('Log schema not found: $schemaId');
      }
      final versionRow =
          await _db.logNodeDao.getSchemaVersion(schemaId, schema.currentVersion) ??
              await _db.logNodeDao.getLatestSchemaVersion(schemaId);
      final definition =
          LogSchemaDefinition.tryParseJson(versionRow?.definitionJson);
      if (definition == null) {
        throw StateError('Schema definition missing or invalid for: $schemaId');
      }

      final validation = validateAndNormalizePayload(definition, payload);
      if (!validation.isValid) {
        throw LogPayloadValidationException(validation.fieldErrors);
      }

      final nodeKind = LogNodeKind.fromDb(schema.nodeKind);
      final effectiveStatus = status ??
          (nodeKind == LogNodeKind.appointment
              ? LogNodeStatus.scheduled
              : LogNodeStatus.logged);
      final normalizedTitle = _normalizeOptionalString(title);
      final trimmedNotes = notesMd.trim();
      final payloadJson = jsonEncode(validation.normalizedPayload);
      final reminderJson = nodeKind == LogNodeKind.appointment &&
              reminderOffsetsMin != null &&
              reminderOffsetsMin.isNotEmpty
          ? jsonEncode((reminderOffsetsMin.toSet().toList()..sort()))
          : null;

      final id = _uuidV7.generate();
      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'log_node',
        entityId: id,
        batchId: effectiveBatchId,
        fieldDeltas: <String, Object?>{
          'id': id,
          'schema_id': schemaId,
          'schema_version': versionRow?.version ?? schema.currentVersion,
          'node_kind': nodeKind.dbValue,
          'logical_date': resolvedDate,
          'occurred_at_utc': effectiveOccurred,
          'end_at_utc': endAtUtc,
          'is_all_day': isAllDay,
          'timezone_offset_min': tzOffset,
          'status': effectiveStatus.dbValue,
          'title': normalizedTitle,
          'payload_json': payloadJson,
          'notes_md': trimmedNotes,
          'reminder_offsets_json': reminderJson,
          'is_private': isPrivate,
          'source': _source,
          'created_at_utc': now,
          'deleted_at_utc': null,
        },
      );
      await _db.logNodeDao.upsertLogNode(
        LogNodesCompanion.insert(
          id: id,
          schemaId: schemaId,
          schemaVersion: versionRow?.version ?? schema.currentVersion,
          nodeKind: Value<String>(nodeKind.dbValue),
          logicalDate: resolvedDate,
          occurredAtUtc: effectiveOccurred,
          endAtUtc: Value<int?>(endAtUtc),
          isAllDay: Value<bool>(isAllDay),
          timezoneOffsetMin: Value<int>(tzOffset),
          status: Value<String>(effectiveStatus.dbValue),
          title: Value<String?>(normalizedTitle),
          payloadJson: Value<String>(payloadJson),
          notesMd: Value<String>(trimmedNotes),
          reminderOffsetsJson: Value<String?>(reminderJson),
          isPrivate: Value<bool>(isPrivate),
          source: Value<String>(_source),
          createdAtUtc: now,
          updatedHlc: hlc.serialize(),
        ),
      );

      for (final goalId in linkedGoalIds) {
        final linkId = _uuidV7.generate();
        final linkHlc = await _changeLogWriter.recordUpsert(
          entityType: 'entity_link',
          entityId: linkId,
          batchId: effectiveBatchId,
          fieldDeltas: <String, Object?>{
            'id': linkId,
            'source_type': 'log_node',
            'source_id': id,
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
            sourceId: id,
            targetType: 'goal',
            targetId: goalId,
            linkKind: const Value<String>('progress_tag'),
            createdAtUtc: now,
            updatedHlc: linkHlc.serialize(),
          ),
        );
      }

      return (await _db.logNodeDao.getLogNodeById(id))!;
    });

    if (created.nodeKind == 'appointment' && onAppointmentChanged != null) {
      await onAppointmentChanged!(created);
    }
    return created;
  }

  Future<void> updateLogNode({
    required String id,
    String? title,
    required String logicalDate,
    int? occurredAtUtc,
    int? endAtUtc,
    bool isAllDay = false,
    required LogNodeStatus status,
    required Map<String, Object?> payload,
    String notesMd = '',
    List<int>? reminderOffsetsMin,
    required bool isPrivate,
    required Set<String> linkedGoalIds,
  }) async {
    final normalizedDate = LogicalDate.parse(logicalDate).toIsoString();
    final batchId = _uuidV7.generate();
    final now = _nowMs();

    final updated = await _db.transaction(() async {
      final existing = await _db.logNodeDao.getLogNodeById(id);
      if (existing == null) {
        throw StateError('Log node not found: $id');
      }

      // Always validate historical edits against the entry's pinned schemaVersion.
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

      final validation = validateAndNormalizePayload(definition, payload);
      if (!validation.isValid) {
        throw LogPayloadValidationException(validation.fieldErrors);
      }

      final normalizedTitle = _normalizeOptionalString(title);
      final trimmedNotes = notesMd.trim();
      final payloadJson = jsonEncode(validation.normalizedPayload);
      final effectiveOccurred = occurredAtUtc ?? existing.occurredAtUtc;
      final reminderJson =
          LogNodeKind.fromDb(existing.nodeKind) == LogNodeKind.appointment &&
                  reminderOffsetsMin != null &&
                  reminderOffsetsMin.isNotEmpty
              ? jsonEncode((reminderOffsetsMin.toSet().toList()..sort()))
              : null;

      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'log_node',
        entityId: id,
        batchId: batchId,
        previousSnapshot: _logNodeSnapshot(existing),
        fieldDeltas: <String, Object?>{
          'logical_date': normalizedDate,
          'occurred_at_utc': effectiveOccurred,
          'end_at_utc': endAtUtc,
          'is_all_day': isAllDay,
          'status': status.dbValue,
          'title': normalizedTitle,
          'payload_json': payloadJson,
          'notes_md': trimmedNotes,
          'reminder_offsets_json': reminderJson,
          'is_private': isPrivate,
          'source': _source,
        },
      );
      await _db.logNodeDao.updateLogNodeFields(
        id,
        LogNodesCompanion(
          logicalDate: Value<String>(normalizedDate),
          occurredAtUtc: Value<int>(effectiveOccurred),
          endAtUtc: Value<int?>(endAtUtc),
          isAllDay: Value<bool>(isAllDay),
          status: Value<String>(status.dbValue),
          title: Value<String?>(normalizedTitle),
          payloadJson: Value<String>(payloadJson),
          notesMd: Value<String>(trimmedNotes),
          reminderOffsetsJson: Value<String?>(reminderJson),
          isPrivate: Value<bool>(isPrivate),
          source: Value<String>(_source),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );

      // Reconcile goal entity_links cleanly.
      final existingLinks = await _db.logNodeDao.getLinksForLogNode(id);
      final existingGoalLinks = <String, EntityLink>{
        for (final link in existingLinks)
          if (link.targetType == 'goal') link.targetId: link,
      };

      for (final entry in existingGoalLinks.entries) {
        if (!linkedGoalIds.contains(entry.key)) {
          final delHlc = await _changeLogWriter.recordDelete(
            entityType: 'entity_link',
            entityId: entry.value.id,
            batchId: batchId,
            previousSnapshot: _entityLinkSnapshot(entry.value),
          );
          await _db.logNodeDao.updateEntityLinkFields(
            entry.value.id,
            EntityLinksCompanion(
              deletedAtUtc: Value<int?>(now),
              updatedHlc: Value<String>(delHlc.serialize()),
            ),
          );
        }
      }

      for (final goalId in linkedGoalIds) {
        if (existingGoalLinks.containsKey(goalId)) {
          continue;
        }
        final linkId = _uuidV7.generate();
        final linkHlc = await _changeLogWriter.recordUpsert(
          entityType: 'entity_link',
          entityId: linkId,
          batchId: batchId,
          fieldDeltas: <String, Object?>{
            'id': linkId,
            'source_type': 'log_node',
            'source_id': id,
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
            sourceId: id,
            targetType: 'goal',
            targetId: goalId,
            linkKind: const Value<String>('progress_tag'),
            createdAtUtc: now,
            updatedHlc: linkHlc.serialize(),
          ),
        );
      }
      return (await _db.logNodeDao.getLogNodeById(id))!;
    });

    if (updated.nodeKind == 'appointment' && onAppointmentChanged != null) {
      await onAppointmentChanged!(updated);
    }
  }

  Future<void> setLogNodeStatus(String id, LogNodeStatus status) async {
    final updated = await _db.transaction(() async {
      final existing = await _db.logNodeDao.getLogNodeById(id);
      if (existing == null) {
        throw StateError('Log node not found: $id');
      }
      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'log_node',
        entityId: id,
        previousSnapshot: _logNodeSnapshot(existing),
        fieldDeltas: <String, Object?>{
          'status': status.dbValue,
          'source': _source,
        },
      );
      await _db.logNodeDao.updateLogNodeFields(
        id,
        LogNodesCompanion(
          status: Value<String>(status.dbValue),
          source: Value<String>(_source),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
      return (await _db.logNodeDao.getLogNodeById(id))!;
    });

    if (updated.nodeKind == 'appointment' && onAppointmentChanged != null) {
      await onAppointmentChanged!(updated);
    }
  }

  Future<void> softDeleteLogNode(String id) async {
    final batchId = _uuidV7.generate();
    final now = _nowMs();
    final deletedNode = await _db.transaction(() async {
      final existing = await _db.logNodeDao.getLogNodeById(id);
      if (existing == null) {
        return null;
      }
      final links = await _db.logNodeDao.getLinksForLogNode(id);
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

      final hlc = await _changeLogWriter.recordDelete(
        entityType: 'log_node',
        entityId: id,
        batchId: batchId,
        previousSnapshot: _logNodeSnapshot(existing),
      );
      await _db.logNodeDao.updateLogNodeFields(
        id,
        LogNodesCompanion(
          deletedAtUtc: Value<int?>(now),
          source: Value<String>(_source),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
      return existing.copyWith(deletedAtUtc: Value<int?>(now));
    });

    if (deletedNode != null &&
        deletedNode.nodeKind == 'appointment' &&
        onAppointmentChanged != null) {
      await onAppointmentChanged!(deletedNode);
    }
  }

  // ---------------------------------------------------------------------------
  // Internal helpers
  // ---------------------------------------------------------------------------

  String _resolveLogicalDate({
    required String? logicalDate,
    required int occurredAtUtc,
    required int rolloverHour,
  }) {
    final trimmed = _normalizeOptionalString(logicalDate);
    if (trimmed != null) {
      return LogicalDate.parse(trimmed).toIsoString();
    }
    return LogicalDate.fromDateTime(
      DateTime.fromMillisecondsSinceEpoch(occurredAtUtc),
      rolloverHour: rolloverHour,
    ).toIsoString();
  }

  String? _normalizeOptionalString(String? raw) {
    if (raw == null) {
      return null;
    }
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Map<String, Object?> _schemaSnapshot(LogSchema row) => <String, Object?>{
        'id': row.id,
        'slug': row.slug,
        'name': row.name,
        'icon_key': row.iconKey,
        'node_kind': row.nodeKind,
        'current_version': row.currentVersion,
        'pinned_quick_add': row.pinnedQuickAdd,
        'quick_add_order': row.quickAddOrder,
        'prefill_last_values': row.prefillLastValues,
        'archived_at_utc': row.archivedAtUtc,
        'source': row.source,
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
