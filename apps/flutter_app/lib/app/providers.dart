import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/db/app_database.dart';
import '../core/sync/change_log_writer.dart';
import '../core/sync/hlc.dart';
import '../core/sync/uuid_v7.dart';
import '../core/updates/app_updater.dart';
import '../core/updates/updater_factory.dart';
import '../core/updates/web_update_reloader.dart';
import '../features/settings/application/app_update_controller.dart';

enum LifeOsTab {
  today,
  plan,
  atlas,
  data,
}

const String kPrefThemeMode = 'theme_mode';
const String kPrefDayRolloverHour = 'day_rollover_hour';
const String kPrefProfileName = 'profile_name';
const String kPrefProfileBirthdate = 'profile_birthdate';
const String kPrefProfileBio = 'profile_bio';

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

class AtlasEditModeNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;

  void setEditing(bool editing) => state = editing;
}

final atlasEditModeProvider = NotifierProvider<AtlasEditModeNotifier, bool>(
  AtlasEditModeNotifier.new,
);

class LogTypesEditModeNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;

  void setEditing(bool editing) => state = editing;
}

final logTypesEditModeProvider =
    NotifierProvider<LogTypesEditModeNotifier, bool>(
  LogTypesEditModeNotifier.new,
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

class ProfileNameNotifier extends Notifier<String?> {
  bool _hasLocalOverride = false;

  @override
  String? build() {
    _hasLocalOverride = false;
    unawaited(_loadPersisted());
    return null;
  }

  Future<void> _loadPersisted() async {
    final raw = await ref
        .read(appDatabaseProvider)
        .preferencesDao
        .getValue(kPrefProfileName);
    if (!ref.mounted || _hasLocalOverride) {
      return;
    }
    state = _normalize(raw);
  }

  Future<void> reload() async {
    final raw = await ref
        .read(appDatabaseProvider)
        .preferencesDao
        .getValue(kPrefProfileName);
    if (!ref.mounted) {
      return;
    }
    _hasLocalOverride = true;
    state = _normalize(raw);
  }

  Future<void> setProfileName(String? name) async {
    final normalized = _normalize(name);
    _hasLocalOverride = true;
    state = normalized;
    final dao = ref.read(appDatabaseProvider).preferencesDao;
    if (normalized == null) {
      await dao.deleteValue(kPrefProfileName);
    } else {
      await dao.setValue(kPrefProfileName, normalized);
    }
  }

  static String? _normalize(String? value) {
    if (value == null) {
      return null;
    }
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

final profileNameProvider = NotifierProvider<ProfileNameNotifier, String?>(
  ProfileNameNotifier.new,
);

class ProfileBirthdateNotifier extends Notifier<String?> {
  bool _hasLocalOverride = false;

  @override
  String? build() {
    _hasLocalOverride = false;
    unawaited(_loadPersisted());
    return null;
  }

  Future<void> _loadPersisted() async {
    final raw = await ref
        .read(appDatabaseProvider)
        .preferencesDao
        .getValue(kPrefProfileBirthdate);
    if (!ref.mounted || _hasLocalOverride) {
      return;
    }
    state = _normalize(raw);
  }

  Future<void> reload() async {
    final raw = await ref
        .read(appDatabaseProvider)
        .preferencesDao
        .getValue(kPrefProfileBirthdate);
    if (!ref.mounted) {
      return;
    }
    _hasLocalOverride = true;
    state = _normalize(raw);
  }

  Future<void> setProfileBirthdate(String? isoDate) async {
    final normalized = _normalize(isoDate);
    _hasLocalOverride = true;
    state = normalized;
    final dao = ref.read(appDatabaseProvider).preferencesDao;
    if (normalized == null) {
      await dao.deleteValue(kPrefProfileBirthdate);
    } else {
      await dao.setValue(kPrefProfileBirthdate, normalized);
    }
  }

  static String? _normalize(String? value) {
    if (value == null) {
      return null;
    }
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

final profileBirthdateProvider =
    NotifierProvider<ProfileBirthdateNotifier, String?>(
  ProfileBirthdateNotifier.new,
);

final appUpdaterProvider = Provider<AppUpdater>(
  (ref) => createPlatformAppUpdater(),
);

final appUpdateProvider = NotifierProvider<AppUpdateController, AppUpdateState>(
  AppUpdateController.new,
);

final webStagingReloaderProvider =
    Provider<Future<bool> Function({bool forceReload})>(
  (ref) => checkAndReloadWebStaging,
);
