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
  }) {
    if (previousManifest != null) {
      for (final entry in previousManifest!.entityIds.entries) {
        final slotMap = <int, String>{};
        for (final id in entry.value) {
          final slot = extractSlot(id);
          if (slot != null) {
            slotMap[slot] = id;
          }
        }
        if (slotMap.isNotEmpty) {
          _previousIdBySlot[entry.key] = slotMap;
        }
      }
    }
  }

  final AppDatabase db;
  final LogicalDate today;
  final int nowMs;
  final String hlc;
  final String source;
  final PremadeProfileManifest? previousManifest;

  final Map<String, Set<String>> _tracked = <String, Set<String>>{};
  final Map<String, Map<int, String>> _previousIdBySlot =
      <String, Map<int, String>>{};
  final Map<String, Map<int, String>> _resolvedIdBySlot =
      <String, Map<int, String>>{};

  /// Extracts the 12-bit deterministic slot encoded by [makeUuidV7], or
  /// returns `null` when [uuid] does not match the Owen demo UUIDv7 marker.
  static int? extractSlot(String uuid) {
    if (uuid.length != 36) {
      return null;
    }
    final lower = uuid.toLowerCase();
    if (lower.substring(14, 15) != '7') {
      return null;
    }
    if (lower.substring(19, 32) != '8a4f-57454e01') {
      return null;
    }
    final slot = int.tryParse(lower.substring(32, 36), radix: 16);
    if (slot == null || slot < 0 || slot > 0xFFF) {
      return null;
    }
    return slot;
  }

  /// Resolves a stable UUIDv7 for `(bucket, slot)`:
  /// 1. Reuses the ID already resolved in this run (for cross-module references).
  /// 2. Reuses the matching ID from [previousManifest] (idempotent refresh).
  /// 3. Otherwise generates a fresh deterministic UUIDv7 via [makeUuidV7].
  String resolveUuidV7({
    required String bucket,
    required int slot,
    int daysAgo = 0,
  }) {
    RangeError.checkValueInInterval(slot, 0, 0xFFF, 'slot');
    final inRun = _resolvedIdBySlot[bucket]?[slot];
    if (inRun != null) {
      return inRun;
    }
    final existing = _previousIdBySlot[bucket]?[slot];
    final resolved = existing ?? makeUuidV7(slot: slot, daysAgo: daysAgo);
    _resolvedIdBySlot.putIfAbsent(bucket, () => <int, String>{})[slot] =
        resolved;
    return resolved;
  }

  /// Records a row ID in [bucket] so `clear()` deletes only premade records.
  void track(String bucket, String id) {
    _tracked.putIfAbsent(bucket, () => <String>{}).add(id);
  }

  /// Returns `true` if [id] was previously created by the premade seeder.
  bool wasPreviouslyTracked(String bucket, String id) {
    return previousManifest?.idsFor(bucket).contains(id) ?? false;
  }

  /// Returns `true` if [id] has already been tracked earlier in this run.
  bool isTrackedInCurrentRun(String bucket, String id) {
    return _tracked[bucket]?.contains(id) ?? false;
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
