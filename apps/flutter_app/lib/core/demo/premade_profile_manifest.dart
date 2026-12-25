import 'dart:convert';

import 'package:meta/meta.dart';

/// Preference key holding the JSON-encoded [PremadeProfileManifest].
const String kPrefPremadeProfileManifest = 'premade_profile_manifest';

/// Bump this whenever a new feature phase adds or expands premade filler data
/// in [PremadeProfileSeeder.modules] so Settings offers "Update Premade Profile".
const int kCurrentPremadeProfileVersion = 4;

/// Canonical identifier for the default 35-year-old wayfinding expert persona.
const String kPremadePersonaId = 'owen_mercer_35';

/// Bucket names tracked inside [PremadeProfileManifest.entityIds].
abstract final class PremadeBuckets {
  static const String atlasRegions = 'atlas_regions';
  static const String atlasGoals = 'atlas_goals';
  static const String atlasMilestones = 'atlas_milestones';
  static const String atlasEras = 'atlas_eras';
  static const String logSchemas = 'log_schemas';
  static const String logNodes = 'log_nodes';
  static const String journalDays = 'journal_days';
  static const String tasks = 'tasks';
  static const String entityLinks = 'entity_links';
  static const String savedViews = 'saved_views';
  static const String notificationStates = 'notification_states';
  static const String preferences = 'preferences';
}

/// Persisted record of every row created by the premade profile seeder so
/// "Clear Premade Profile" removes only demo entities without touching real
/// user-created data.
@immutable
class PremadeProfileManifest {
  const PremadeProfileManifest({
    required this.version,
    required this.personaId,
    required this.seededAtUtc,
    required this.entityIds,
  });

  final int version;
  final String personaId;
  final int seededAtUtc;
  final Map<String, List<String>> entityIds;

  Set<String> idsFor(String bucket) =>
      Set<String>.unmodifiable(entityIds[bucket] ?? const <String>[]);

  int get totalEntities =>
      entityIds.values.fold<int>(0, (sum, list) => sum + list.length);

  Map<String, Object?> toJson() => <String, Object?>{
        'version': version,
        'personaId': personaId,
        'seededAtUtc': seededAtUtc,
        'entityIds': entityIds,
      };

  String toJsonString() => jsonEncode(toJson());

  static PremadeProfileManifest? tryParseJson(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return null;
      }
      final version = decoded['version'];
      final personaId = decoded['personaId'];
      final seededAtUtc = decoded['seededAtUtc'];
      final rawEntities = decoded['entityIds'];
      if (version is! int ||
          personaId is! String ||
          seededAtUtc is! int ||
          rawEntities is! Map) {
        return null;
      }

      final parsedEntities = <String, List<String>>{};
      for (final entry in rawEntities.entries) {
        if (entry.key is! String || entry.value is! List) {
          continue;
        }
        final ids = <String>[];
        for (final item in entry.value as List<dynamic>) {
          if (item is String && item.isNotEmpty) {
            ids.add(item);
          }
        }
        parsedEntities[entry.key as String] = ids;
      }

      return PremadeProfileManifest(
        version: version,
        personaId: personaId,
        seededAtUtc: seededAtUtc,
        entityIds: parsedEntities,
      );
    } on FormatException {
      return null;
    }
  }
}

/// Summary exposed to Settings UI describing whether the premade profile is
/// loaded and whether newer feature filler content is available.
@immutable
class PremadeProfileStatus {
  const PremadeProfileStatus({
    required this.isLoaded,
    this.installedVersion,
    this.latestVersion = kCurrentPremadeProfileVersion,
    this.totalEntities = 0,
    this.personaName = 'Owen Mercer',
  });

  final bool isLoaded;
  final int? installedVersion;
  final int latestVersion;
  final int totalEntities;
  final String personaName;

  bool get needsUpdate =>
      isLoaded && (installedVersion ?? 0) < latestVersion;
}

/// Counts returned after clearing tracked premade profile rows.
@immutable
class ClearPremadeResult {
  const ClearPremadeResult({
    required this.removedEntities,
    required this.preservedRegions,
    required this.preservedSchemas,
  });

  final int removedEntities;
  final int preservedRegions;
  final int preservedSchemas;
}
