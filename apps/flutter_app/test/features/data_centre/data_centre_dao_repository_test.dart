import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/core/db/app_database.dart';
import 'package:lifeos_app/core/sync/change_log_writer.dart';
import 'package:lifeos_app/core/sync/hlc.dart';
import 'package:lifeos_app/core/sync/uuid_v7.dart';
import 'package:lifeos_app/features/data_centre/application/data_centre_repository.dart';
import 'package:lifeos_app/features/data_centre/domain/saved_view_models.dart';
import 'package:lifeos_app/features/data_centre/domain/table_engine.dart';
import 'package:lifeos_app/features/log_nodes/application/log_node_repository.dart';
import 'package:lifeos_app/features/log_nodes/domain/log_schema_models.dart';

void main() {
  late AppDatabase db;
  late DateTime fixedNow;
  late HlcClock clock;
  late UuidV7 uuid;
  late ChangeLogWriter writer;
  late LogNodeRepository logRepo;
  late DataCentreRepository dataRepo;
  late List<LogNode> apptHookCalls;

  setUp(() async {
    fixedNow = DateTime.utc(2026, 12, 24, 12);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    clock = HlcClock(
      nodeId: 'test-device',
      nowMs: () => fixedNow.millisecondsSinceEpoch,
    );
    uuid = UuidV7(nowMs: () => fixedNow.millisecondsSinceEpoch);
    writer = ChangeLogWriter(dao: db.changeLogDao, clock: clock, uuidV7: uuid);
    apptHookCalls = <LogNode>[];
    logRepo = LogNodeRepository(
      db: db,
      changeLogWriter: writer,
      uuidV7: uuid,
      nowMs: () => fixedNow.millisecondsSinceEpoch,
    );
    dataRepo = DataCentreRepository(
      db: db,
      changeLogWriter: writer,
      uuidV7: uuid,
      nowMs: () => fixedNow.millisecondsSinceEpoch,
      onAppointmentChanged: (node) async => apptHookCalls.add(node),
    );
    await logRepo.ensureStarterSchemasSeeded();
  });

  tearDown(() async {
    await db.close();
  });

  test('SavedViews CRUD, reorder, and soft-delete emit change_log snapshots', () async {
    final v1 = await dataRepo.createSavedView(
      name: 'Sleep Line',
      kind: SavedViewKind.chart,
      configJson: const ChartViewConfig(schemaSlug: 'sleep').toJsonString(),
    );
    final v2 = await dataRepo.createSavedView(
      name: 'Workout Table',
      kind: SavedViewKind.table,
      configJson: const TableViewConfig(schemaSlug: 'workout').toJsonString(),
    );
    expect((await db.dataCentreDao.getSavedViews()).map((v) => v.id), [v1.id, v2.id]);

    final renamed = await dataRepo.updateSavedView(id: v1.id, name: 'Sleep Trend');
    expect(renamed.name, 'Sleep Trend');

    await dataRepo.reorderSavedViews([v2.id, v1.id]);
    expect((await db.dataCentreDao.getSavedViews()).map((v) => v.id), [v2.id, v1.id]);

    await dataRepo.softDeleteSavedView(v2.id);
    expect((await db.dataCentreDao.getSavedViews()).map((v) => v.id), [v1.id]);

    final logs = await db.changeLogDao.getUnsynced();
    final viewLogs = logs.where((l) => l.entityType == 'saved_view').toList();
    expect(viewLogs.any((l) => l.op == 'delete' && l.entityId == v2.id), isTrue);
    expect(viewLogs.any((l) => l.previousSnapshotJson != null), isTrue);
  });

  test('patchLogNodeCell updates fixed and payload fields, enforces validation, guards encrypted, and fires appt hook', () async {
    final sleepSchema = (await db.logNodeDao.getSchemaBySlug('sleep'))!;
    final apptSchema = (await db.logNodeDao.getSchemaBySlug('appointment'))!;

    final sleepNode = await logRepo.createLogNode(
      schemaId: sleepSchema.id,
      logicalDate: '2026-12-24',
      title: 'Initial Sleep',
      payload: const {'duration_hrs': 7.5, 'quality': 4},
    );

    final patchedTitle = await dataRepo.patchLogNodeCell(
      logNodeId: sleepNode.id,
      columnKey: kColTitle,
      newValue: 'Deep Sleep',
    );
    expect(patchedTitle.title, 'Deep Sleep');

    final patchedPrivate = await dataRepo.patchLogNodeCell(
      logNodeId: sleepNode.id,
      columnKey: kColPrivate,
      newValue: true,
    );
    expect(patchedPrivate.isPrivate, isTrue);

    final patchedPayload = await dataRepo.patchLogNodeCell(
      logNodeId: sleepNode.id,
      columnKey: 'duration_hrs',
      newValue: '8.25',
    );
    expect(patchedPayload.payloadJson, contains('8.25'));

    // Validation error rejects out-of-range rating without mutating DB.
    await expectLater(
      () => dataRepo.patchLogNodeCell(
        logNodeId: sleepNode.id,
        columnKey: 'quality',
        newValue: '9',
      ),
      throwsA(isA<LogPayloadValidationException>()),
    );

    // Encrypted guard blocks inline edits.
    await db.logNodeDao.updateLogNodeFields(
      sleepNode.id,
      const LogNodesCompanion(encryptedPayload: Value('ciphertext')),
    );
    await expectLater(
      () => dataRepo.patchLogNodeCell(
        logNodeId: sleepNode.id,
        columnKey: kColTitle,
        newValue: 'Blocked',
      ),
      throwsA(isA<StateError>()),
    );

    // Appointment date edit triggers onAppointmentChanged.
    final apptNode = await logRepo.createLogNode(
      schemaId: apptSchema.id,
      logicalDate: '2026-12-28',
      title: 'Dentist',
      payload: const {'category': 'Health'},
    );
    await dataRepo.patchLogNodeCell(
      logNodeId: apptNode.id,
      columnKey: kColLogicalDate,
      newValue: '2026-12-30',
    );
    expect(apptHookCalls.length, 1);
    expect(apptHookCalls.single.logicalDate, '2026-12-30');
  });

  test('bulk mutations share single batchId and deduplicate goal links', () async {
    final sleepSchema = (await db.logNodeDao.getSchemaBySlug('sleep'))!;
    final n1 = await logRepo.createLogNode(
      schemaId: sleepSchema.id,
      logicalDate: '2026-12-20',
      payload: const {'duration_hrs': 7, 'quality': 4},
    );
    final n2 = await logRepo.createLogNode(
      schemaId: sleepSchema.id,
      logicalDate: '2026-12-21',
      payload: const {'duration_hrs': 8, 'quality': 5},
    );
    final ids = {n1.id, n2.id};

    // Seed region & goal for bulk link test.
    final hlc = clock.tick().serialize();
    await db.into(db.atlasRegions).insert(
          AtlasRegionsCompanion.insert(
            id: 'r1',
            name: 'Health',
            updatedHlc: hlc,
          ),
        );
    await db.into(db.atlasGoals).insert(
          AtlasGoalsCompanion.insert(
            id: 'g1',
            regionId: 'r1',
            title: 'Sleep Well',
            updatedHlc: hlc,
          ),
        );

    expect(await dataRepo.bulkUpdateStatus(ids, LogNodeStatus.completed), 2);
    expect(await dataRepo.bulkSetPrivacy(ids, isPrivate: true), 2);
    expect(await dataRepo.bulkShiftLogicalDate(ids, deltaDays: 2), 2);
    expect((await db.logNodeDao.getLogNodeById(n1.id))!.logicalDate, '2026-12-22');

    // First bulk link creates 2 links; re-running creates 0 (deduped).
    expect(await dataRepo.bulkLinkToGoal(ids, 'g1'), 2);
    expect(await dataRepo.bulkLinkToGoal(ids, 'g1'), 0);

    // Check single batchId for bulkSetPrivacy.
    final unsynced = await db.changeLogDao.getUnsynced();
    final privacyLogs = unsynced
        .where((e) => e.entityType == 'log_node' && e.fieldDeltasJson.contains('is_private'))
        .toList();
    final privacyBatchIds = privacyLogs
        .where((e) => e.op == 'upsert' && ids.contains(e.entityId))
        .map((e) => e.batchId)
        .toSet();
    // Creation logs + single privacy batch = at most 3 distinct batchIds; the last 2 belong to one batch.
    final lastTwoPrivacy = privacyLogs.sublist(privacyLogs.length - 2);
    expect(lastTwoPrivacy.first.batchId, lastTwoPrivacy.last.batchId);
    expect(privacyBatchIds.length, greaterThanOrEqualTo(1));

    // Bulk soft-delete removes both nodes and their entity links.
    expect(await dataRepo.bulkSoftDeleteLogNodes(ids), 2);
    expect(await db.logNodeDao.getLogNodeById(n1.id), isNull);
    expect(await db.logNodeDao.getLogNodeById(n2.id), isNull);
    expect(await db.dataCentreDao.getLiveLinksForLogNodes([n1.id, n2.id]), isEmpty);
  });
}
