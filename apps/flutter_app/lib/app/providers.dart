import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/db/app_database.dart';
import '../core/sync/change_log_writer.dart';
import '../core/sync/hlc.dart';
import '../core/sync/uuid_v7.dart';
import '../core/updates/android_apk_installer.dart';
import '../core/updates/github_release_updater.dart';
import '../features/settings/application/app_update_controller.dart';

enum LifeOsTab {
  today,
  atlas,
  plan,
  data,
}

const String kPrefThemeMode = 'theme_mode';
const String kPrefDayRolloverHour = 'day_rollover_hour';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final uuidV7Provider = Provider<UuidV7>((ref) => UuidV7());

final hlcClockProvider = Provider<HlcClock>(
  (ref) => HlcClock(nodeId: 'local-device'),
);

final changeLogWriterProvider = Provider<ChangeLogWriter>((ref) {
  return ChangeLogWriter(
    dao: ref.watch(appDatabaseProvider).changeLogDao,
    clock: ref.watch(hlcClockProvider),
    uuidV7: ref.watch(uuidV7Provider),
  );
});

class SelectedTabNotifier extends Notifier<LifeOsTab> {
  @override
  LifeOsTab build() => LifeOsTab.today;

  void select(LifeOsTab tab) => state = tab;
}

final selectedTabProvider = NotifierProvider<SelectedTabNotifier, LifeOsTab>(
  SelectedTabNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  bool _hasLocalOverride = false;

  @override
  ThemeMode build() {
    _hasLocalOverride = false;
    unawaited(_loadPersisted());
    return ThemeMode.system;
  }

  Future<void> _loadPersisted() async {
    final raw = await ref
        .read(appDatabaseProvider)
        .preferencesDao
        .getValue(kPrefThemeMode);
    if (!ref.mounted || _hasLocalOverride || raw == null) {
      return;
    }
    state = _decodeThemeMode(raw);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _hasLocalOverride = true;
    state = mode;
    await ref
        .read(appDatabaseProvider)
        .preferencesDao
        .setValue(kPrefThemeMode, _encodeThemeMode(mode));
  }

  static ThemeMode _decodeThemeMode(String raw) {
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  static String _encodeThemeMode(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class DayRolloverHourNotifier extends Notifier<int> {
  bool _hasLocalOverride = false;

  @override
  int build() {
    _hasLocalOverride = false;
    unawaited(_loadPersisted());
    return 0;
  }

  Future<void> _loadPersisted() async {
    final raw = await ref
        .read(appDatabaseProvider)
        .preferencesDao
        .getValue(kPrefDayRolloverHour);
    if (!ref.mounted || _hasLocalOverride || raw == null) {
      return;
    }
    final parsed = int.tryParse(raw);
    if (parsed != null && parsed >= 0 && parsed <= 11) {
      state = parsed;
    }
  }

  Future<void> setRolloverHour(int hour) async {
    RangeError.checkValueInInterval(hour, 0, 11, 'hour');
    _hasLocalOverride = true;
    state = hour;
    await ref
        .read(appDatabaseProvider)
        .preferencesDao
        .setValue(kPrefDayRolloverHour, hour.toString());
  }
}

final dayRolloverHourProvider = NotifierProvider<DayRolloverHourNotifier, int>(
  DayRolloverHourNotifier.new,
);

final platformApkInstallerProvider = Provider<PlatformApkInstaller>(
  (ref) => AndroidApkInstaller(),
);

final githubReleaseUpdaterProvider = Provider<GitHubReleaseUpdater>((ref) {
  return GitHubReleaseUpdater(
    installer: ref.watch(platformApkInstallerProvider),
  );
});

final appUpdateProvider = NotifierProvider<AppUpdateController, AppUpdateState>(
  AppUpdateController.new,
);
