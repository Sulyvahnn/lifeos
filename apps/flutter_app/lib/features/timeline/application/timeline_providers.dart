import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/time/logical_date.dart';
import '../../atlas/application/atlas_providers.dart';
import '../../data_centre/application/data_centre_providers.dart';
import '../../data_centre/domain/saved_view_models.dart';
import '../../plan/application/plan_providers.dart';
import '../domain/timeline_engine.dart';
import '../domain/timeline_models.dart';

class TimelineViewConfigNotifier extends Notifier<TimelineViewConfig> {
  @override
  TimelineViewConfig build() => const TimelineViewConfig();

  void update(TimelineViewConfig next) => state = next;

  void reset() => state = const TimelineViewConfig();
}

final timelineViewConfigProvider =
    NotifierProvider<TimelineViewConfigNotifier, TimelineViewConfig>(
  TimelineViewConfigNotifier.new,
);

/// Monotonic revision counter bumped when a Saved Timeline View asks the
/// canvas viewport to jump to a preset zoom & focal date.
class TimelineViewportRequestNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state = state + 1;
}

final timelineViewportRequestProvider =
    NotifierProvider<TimelineViewportRequestNotifier, int>(
  TimelineViewportRequestNotifier.new,
);

/// Tracks the most recently settled Timeline viewport (zoom level and focal
/// logical date) so global Saved Views can persist it without holding a widget
/// reference.
class ActiveTimelineSnapshotNotifier
    extends Notifier<({TimelineZoomLevel zoomLevel, String focusDateIso})?> {
  @override
  ({TimelineZoomLevel zoomLevel, String focusDateIso})? build() => null;

  void record({
    required TimelineZoomLevel zoomLevel,
    required String focusDateIso,
  }) {
    state = (zoomLevel: zoomLevel, focusDateIso: focusDateIso);
  }
}

final activeTimelineSnapshotProvider = NotifierProvider<
    ActiveTimelineSnapshotNotifier,
    ({TimelineZoomLevel zoomLevel, String focusDateIso})?>(
  ActiveTimelineSnapshotNotifier.new,
);

final timelineDatasetProvider = Provider<AsyncValue<TimelineDataset>>((ref) {
  final erasAsync = ref.watch(atlasErasStreamProvider);
  final regionsAsync = ref.watch(atlasAllRegionsStreamProvider);
  final goalsAsync = ref.watch(atlasGoalsStreamProvider);
  final milestonesAsync = ref.watch(atlasMilestonesStreamProvider);
  final logViewsAsync = ref.watch(allLogNodeEntryViewsProvider);
  final journalsAsync = ref.watch(allLiveJournalDaysStreamProvider);
  final tasksAsync = ref.watch(allLiveTasksStreamProvider);

  for (final asyncValue in <AsyncValue<Object?>>[
    erasAsync,
    regionsAsync,
    goalsAsync,
    milestonesAsync,
    logViewsAsync,
    journalsAsync,
    tasksAsync,
  ]) {
    if (asyncValue.hasError) {
      return AsyncValue.error(asyncValue.error!, asyncValue.stackTrace!);
    }
  }

  if (!erasAsync.hasValue ||
      !regionsAsync.hasValue ||
      !goalsAsync.hasValue ||
      !milestonesAsync.hasValue ||
      !logViewsAsync.hasValue ||
      !journalsAsync.hasValue ||
      !tasksAsync.hasValue) {
    return const AsyncValue.loading();
  }

  final rolloverHour = ref.watch(dayRolloverHourProvider);
  final today = LogicalDate.today(
    rolloverHour: rolloverHour,
    clock: ref.watch(atlasClockProvider),
  );
  final rawBirthdate = ref.watch(profileBirthdateProvider);
  final birthDate =
      rawBirthdate == null ? null : LogicalDate.tryParse(rawBirthdate);
  final config = ref.watch(timelineViewConfigProvider);

  return AsyncValue.data(
    buildTimelineDataset(
      birthDate: birthDate,
      today: today,
      eras: erasAsync.requireValue,
      regions: regionsAsync.requireValue,
      goals: goalsAsync.requireValue,
      milestones: milestonesAsync.requireValue,
      logNodeViews: logViewsAsync.requireValue,
      journalDays: journalsAsync.requireValue,
      tasks: tasksAsync.requireValue,
      config: config,
      rolloverHour: rolloverHour,
    ),
  );
});
