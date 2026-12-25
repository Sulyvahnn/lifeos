import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/db/app_database.dart';
import '../../../core/time/logical_date.dart';
import '../../atlas/application/atlas_providers.dart';
import '../../plan/application/plan_providers.dart';
import '../domain/log_schema_models.dart';
import '../domain/log_summary_formatter.dart';
import 'log_node_repository.dart';

final logNodeRepositoryProvider = Provider<LogNodeRepository>((ref) {
  final clock = ref.watch(atlasClockProvider);
  return LogNodeRepository(
    db: ref.watch(appDatabaseProvider),
    changeLogWriter: ref.watch(changeLogWriterProvider),
    uuidV7: ref.watch(uuidV7Provider),
    nowMs: () => clock().millisecondsSinceEpoch,
    onAppointmentChanged: (node) =>
        ref.read(notificationEngineProvider).syncAppointmentReminders(node),
  );
});

/// Bootstraps the 4 editable/deletable starter Log Node schemas on first run
/// (respecting `starter_log_schemas_seeded` so deleted starters stay deleted).
final starterSchemasBootstrapProvider = FutureProvider<int>((ref) {
  return ref.watch(logNodeRepositoryProvider).ensureStarterSchemasSeeded();
});

// -----------------------------------------------------------------------------
// Raw Drift Stream Providers
// -----------------------------------------------------------------------------

final allLogSchemasStreamProvider = StreamProvider<List<LogSchema>>((ref) {
  return ref.watch(appDatabaseProvider).logNodeDao.watchSchemas(
        includeArchived: true,
      );
});

final activeLogSchemasStreamProvider = StreamProvider<List<LogSchema>>((ref) {
  return ref.watch(appDatabaseProvider).logNodeDao.watchSchemas();
});

final pinnedQuickAddSchemasStreamProvider =
    StreamProvider<List<LogSchema>>((ref) {
  return ref
      .watch(appDatabaseProvider)
      .logNodeDao
      .watchPinnedQuickAddSchemas();
});

final logSchemaVersionsStreamProvider =
    StreamProvider<List<LogSchemaVersion>>((ref) {
  return ref.watch(appDatabaseProvider).logNodeDao.watchAllSchemaVersions();
});

final recentLogNodesStreamProvider = StreamProvider<List<LogNode>>((ref) {
  return ref.watch(appDatabaseProvider).logNodeDao.watchRecentLogNodes();
});

final todayLogNodesStreamProvider = StreamProvider<List<LogNode>>((ref) {
  final rolloverHour = ref.watch(dayRolloverHourProvider);
  final todayIso = LogicalDate.today(
    rolloverHour: rolloverHour,
    clock: ref.watch(atlasClockProvider),
  ).toIsoString();
  return ref.watch(appDatabaseProvider).logNodeDao.watchLogNodesForDate(todayIso);
});

final upcomingAppointmentsStreamProvider =
    StreamProvider<List<LogNode>>((ref) {
  final rolloverHour = ref.watch(dayRolloverHourProvider);
  final todayIso = LogicalDate.today(
    rolloverHour: rolloverHour,
    clock: ref.watch(atlasClockProvider),
  ).toIsoString();
  return ref
      .watch(appDatabaseProvider)
      .logNodeDao
      .watchUpcomingAppointments(todayIso);
});

// -----------------------------------------------------------------------------
// Computed View-Model Providers
// -----------------------------------------------------------------------------

final allLogSchemaBundlesProvider =
    Provider<AsyncValue<List<LogSchemaBundle>>>((ref) {
  final schemasAsync = ref.watch(allLogSchemasStreamProvider);
  final versionsAsync = ref.watch(logSchemaVersionsStreamProvider);

  if (schemasAsync.hasError) {
    return AsyncValue.error(schemasAsync.error!, schemasAsync.stackTrace!);
  }
  if (versionsAsync.hasError) {
    return AsyncValue.error(versionsAsync.error!, versionsAsync.stackTrace!);
  }
  if (!schemasAsync.hasValue || !versionsAsync.hasValue) {
    return const AsyncValue.loading();
  }

  final versionsBySchema = <String, List<LogSchemaVersion>>{};
  for (final v in versionsAsync.requireValue) {
    versionsBySchema.putIfAbsent(v.schemaId, () => <LogSchemaVersion>[]).add(v);
  }

  final bundles = <LogSchemaBundle>[];
  for (final schema in schemasAsync.requireValue) {
    final versions = versionsBySchema[schema.id] ?? const <LogSchemaVersion>[];
    final sorted = List<LogSchemaVersion>.from(versions)
      ..sort((a, b) => b.version.compareTo(a.version));
    LogSchemaVersion? current;
    for (final v in sorted) {
      if (v.version == schema.currentVersion) {
        current = v;
        break;
      }
    }
    current ??= sorted.isNotEmpty ? sorted.first : null;
    bundles.add(
      LogSchemaBundle(
        schema: schema,
        currentVersion: current,
        definition: LogSchemaDefinition.tryParseJson(current?.definitionJson),
        versions: sorted,
      ),
    );
  }
  return AsyncValue.data(bundles);
});

final activeLogSchemaBundlesProvider =
    Provider<AsyncValue<List<LogSchemaBundle>>>((ref) {
  return ref.watch(allLogSchemaBundlesProvider).whenData(
        (bundles) =>
            bundles.where((b) => !b.isArchived).toList(growable: false),
      );
});

final pinnedQuickAddSchemaBundlesProvider =
    Provider<AsyncValue<List<LogSchemaBundle>>>((ref) {
  return ref.watch(activeLogSchemaBundlesProvider).whenData((bundles) {
    final pinned = bundles
        .where((b) => b.schema.pinnedQuickAdd)
        .toList(growable: false);
    final sorted = List<LogSchemaBundle>.from(pinned)
      ..sort((a, b) {
        final orderCmp =
            a.schema.quickAddOrder.compareTo(b.schema.quickAddOrder);
        if (orderCmp != 0) {
          return orderCmp;
        }
        return a.schema.name
            .toLowerCase()
            .compareTo(b.schema.name.toLowerCase());
      });
    return sorted;
  });
});

final todayLogNodeViewsProvider =
    Provider<AsyncValue<List<LogNodeEntryView>>>((ref) {
  return buildLogNodeEntryViews(
    nodesAsync: ref.watch(todayLogNodesStreamProvider),
    bundlesAsync: ref.watch(allLogSchemaBundlesProvider),
  );
});

final recentLogNodeViewsProvider =
    Provider<AsyncValue<List<LogNodeEntryView>>>((ref) {
  return buildLogNodeEntryViews(
    nodesAsync: ref.watch(recentLogNodesStreamProvider),
    bundlesAsync: ref.watch(allLogSchemaBundlesProvider),
  );
});

final upcomingAppointmentViewsProvider =
    Provider<AsyncValue<List<LogNodeEntryView>>>((ref) {
  return buildLogNodeEntryViews(
    nodesAsync: ref.watch(upcomingAppointmentsStreamProvider),
    bundlesAsync: ref.watch(allLogSchemaBundlesProvider),
  );
});

AsyncValue<List<LogNodeEntryView>> buildLogNodeEntryViews({
  required AsyncValue<List<LogNode>> nodesAsync,
  required AsyncValue<List<LogSchemaBundle>> bundlesAsync,
}) {
  if (nodesAsync.hasError) {
    return AsyncValue.error(nodesAsync.error!, nodesAsync.stackTrace!);
  }
  if (bundlesAsync.hasError) {
    return AsyncValue.error(bundlesAsync.error!, bundlesAsync.stackTrace!);
  }
  if (!nodesAsync.hasValue || !bundlesAsync.hasValue) {
    return const AsyncValue.loading();
  }

  final bundleMap = <String, LogSchemaBundle>{
    for (final b in bundlesAsync.requireValue) b.schema.id: b,
  };

  final views = <LogNodeEntryView>[];
  for (final node in nodesAsync.requireValue) {
    final bundle = bundleMap[node.schemaId];
    LogSchemaDefinition? pinnedDef;
    if (bundle != null) {
      for (final version in bundle.versions) {
        if (version.version == node.schemaVersion) {
          pinnedDef = LogSchemaDefinition.tryParseJson(version.definitionJson);
          break;
        }
      }
      pinnedDef ??= bundle.definition;
    }
    final payload = node.encryptedPayload != null
        ? const <String, Object?>{}
        : decodeLogPayloadJson(node.payloadJson);
    final summary = node.encryptedPayload != null
        ? 'Encrypted private entry'
        : formatLogNodeSummary(
            definition: pinnedDef,
            payload: payload,
            fallbackNotes: node.notesMd,
          );
    views.add(
      LogNodeEntryView(
        node: node,
        schema: bundle?.schema,
        definition: pinnedDef,
        payload: payload,
        summaryText: summary,
      ),
    );
  }
  return AsyncValue.data(views);
}
