import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/system_tables.dart';

part 'preferences_dao.g.dart';

@DriftAccessor(tables: [AppPreferences])
class PreferencesDao extends DatabaseAccessor<AppDatabase>
    with _$PreferencesDaoMixin {
  PreferencesDao(super.db);

  Future<String?> getValue(String key) async {
    final row = await (select(appPreferences)
          ..where((tbl) => tbl.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> setValue(String key, String value, {int? nowMs}) {
    final timestamp = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    return into(appPreferences).insertOnConflictUpdate(
      AppPreferencesCompanion.insert(
        key: key,
        value: value,
        updatedAtUtc: timestamp,
      ),
    );
  }

  Stream<String?> watchValue(String key) {
    return (select(appPreferences)..where((tbl) => tbl.key.equals(key)))
        .watchSingleOrNull()
        .map((row) => row?.value);
  }

  Future<int> deleteValue(String key) {
    return (delete(appPreferences)..where((tbl) => tbl.key.equals(key))).go();
  }
}
