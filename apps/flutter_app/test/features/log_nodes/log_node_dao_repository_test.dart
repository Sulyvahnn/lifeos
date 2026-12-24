import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/core/db/app_database.dart';
import 'package:lifeos_app/core/sync/change_log_writer.dart';
import 'package:lifeos_app/core/sync/hlc.dart';
import 'package:lifeos_app/core/sync/uuid_v7.dart';
import 'package:lifeos_app/features/atlas/domain/atlas_models.dart';
import 'package:lifeos_app/features/log_nodes/application/log_node_repository.dart';
import 'package:lifeos_app/features/log_nodes/domain/log_schema_models.dart';

void main() {
  late AppDatabase db;
  late DateTime fixedNow;
  late HlcClock clock;
  late UuidV7 uuidV7;
  late ChangeLogWriter writer;
  late LogNodeRepository repo;

  setUp(() {
    fixedNow = DateTime.utc(2026, 12, 24, 12);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    clock = HlcClock(
      nodeId: 'test-device',
      nowMs: () => fixedNow.millisecondsSinceEpoch,
    );
    uuidV7 = UuidV7(nowMs: () => fixedNow.millisecondsSinceEpoch);
    writer = ChangeLogWriter(
      dao: db.changeLogDao,
      clock: clock,
      uuidV7: uuidV7,
      defaultSource: 'test-client',
    );
    repo = LogNodeRepository(
      db: db,
      changeLogWriter: writer,
      uuidV7: uuidV7,
      nowMs: () => fixedNow.millisecondsSinceEpoch,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('ensureStarterSchemasSeeded is idempotent and honors user deletion until forced', () async {
    expect(await repo.ensureStarterSchemasSeeded(), 4);
    final firstSchemas = await db.logNodeDao.getSchemas();
    expect(
      firstSchemas.map((s) => s.slug).toList(),
      <String>['sleep', 'workout', 'appointment', 'life_event'],
    );

    // Second launch does nothing.
    expect(await repo.ensureStarterSchemasSeeded(), 0);

    // Deleting a starter schema keeps it deleted across restarts.
    final sleep = firstSchemas.firstWhere((s) => s.slug == 'sleep');
    await repo.softDeleteSchema(sleep.id);
    expect(await repo.ensureStarterSchemasSeeded(), 0);
    expect(await db.logNodeDao.getSchemaBySlug('sleep'), isNull);

    // Restoring with force: true brings it back.
    expect(await repo.ensureStarterSchemasSeeded(force: true), 1);
    expect(await db.logNodeDao.getSchemaBySlug('sleep'), isNotNull);
  });

  test('updateSchema enforces field-key immutability, deprecates removed fields, and validates historical nodes on pinned v1', () async {
    final created = await repo.createSchema(
      slug: 'caffeine',
      name: 'Caffeine',
      iconKey: 'local_cafe',
      pinnedQuickAdd: true,
      definition: const LogSchemaDefinition(
        defaultChartMetric: 'cups',
        aggregation: MetricAggregation.sum,
        fields: <LogFieldDefinition>[
          LogFieldDefinition(
            key: 'cups',
            label: 'Cups',
            type: LogFieldType.number,
            min: 0,
            max: 12,
            required: true,
          ),
          LogFieldDefinition(
            key: 'source_drink',
            label: 'Drink',
            type: LogFieldType.select,
            options: <String>['Coffee', 'Tea'],
            required: true,
          ),
          LogFieldDefinition(
            key: 'shots',
            label: 'Shots',
            type: LogFieldType.repeatableGroup,
            subFields: <LogFieldDefinition>[
              LogFieldDefinition(
                key: 'origin',
                label: 'Origin',
                type: LogFieldType.text,
                required: true,
              ),
              LogFieldDefinition(
                key: 'grams',
                label: 'Grams',
                type: LogFieldType.number,
              ),
            ],
          ),
        ],
      ),
    );

    final v1Node = await repo.createLogNode(
      schemaId: created.id,
      logicalDate: '2026-12-20',
      payload: const <String, Object?>{
        'cups': 2,
        'source_drink': 'Coffee',
        'shots': <Map<String, Object?>>[
          <String, Object?>{'origin': 'Ethiopia', 'grams': 18},
        ],
      },
    );
    expect(v1Node.schemaVersion, 1);

    // Changing existing field type must throw ArgumentError.
    await expectLater(
      repo.updateSchema(
        id: created.id,
        name: 'Caffeine',
        iconKey: 'local_cafe',
        nodeKind: LogNodeKind.log,
        pinnedQuickAdd: true,
        prefillLastValues: false,
        definition: const LogSchemaDefinition(
          fields: <LogFieldDefinition>[
            LogFieldDefinition(
              key: 'cups',
              label: 'Cups',
              type: LogFieldType.text,
            ),
          ],
        ),
      ),
      throwsA(isA<ArgumentError>()),
    );

    // Changing sub-field type must throw ArgumentError.
    await expectLater(
      repo.updateSchema(
        id: created.id,
        name: 'Caffeine',
        iconKey: 'local_cafe',
        nodeKind: LogNodeKind.log,
        pinnedQuickAdd: true,
        prefillLastValues: false,
        definition: const LogSchemaDefinition(
          fields: <LogFieldDefinition>[
            LogFieldDefinition(
              key: 'cups',
              label: 'Cups',
              type: LogFieldType.number,
            ),
            LogFieldDefinition(
              key: 'shots',
              label: 'Shots',
              type: LogFieldType.repeatableGroup,
              subFields: <LogFieldDefinition>[
                LogFieldDefinition(
                  key: 'origin',
                  label: 'Origin',
                  type: LogFieldType.number,
                ),
              ],
            ),
          ],
        ),
      ),
      throwsA(isA<ArgumentError>()),
    );

    // Omitting `source_drink` and sub-field `grams` creates v2 with deprecated flags.
    final nextVersion = await repo.updateSchema(
      id: created.id,
      name: 'Coffee & Focus',
      iconKey: 'local_cafe',
      nodeKind: LogNodeKind.log,
      pinnedQuickAdd: true,
      prefillLastValues: true,
      definition: const LogSchemaDefinition(
        fields: <LogFieldDefinition>[
          LogFieldDefinition(
            key: 'cups',
            label: 'Cups',
            type: LogFieldType.number,
            min: 0,
            max: 12,
            required: true,
          ),
          LogFieldDefinition(
            key: 'after_2pm',
            label: 'After 2 PM',
            type: LogFieldType.boolean,
            required: true,
          ),
          LogFieldDefinition(
            key: 'shots',
            label: 'Shots',
            type: LogFieldType.repeatableGroup,
            subFields: <LogFieldDefinition>[
              LogFieldDefinition(
                key: 'origin',
                label: 'Origin',
                type: LogFieldType.text,
                required: true,
              ),
            ],
          ),
        ],
      ),
    );
    expect(nextVersion, 2);

    final v2Row = (await db.logNodeDao.getSchemaVersion(created.id, 2))!;
    final v2Def = LogSchemaDefinition.tryParseJson(v2Row.definitionJson)!;
    final deprecatedDrink = v2Def.fieldByKey('source_drink')!;
    expect(deprecatedDrink.deprecated, isTrue);
    expect(deprecatedDrink.required, isFalse);
    final shotsSub = v2Def.fieldByKey('shots')!.subFields!;
    final deprecatedGrams = shotsSub.firstWhere((s) => s.key == 'grams');
    expect(deprecatedGrams.deprecated, isTrue);

    // New v2 node enforces v2 required `after_2pm`.
    await expectLater(
      repo.createLogNode(
        schemaId: created.id,
        payload: const <String, Object?>{'cups': 1},
      ),
      throwsA(isA<LogPayloadValidationException>()),
    );

    // Updating historical v1 node validates against pinned v1 (no `after_2pm`
    // required, keeps `source_drink: 'Coffee'` valid).
    await repo.updateLogNode(
      id: v1Node.id,
      logicalDate: '2026-12-20',
      status: LogNodeStatus.logged,
      payload: const <String, Object?>{
        'cups': 3,
        'source_drink': 'Coffee',
      },
      isPrivate: false,
      linkedGoalIds: const <String>{},
    );
    final reloaded = (await db.logNodeDao.getLogNodeById(v1Node.id))!;
    expect(reloaded.schemaVersion, 1);
    expect(reloaded.payloadJson, contains('"cups":3'));
    expect(reloaded.payloadJson, contains('"source_drink":"Coffee"'));
  });

  test('appointments, entity_links reconcile/cascade, FTS5 privacy, and change_log entries work atomically', () async {
    await repo.ensureStarterSchemasSeeded();
    final apptSchema = (await db.logNodeDao.getSchemaBySlug('appointment'))!;

    final hlc = clock.tick().serialize();
    await db.into(db.atlasRegions).insert(
          AtlasRegionsCompanion.insert(
            id: 'reg-1',
            name: 'Career',
            updatedHlc: hlc,
          ),
        );
    await db.into(db.atlasGoals).insert(
          AtlasGoalsCompanion.insert(
            id: 'goal-1',
            regionId: 'reg-1',
            title: 'Transit Signoff',
            updatedHlc: hlc,
          ),
        );
    await db.into(db.atlasGoals).insert(
          AtlasGoalsCompanion.insert(
            id: 'goal-2',
            regionId: 'reg-1',
            title: 'Clinic Checkup',
            updatedHlc: hlc,
          ),
        );

    final futureAppt = await repo.createLogNode(
      schemaId: apptSchema.id,
      title: 'Board Design Review',
      logicalDate: '2026-12-28',
      occurredAtUtc: DateTime.utc(2026, 12, 28, 10).millisecondsSinceEpoch,
      payload: const <String, Object?>{
        'location': 'City Hall',
        'category': 'Work',
      },
      reminderOffsetsMin: const <int>[-15, -60, -15],
      linkedGoalIds: const <String>{'goal-1'},
      isPrivate: false,
    );
    expect(futureAppt.nodeKind, 'appointment');
    expect(futureAppt.status, 'scheduled');
    expect(futureAppt.reminderOffsetsJson, '[-60,-15]');

    final privateAppt = await repo.createLogNode(
      schemaId: apptSchema.id,
      title: 'Private Specialist Visit',
      logicalDate: '2026-12-29',
      occurredAtUtc: DateTime.utc(2026, 12, 29, 11).millisecondsSinceEpoch,
      payload: const <String, Object?>{'category': 'Health'},
      isPrivate: true,
    );

    final upcoming = await db.logNodeDao.watchUpcomingAppointments('2026-12-24').first;
    expect(upcoming.map((n) => n.id), <String>[futureAppt.id, privateAppt.id]);

    // FTS5 privacy filtering.
    expect(await db.searchDao.search('Specialist', includePrivate: false), isEmpty);
    expect(await db.searchDao.search('Specialist', includePrivate: true), isNotEmpty);
    expect(await db.searchDao.search('Board', includePrivate: false), isNotEmpty);

    // Reconciling links removes goal-1 and adds goal-2.
    await repo.updateLogNode(
      id: futureAppt.id,
      title: 'Board Design Review',
      logicalDate: '2026-12-28',
      status: LogNodeStatus.scheduled,
      payload: const <String, Object?>{
        'location': 'City Hall',
        'category': 'Work',
      },
      reminderOffsetsMin: const <int>[-30],
      isPrivate: false,
      linkedGoalIds: const <String>{'goal-2'},
    );
    final linksAfterUpdate = await db.logNodeDao.getLinksForLogNode(futureAppt.id);
    expect(linksAfterUpdate.map((l) => l.targetId), <String>['goal-2']);

    // Completing removes from upcoming appointments stream.
    await repo.setLogNodeStatus(futureAppt.id, LogNodeStatus.completed);
    final afterComplete =
        await db.logNodeDao.watchUpcomingAppointments('2026-12-24').first;
    expect(afterComplete.map((n) => n.id), <String>[privateAppt.id]);

    // Soft-deleting cascades to entity_links.
    await repo.softDeleteLogNode(futureAppt.id);
    expect(await db.logNodeDao.getLogNodeById(futureAppt.id), isNull);
    expect(await db.logNodeDao.getLinksForLogNode(futureAppt.id), isEmpty);

    // All mutations emitted canonical change_log records.
    final unsynced = await db.changeLogDao.getUnsynced();
    expect(
      unsynced.map((e) => e.entityType).toSet(),
      containsAll(<String>{'log_schema', 'log_schema_version', 'log_node', 'entity_link'}),
    );
  });
}
