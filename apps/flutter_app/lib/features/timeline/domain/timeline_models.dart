import 'dart:math' as math;

import 'package:meta/meta.dart';

import '../../../core/db/app_database.dart';
import '../../../core/time/logical_date.dart';
import '../../data_centre/domain/saved_view_models.dart';

final DateTime _epochUtc = DateTime.utc(1970, 1, 1);

/// Fast, DST-free integer day index anchored at `1970-01-01` UTC.
int logicalDateToDayIndex(LogicalDate date) {
  return date.toUtcMidnight().difference(_epochUtc).inDays;
}

/// Parses an ISO `YYYY-MM-DD` string into a day index, or `null` if invalid.
int? isoDateToDayIndex(String? iso) {
  if (iso == null || iso.trim().isEmpty) {
    return null;
  }
  final parsed = LogicalDate.tryParse(iso.trim());
  return parsed == null ? null : logicalDateToDayIndex(parsed);
}

/// Converts a day index anchored at `1970-01-01` UTC back to [LogicalDate].
LogicalDate dayIndexToLogicalDate(int dayIndex) {
  final dt = _epochUtc.add(Duration(days: dayIndex));
  return LogicalDate(dt.year, dt.month, dt.day);
}

/// Entity types unified inside the Birth-to-Future Life Timeline.
enum TimelineEntryKind {
  era('era', 'Chapter'),
  milestone('milestone', 'Milestone'),
  appointment('appointment', 'Appointment'),
  logNode('log_node', 'Log'),
  journalDay('journal_day', 'Journal'),
  task('task', 'Task');

  const TimelineEntryKind(this.dbValue, this.label);

  final String dbValue;
  final String label;
}

/// Normalized ledger card model displayed beneath the zoomable canvas.
@immutable
class TimelineLedgerItem {
  const TimelineLedgerItem({
    required this.id,
    required this.kind,
    required this.logicalDate,
    required this.dayIndex,
    this.endDate,
    this.endDayIndex,
    required this.title,
    required this.subtitle,
    required this.badgeLabel,
    this.schemaId,
    this.goalId,
    this.isPrivate = false,
    this.isFuture = false,
    this.isHighlighted = false,
    this.sortTimestampUtc = 0,
  });

  final String id;
  final TimelineEntryKind kind;
  final String logicalDate;
  final int dayIndex;
  final String? endDate;
  final int? endDayIndex;
  final String title;
  final String subtitle;
  final String badgeLabel;
  final String? schemaId;
  final String? goalId;
  final bool isPrivate;
  final bool isFuture;
  final bool isHighlighted;
  final int sortTimestampUtc;
}

/// Packed Life Chapter span assigned a non-overlapping horizontal [laneIndex].
@immutable
class TimelineEraSpan {
  const TimelineEraSpan({
    required this.era,
    required this.startDay,
    required this.endDay,
    required this.isOngoing,
    this.accentToken,
    required this.laneIndex,
  });

  final AtlasEra era;
  final int startDay;
  final int endDay;
  final bool isOngoing;
  final String? accentToken;
  final int laneIndex;
}

/// Pre-aggregated daily density point used at Months/Weeks zoom levels.
@immutable
class TimelineDensityPoint {
  const TimelineDensityPoint({
    required this.dayIndex,
    required this.count,
    this.hasJournal = false,
    this.hasAppointment = false,
    this.hasMilestone = false,
  });

  final int dayIndex;
  final int count;
  final bool hasJournal;
  final bool hasAppointment;
  final bool hasMilestone;
}

/// Pre-aggregated monthly density point used at Decades/Years zoom levels.
@immutable
class TimelineMonthDensity {
  const TimelineMonthDensity({
    required this.year,
    required this.month,
    required this.startDay,
    required this.endDay,
    required this.count,
  });

  final int year;
  final int month;
  final int startDay;
  final int endDay;
  final int count;
}

/// Immutable, pre-indexed dataset rendered by the 120fps Timeline canvas and
/// synchronized paper ledger.
@immutable
class TimelineDataset {
  const TimelineDataset({
    this.birthDate,
    this.birthDay,
    required this.today,
    required this.todayDay,
    required this.domainMinDay,
    required this.domainMaxDay,
    required this.eraSpans,
    required this.eraLaneCount,
    required this.dailyDensity,
    required this.maxDailyCount,
    required this.monthlyDensity,
    required this.maxMonthlyCount,
    required this.milestones,
    required this.appointments,
    required this.ledgerItems,
  });

  final LogicalDate? birthDate;
  final int? birthDay;
  final LogicalDate today;
  final int todayDay;
  final int domainMinDay;
  final int domainMaxDay;
  final List<TimelineEraSpan> eraSpans;
  final int eraLaneCount;
  final List<TimelineDensityPoint> dailyDensity;
  final int maxDailyCount;
  final List<TimelineMonthDensity> monthlyDensity;
  final int maxMonthlyCount;
  final List<TimelineLedgerItem> milestones;
  final List<TimelineLedgerItem> appointments;

  /// Strictly sorted ascending by [TimelineLedgerItem.dayIndex] for binary search.
  final List<TimelineLedgerItem> ledgerItems;

  int get domainSpanDays => math.max(365, domainMaxDay - domainMinDay);

  /// Returns the most specific active Life Chapter covering [dayIndex], if any.
  AtlasEra? findEraForDay(int dayIndex) {
    TimelineEraSpan? best;
    for (final span in eraSpans) {
      if (dayIndex >= span.startDay && dayIndex <= span.endDay) {
        if (best == null || span.startDay > best.startDay) {
          best = span;
        }
      }
    }
    return best?.era;
  }
}

/// Continuous viewport state driving pinch-to-zoom, pan, and mouse-wheel zoom.
@immutable
class TimelineViewport {
  const TimelineViewport({
    required this.centerDay,
    required this.visibleDays,
    this.selectedDay,
  });

  static const double minVisibleDays = 7;

  final double centerDay;
  final double visibleDays;
  final int? selectedDay;

  double get startDay => centerDay - visibleDays / 2.0;
  double get endDay => centerDay + visibleDays / 2.0;

  TimelineZoomLevel get zoomLevel {
    if (visibleDays > 3650) return TimelineZoomLevel.decades;
    if (visibleDays > 400) return TimelineZoomLevel.years;
    if (visibleDays > 45) return TimelineZoomLevel.months;
    return TimelineZoomLevel.weeks;
  }

  TimelineViewport copyWith({
    double? centerDay,
    double? visibleDays,
    int? selectedDay,
    bool clearSelectedDay = false,
  }) {
    return TimelineViewport(
      centerDay: centerDay ?? this.centerDay,
      visibleDays: visibleDays ?? this.visibleDays,
      selectedDay: clearSelectedDay ? null : (selectedDay ?? this.selectedDay),
    );
  }

  TimelineViewport clamped(int minDay, int maxDay) {
    final maxVisible = math.max(365.0, (maxDay - minDay).toDouble());
    final clampedVisible = visibleDays.clamp(minVisibleDays, maxVisible);
    final half = clampedVisible / 2.0;
    final minCenter = minDay + half;
    final maxCenter = maxDay - half;
    final double clampedCenter;
    if (minCenter >= maxCenter) {
      clampedCenter = (minDay + maxDay) / 2.0;
    } else {
      clampedCenter = centerDay.clamp(minCenter, maxCenter);
    }
    return TimelineViewport(
      centerDay: clampedCenter,
      visibleDays: clampedVisible,
      selectedDay: selectedDay,
    );
  }

  /// Zooms by [scaleFactor] (> 1 zooms in, < 1 zooms out) while keeping the
  /// calendar day under [focalFraction] (`0..1` across canvas width) fixed.
  TimelineViewport zoomedAround({
    required double scaleFactor,
    required double focalFraction,
    required int minDay,
    required int maxDay,
  }) {
    final clampedFocal = focalFraction.clamp(0.0, 1.0);
    final safeScale = scaleFactor.isFinite && scaleFactor > 0 ? scaleFactor : 1.0;
    final maxVisible = math.max(365.0, (maxDay - minDay).toDouble());
    final focalDay = startDay + clampedFocal * visibleDays;
    final nextVisible =
        (visibleDays / safeScale).clamp(minVisibleDays, maxVisible);
    final nextStart = focalDay - clampedFocal * nextVisible;
    final nextCenter = nextStart + nextVisible / 2.0;
    return TimelineViewport(
      centerDay: nextCenter,
      visibleDays: nextVisible,
      selectedDay: selectedDay,
    ).clamped(minDay, maxDay);
  }

  /// Pans horizontally by [deltaDays] (positive shifts viewport toward future).
  TimelineViewport pannedByDays(
    double deltaDays, {
    required int minDay,
    required int maxDay,
  }) {
    return TimelineViewport(
      centerDay: centerDay + deltaDays,
      visibleDays: visibleDays,
      selectedDay: selectedDay,
    ).clamped(minDay, maxDay);
  }

  static double presetVisibleDays(
    TimelineZoomLevel level, {
    required int domainSpanDays,
  }) {
    final maxSpan = math.max(365.0, domainSpanDays.toDouble());
    return switch (level) {
      TimelineZoomLevel.decades => maxSpan,
      TimelineZoomLevel.years => math.min(maxSpan, 730.0),
      TimelineZoomLevel.months => math.min(maxSpan, 120.0),
      TimelineZoomLevel.weeks => math.min(maxSpan, 21.0),
    };
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TimelineViewport &&
            other.centerDay == centerDay &&
            other.visibleDays == visibleDays &&
            other.selectedDay == selectedDay;
  }

  @override
  int get hashCode => Object.hash(centerDay, visibleDays, selectedDay);
}
