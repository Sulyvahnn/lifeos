import '../db/app_database.dart';
import '../time/logical_date.dart';
import 'premade_profile_manifest.dart';

/// Extensible contributor interface for the "Basic Profile Fill" feature.
///
/// Whenever a new LifeOS feature ships (Log Node Studio, Sparse Journal,
/// Calendar/Tasks, Data Centre Saved Views, Notifications, etc.), add or update
/// a [PremadeProfileModule] implementation and register it in
/// `PremadeProfileSeeder.modules`, then bump [kCurrentPremadeProfileVersion].
abstract class PremadeProfileModule {
  /// Stable module identifier (e.g. `profile_prefs`, `atlas`, `atlas_activity`).
  String get moduleId;

  /// Version of this module's seed payload.
  int get moduleVersion;

  /// Concise human-readable summary shown or documented for this module.
  String get featureLabel;

  /// Populates or refreshes this feature's premade rows inside the active
  /// transaction. Must be idempotent and call [PremadeSeedContext.track] for
  /// every row created or owned by the premade profile.
  Future<void> seed(PremadeSeedContext ctx);
}

/// Shared transaction context passed to each [PremadeProfileModule] during
/// fill/update operations.
class PremadeSeedContext {
  PremadeSeedContext({
    required this.db,
    required this.today,
    required this.nowMs,
    required this.hlc,
    required this.source,
    required this.previousManifest,
  });

  final AppDatabase db;
  final LogicalDate today;
  final int nowMs;
  final String hlc;
  final String source;
  final PremadeProfileManifest? previousManifest;

  final Map<String, Set<String>> _tracked = <String, Set<String>>{};

  /// Records a row ID in [bucket] so `clear()` deletes only premade records.
  void track(String bucket, String id) {
    _tracked.putIfAbsent(bucket, () => <String>{}).add(id);
  }

  /// Returns `true` if [id] was previously created by the premade seeder.
  bool wasPreviouslyTracked(String bucket, String id) {
    return previousManifest?.idsFor(bucket).contains(id) ?? false;
  }

  /// Exports the merged manifest map ready for persistence.
  Map<String, List<String>> buildEntityMap() {
    final result = <String, List<String>>{};
    for (final entry in _tracked.entries) {
      final sorted = entry.value.toList()..sort();
      result[entry.key] = sorted;
    }
    return result;
  }

  /// Generates a deterministic, valid lowercase RFC 9562 UUIDv7 embedding
  /// `nowMs - daysAgo * 86400000` using integer division/modulo so it stays
  /// 100% accurate on both native 64-bit Dart VM and Flutter Web (`dart2js`).
  String makeUuidV7({
    required int slot,
    int daysAgo = 0,
  }) {
    RangeError.checkValueInInterval(slot, 0, 0xFFF, 'slot');
    final ts = nowMs - (daysAgo * Duration.millisecondsPerDay);
    final safeTs = ts < 0 ? 0 : ts;

    final bytes = List<int>.filled(16, 0);
    bytes[0] = (safeTs ~/ 0x10000000000) % 0x100;
    bytes[1] = (safeTs ~/ 0x100000000) % 0x100;
    bytes[2] = (safeTs ~/ 0x1000000) % 0x100;
    bytes[3] = (safeTs ~/ 0x10000) % 0x100;
    bytes[4] = (safeTs ~/ 0x100) % 0x100;
    bytes[5] = safeTs % 0x100;

    // Version 7 + deterministic 12-bit rand_a from slot.
    bytes[6] = 0x70 | ((slot >> 8) & 0x0F);
    bytes[7] = slot & 0xFF;

    // Variant 10xx + fixed deterministic "Owen Demo" suffix + slot.
    bytes[8] = 0x8A;
    bytes[9] = 0x4F; // 'O'
    bytes[10] = 0x57; // 'W'
    bytes[11] = 0x45; // 'E'
    bytes[12] = 0x4E; // 'N'
    bytes[13] = 0x01;
    bytes[14] = (slot >> 8) & 0xFF;
    bytes[15] = slot & 0xFF;

    final buffer = StringBuffer();
    for (var i = 0; i < bytes.length; i++) {
      if (i == 4 || i == 6 || i == 8 || i == 10) {
        buffer.write('-');
      }
      buffer.write(bytes[i].toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }
}
