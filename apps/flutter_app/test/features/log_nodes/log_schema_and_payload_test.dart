import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/core/db/app_database.dart';
import 'package:lifeos_app/core/quick_add/quick_add_deeplink.dart';
import 'package:lifeos_app/features/log_nodes/domain/log_payload_validator.dart';
import 'package:lifeos_app/features/log_nodes/domain/log_schema_models.dart';
import 'package:lifeos_app/features/log_nodes/domain/log_summary_formatter.dart';
import 'package:lifeos_app/features/log_nodes/domain/prefill_engine.dart';
import 'package:lifeos_app/features/log_nodes/domain/starter_log_schemas.dart';

void main() {
  group('Starter log schema contracts', () {
    test('all 4 shared_contracts JSON files parse and match Dart starter seeds', () {
      for (final seed in kStarterLogSchemaSeeds) {
        final file = File(
          '../../packages/shared_contracts/starter_log_schemas/${seed.slug}.json',
        );
        expect(
          file.existsSync(),
          isTrue,
          reason: 'Expected starter schema JSON at ${file.path}',
        );
        final decoded =
            jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
        expect(decoded['slug'], seed.slug);
        expect(decoded['name'], seed.name);
        expect(decoded['icon_key'], seed.iconKey);
        expect(decoded['node_kind'], seed.nodeKind.dbValue);
        expect(decoded['pinned_quick_add'], seed.pinnedQuickAdd);
        expect(decoded['quick_add_order'], seed.quickAddOrder);
        expect(decoded['prefill_last_values'], seed.prefillLastValues);
        final parsedDef = LogSchemaDefinition.fromJson(
          decoded['definition']! as Map<String, Object?>,
        );
        expect(parsedDef, seed.definition);
        expect(parsedDef.validate(), isNull);
      }
    });

    test('slug and field key normalization produce valid snake_case identifiers', () {
      expect(normalizeSchemaSlug('Coffee & Focus!'), 'coffee_focus');
      expect(normalizeSchemaSlug('2nd Run Log'), 'schema_2nd_run_log');
      expect(normalizeSchemaSlug('   '), 'schema');
      expect(normalizeFieldKey('Heart Rate (bpm)'), 'heart_rate_bpm');
      expect(normalizeFieldKey('10K Time'), 'field_10k_time');
    });
  });

  group('validateAndNormalizePayload', () {
    const allTypesDef = LogSchemaDefinition(
      fields: <LogFieldDefinition>[
        LogFieldDefinition(
          key: 'count_val',
          label: 'Count',
          type: LogFieldType.number,
          min: 1,
          max: 10,
          required: true,
        ),
        LogFieldDefinition(
          key: 'weight',
          label: 'Weight',
          type: LogFieldType.unitNumber,
          unit: 'lb',
          units: <String>['lb', 'kg'],
          min: 0,
        ),
        LogFieldDefinition(
          key: 'title_txt',
          label: 'Title',
          type: LogFieldType.text,
          required: true,
        ),
        LogFieldDefinition(
          key: 'details',
          label: 'Details',
          type: LogFieldType.longText,
        ),
        LogFieldDefinition(
          key: 'flag',
          label: 'Flag',
          type: LogFieldType.boolean,
        ),
        LogFieldDefinition(
          key: 'mood',
          label: 'Mood',
          type: LogFieldType.rating,
          min: 1,
          max: 5,
        ),
        LogFieldDefinition(
          key: 'kind',
          label: 'Kind',
          type: LogFieldType.select,
          options: <String>['A', 'B'],
        ),
        LogFieldDefinition(
          key: 'tags',
          label: 'Tags',
          type: LogFieldType.multiSelect,
          options: <String>['One', 'Two'],
          allowCustomOption: true,
        ),
        LogFieldDefinition(
          key: 'duration',
          label: 'Duration',
          type: LogFieldType.durationMin,
          min: 1,
          max: 180,
        ),
        LogFieldDefinition(
          key: 'start_time',
          label: 'Start Time',
          type: LogFieldType.timeOfDay,
        ),
        LogFieldDefinition(
          key: 'target_date',
          label: 'Target Date',
          type: LogFieldType.date,
        ),
        LogFieldDefinition(
          key: 'items',
          label: 'Items',
          type: LogFieldType.repeatableGroup,
          subFields: <LogFieldDefinition>[
            LogFieldDefinition(
              key: 'name',
              label: 'Name',
              type: LogFieldType.text,
              required: true,
            ),
            LogFieldDefinition(
              key: 'reps',
              label: 'Reps',
              type: LogFieldType.number,
              min: 1,
            ),
          ],
        ),
        LogFieldDefinition(
          key: 'old_note',
          label: 'Old Note',
          type: LogFieldType.text,
          required: true,
          deprecated: true,
        ),
      ],
    );

    test('validates and normalizes all 12 canonical field types', () {
      final result = validateAndNormalizePayload(
        allTypesDef,
        <String, Object?>{
          'count_val': '5',
          'weight': 45,
          'title_txt': '  Morning set  ',
          'details': '  Feeling strong  ',
          'flag': true,
          'mood': 4,
          'kind': 'A',
          'tags': <String>['One', 'Custom', 'one', '  '],
          'duration': 45,
          'start_time': '08:30',
          'target_date': '2026-12-24',
          'items': <Map<String, Object?>>[
            <String, Object?>{'name': '  Squat ', 'reps': '10'},
          ],
          'old_note': 'legacy value',
          'unknown_v0_key': 99,
        },
      );

      expect(result.isValid, isTrue, reason: result.fieldErrors.toString());
      expect(result.normalizedPayload['count_val'], 5);
      expect(result.normalizedPayload['weight'], {'value': 45, 'unit': 'lb'});
      expect(result.normalizedPayload['title_txt'], 'Morning set');
      expect(result.normalizedPayload['details'], 'Feeling strong');
      expect(result.normalizedPayload['flag'], isTrue);
      expect(result.normalizedPayload['mood'], 4);
      expect(result.normalizedPayload['kind'], 'A');
      expect(result.normalizedPayload['tags'], ['One', 'Custom', 'one']);
      expect(result.normalizedPayload['duration'], 45);
      expect(result.normalizedPayload['start_time'], '08:30');
      expect(result.normalizedPayload['target_date'], '2026-12-24');
      expect(result.normalizedPayload['items'], [
        {'name': 'Squat', 'reps': 10},
      ]);
      // Deprecated & unknown historical keys preserved untouched.
      expect(result.normalizedPayload['old_note'], 'legacy value');
      expect(result.normalizedPayload['unknown_v0_key'], 99);
    });

    test('reports clear validation errors across invalid types and bounds', () {
      final result = validateAndNormalizePayload(
        allTypesDef,
        <String, Object?>{
          'count_val': 99,
          'weight': {'value': -3, 'unit': 'kg'},
          'title_txt': '   ',
          'mood': 6,
          'kind': 'Disallowed',
          'duration': 0,
          'start_time': '25:99',
          'target_date': 'not-a-date',
          'items': <Map<String, Object?>>[
            <String, Object?>{'name': '', 'reps': 0},
          ],
        },
      );

      expect(result.isValid, isFalse);
      expect(result.fieldErrors.containsKey('count_val'), isTrue);
      expect(result.fieldErrors.containsKey('weight'), isTrue);
      expect(result.fieldErrors.containsKey('title_txt'), isTrue);
      expect(result.fieldErrors.containsKey('mood'), isTrue);
      expect(result.fieldErrors.containsKey('kind'), isTrue);
      expect(result.fieldErrors.containsKey('duration'), isTrue);
      expect(result.fieldErrors.containsKey('start_time'), isTrue);
      expect(result.fieldErrors.containsKey('target_date'), isTrue);
      expect(result.fieldErrors.containsKey('items[0].name'), isTrue);
      expect(result.fieldErrors.containsKey('items[0].reps'), isTrue);
      // Deprecated required field does not block saves.
      expect(result.fieldErrors.containsKey('old_note'), isFalse);
    });
  });

  group('Summary formatter, prefill engine & deep links', () {
    test('formatLogNodeSummary interpolates mustache segments and strips missing ones', () {
      expect(
        formatLogNodeSummary(
          definition: kStarterWorkoutDefinition,
          payload: <String, Object?>{
            'session_type': 'Strength',
            'duration_min': 48,
          },
        ),
        'Strength · 48 min',
      );
      expect(
        formatLogNodeSummary(
          definition: kStarterWorkoutDefinition,
          payload: <String, Object?>{
            'session_type': 'Running',
            'duration_min': 68,
            'distance_km': 12.5,
          },
        ),
        'Running · 68 min · 12.5 km',
      );
      expect(
        formatLogNodeSummary(
          definition: kStarterSleepDefinition,
          payload: const <String, Object?>{},
          fallbackNotes: 'Slept well after evening stretch.',
        ),
        'Slept well after evening stretch.',
      );
    });

    test('buildRepeatLastPrefill deep-copies active fields and skips encrypted nodes', () {
      final previous = LogNode(
        id: 'prev-1',
        schemaId: 'workout-1',
        schemaVersion: 1,
        nodeKind: 'log',
        logicalDate: '2026-12-23',
        occurredAtUtc: 1766500000000,
        isAllDay: false,
        timezoneOffsetMin: 0,
        status: 'logged',
        title: 'Push Day',
        payloadJson: jsonEncode(<String, Object?>{
          'session_type': 'Strength',
          'duration_min': 50,
          'legacy_removed': 'skip-me',
          'exercises': <Map<String, Object?>>[
            <String, Object?>{
              'exercise_name': 'Bench Press',
              'sets': 3,
              'reps': 8,
              'weight': <String, Object?>{'value': 135, 'unit': 'lb'},
            },
          ],
        }),
        notesMd: '',
        isPrivate: false,
        source: 'test',
        createdAtUtc: 1766500000000,
        updatedHlc: 'hlc',
      );

      final prefill = buildRepeatLastPrefill(
        currentDefinition: kStarterWorkoutDefinition,
        previousNode: previous,
      )!;

      expect(prefill.sourceLogicalDate, '2026-12-23');
      expect(prefill.sourceNodeId, 'prev-1');
      expect(prefill.prefilledKeys, {'session_type', 'duration_min', 'exercises'});
      expect(prefill.payload.containsKey('legacy_removed'), isFalse);

      // Mutating copied nested list/map must not throw or alter source semantics.
      final exercises =
          prefill.payload['exercises']! as List<Map<String, Object?>>;
      expect(exercises.single['exercise_name'], 'Bench Press');

      final encrypted = previous.copyWith(
        encryptedPayload: const Value('ciphertext'),
      );
      expect(
        buildRepeatLastPrefill(
          currentDefinition: kStarterWorkoutDefinition,
          previousNode: encrypted,
        ),
        isNull,
      );
    });

    test('extractRepeatableSuggestions deduplicates case-insensitively in recency order', () {
      final suggestions = extractRepeatableSuggestions(
        definition: kStarterWorkoutDefinition,
        recentPayloadJsons: <String>[
          jsonEncode(<String, Object?>{
            'exercises': <Map<String, Object?>>[
              <String, Object?>{'exercise_name': 'Kettlebell Press'},
              <String, Object?>{'exercise_name': 'Goblet Squat'},
            ],
          }),
          jsonEncode(<String, Object?>{
            'exercises': <Map<String, Object?>>[
              <String, Object?>{'exercise_name': 'kettlebell press'},
              <String, Object?>{'exercise_name': 'Pull-Ups'},
            ],
          }),
        ],
      );

      expect(
        suggestions['exercises.exercise_name'],
        <String>['Kettlebell Press', 'Goblet Squat', 'Pull-Ups'],
      );
    });

    test('QuickAddRoute parses Android scheme and web PWA query links', () {
      expect(QuickAddRoute.tryParse('lifeos://quick-add'), const QuickAddRoute());
      expect(
        QuickAddRoute.tryParse('lifeos://quick-add?schema=Workout'),
        const QuickAddRoute(schemaSlug: 'workout'),
      );
      expect(
        QuickAddRoute.tryParse('https://sulyvahnn.github.io/lifeos/?quick_add=1'),
        const QuickAddRoute(),
      );
      expect(
        QuickAddRoute.tryParse('https://sulyvahnn.github.io/lifeos/?quick_add=sleep'),
        const QuickAddRoute(schemaSlug: 'sleep'),
      );
      expect(
        QuickAddRoute.tryParse('https://sulyvahnn.github.io/lifeos/'),
        isNull,
      );
      expect(QuickAddRoute.tryParse(''), isNull);
    });
  });
}
