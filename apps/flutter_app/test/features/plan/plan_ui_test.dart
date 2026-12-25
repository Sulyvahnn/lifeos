import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/app/app.dart';
import 'package:lifeos_app/app/providers.dart';
import 'package:lifeos_app/core/db/app_database.dart';
import 'package:lifeos_app/core/notifications/notification_models.dart';
import 'package:lifeos_app/core/notifications/notification_platform.dart';
import 'package:lifeos_app/core/photos/photo_link_provider.dart';
import 'package:lifeos_app/core/photos/photo_platform.dart';
import 'package:lifeos_app/core/sync/hlc.dart';
import 'package:lifeos_app/features/atlas/application/atlas_providers.dart';
import 'package:lifeos_app/features/plan/application/plan_providers.dart';
import 'package:material_ui/material_ui.dart';

class _FakePhotoPlatform implements PhotoPlatformBridge {
  final List<String> openedUrls = <String>[];

  @override
  bool get supportsDeviceMediaStore => false;

  @override
  Future<bool> openExternalUrl(String url) async {
    openedUrls.add(url);
    return true;
  }

  @override
  Future<bool> hasPhotoPermission() async => false;

  @override
  Future<bool> requestPhotoPermission() async => false;

  @override
  Future<List<DevicePhotoItem>> queryMediaStoreByDate({
    required int startMs,
    required int endMs,
  }) async =>
      const <DevicePhotoItem>[];

  @override
  Future<bool> openContentUri(String contentUri) async => false;
}

class _NoopNotificationPlatform implements NotificationPlatformBridge {
  final List<ScheduledAlarmPayload> scheduled = <ScheduledAlarmPayload>[];

  @override
  bool get isSupported => false;

  @override
  Future<bool> hasNotificationPermission() async => false;

  @override
  Future<bool> requestNotificationPermission() async => false;

  @override
  Future<bool> canScheduleExactAlarms() async => false;

  @override
  Future<bool> openExactAlarmSettings() async => false;

  @override
  Future<bool> scheduleAlarm(ScheduledAlarmPayload payload) async {
    scheduled.add(payload);
    return true;
  }

  @override
  Future<void> cancelAlarm(int notificationId) async {}

  @override
  Future<List<PendingNotificationAction>> consumePendingActions() async =>
      const <PendingNotificationAction>[];

  @override
  void listenForActions(void Function(PendingNotificationAction action) onAction) {}

  @override
  void dispose() {}
}

void main() {
  late AppDatabase db;
  late DateTime fixedNow;
  late _FakePhotoPlatform photoPlatform;
  late _NoopNotificationPlatform notifPlatform;

  setUp(() {
    fixedNow = DateTime.utc(2026, 12, 24, 12, 0);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    photoPlatform = _FakePhotoPlatform();
    notifPlatform = _NoopNotificationPlatform();
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildTestApp() {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        atlasClockProvider.overrideWithValue(() => fixedNow),
        photoPlatformProvider.overrideWithValue(photoPlatform),
        notificationPlatformProvider.overrideWithValue(notifPlatform),
      ],
      child: const LifeOsApp(),
    );
  }

  Future<void> disposeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  }

  testWidgets('Plan Calendar supports Month/Week/Agenda and See photos link', (
    tester,
  ) async {
    try {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final hlc = HlcClock(nodeId: 't', nowMs: () => fixedNow.millisecondsSinceEpoch)
          .tick()
          .serialize();
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'task-today-1',
              title: 'Prepare coffee beans',
              scheduledDate: const drift.Value('2026-12-24'),
              createdAtUtc: fixedNow.millisecondsSinceEpoch,
              updatedHlc: hlc,
            ),
          );

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Plan'));
      await tester.pumpAndSettle();

      expect(find.text('December 2026'), findsOneWidget);
      expect(find.text('Prepare coffee beans'), findsOneWidget);

      await tester.tap(find.byKey(const Key('plan_see_photos_button')));
      await tester.pumpAndSettle();
      expect(
        photoPlatform.openedUrls,
        ['https://photos.google.com/search/2026-12-24'],
      );

      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
      expect(find.text('2026-12-21 – 2026-12-27'), findsOneWidget);

      await tester.tap(find.text('Agenda'));
      await tester.pumpAndSettle();
      expect(find.text('Prepare coffee beans'), findsOneWidget);
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('Plan Tasks inline Inbox capture, filter chips, and Quick-Add recurring task flow', (
    tester,
  ) async {
    try {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Plan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tasks'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Inbox (0)'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('inbox_quick_add_field')),
        'Buy light bulbs',
      );
      await tester.tap(find.byKey(const Key('inbox_quick_add_button')));
      await tester.pumpAndSettle();

      expect(find.text('Inbox (1)'), findsOneWidget);
      await tester.tap(find.text('Inbox (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Buy light bulbs'), findsOneWidget);

      // Quick-Add -> Task -> create recurring Daily task with subtask.
      await tester.tap(find.byTooltip('Quick Add'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Task'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('task_title_field')),
        'Morning stretch',
      );
      final todayChip = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Today'),
      );
      await tester.ensureVisible(todayChip.last);
      await tester.tap(todayChip.last);
      await tester.pumpAndSettle();

      final dailyChip = find.text('Daily');
      await tester.ensureVisible(dailyChip);
      await tester.tap(dailyChip);
      await tester.pumpAndSettle();

      final subtaskField = find.byKey(const Key('task_subtask_input'));
      await tester.ensureVisible(subtaskField);
      await tester.enterText(subtaskField, 'Hamstrings');
      await tester.tap(find.byKey(const Key('task_subtask_add_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('task_save_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Today (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Morning stretch'), findsOneWidget);
      expect(find.byKey(const Key('inbox_quick_add_field')), findsNothing);

      // Complete recurring task -> spawns next occurrence in Upcoming!
      await tester.tap(find.byTooltip('Complete task'));
      await tester.pumpAndSettle();
      expect(find.text('Upcoming (1)'), findsOneWidget);

      // Toggle Show completed from the top-bar Filter sheet.
      await tester.tap(find.byKey(const Key('top_filter_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show completed'));
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.text('Filter Tasks'))).pop();
      await tester.pumpAndSettle();
      expect(find.text('Morning stretch'), findsOneWidget);
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('TodayTab Photos button, interactive task checkbox, Search task hit, and Settings prefs work', (
    tester,
  ) async {
    try {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final hlc = HlcClock(nodeId: 't', nowMs: () => fixedNow.millisecondsSinceEpoch)
          .tick()
          .serialize();
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'task-rolled-1',
              title: 'Send client quote',
              scheduledDate: const drift.Value('2026-12-22'),
              autoRollover: const drift.Value(true),
              createdAtUtc: fixedNow.millisecondsSinceEpoch,
              updatedHlc: hlc,
            ),
          );

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // TodayTab Photos button in slim top ribbon.
      await tester.tap(find.byKey(const Key('today_see_photos_button')));
      await tester.pumpAndSettle();
      expect(
        photoPlatform.openedUrls.last,
        'https://photos.google.com/search/2026-12-24',
      );

      // Rolled-over task appears directly in unified Today activity list.
      expect(find.text('Send client quote'), findsOneWidget);
      expect(find.text('Rolled over'), findsOneWidget);

      await tester.tap(find.byKey(const Key('today_task_checkbox_task-rolled-1')));
      await tester.pumpAndSettle();
      expect((await db.planDao.getTaskById('task-rolled-1'))!.status, 'done');

      // SearchSheet opens TaskEditorSheet on tap.
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'quote');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send client quote').last);
      await tester.pumpAndSettle();
      expect(find.text('Edit Task'), findsOneWidget);
      Navigator.of(tester.element(find.text('Edit Task'))).pop();
      await tester.pumpAndSettle();

      // Settings Daily Rhythm & Photos template persistence.
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      final morningSwitch = find.byKey(const Key('settings_morning_nudge_switch'));
      await tester.ensureVisible(morningSwitch);
      await tester.pumpAndSettle();
      await tester.tap(morningSwitch);
      await tester.pumpAndSettle();
      final eveningSwitch = find.byKey(const Key('settings_evening_nudge_switch'));
      await tester.ensureVisible(eveningSwitch);
      await tester.pumpAndSettle();
      await tester.tap(eveningSwitch);
      await tester.pumpAndSettle();

      final savedRhythm = DailyRhythmConfig.tryParseJson(
        await db.preferencesDao.getValue(kPrefDailyRhythmConfig),
      );
      expect(savedRhythm.morningEnabled, isTrue);
      expect(savedRhythm.eveningEnabled, isTrue);

      final photoDropdown = find.byKey(const Key('settings_photo_template_dropdown'));
      await tester.ensureVisible(photoDropdown);
      await tester.pumpAndSettle();
      await tester.tap(photoDropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('MMMM D, YYYY').last);
      await tester.pumpAndSettle();
      expect(
        await db.preferencesDao.getValue(kPrefGooglePhotosDateTemplate),
        'MMMM D, YYYY',
      );
    } finally {
      await disposeApp(tester);
    }
  });
}
