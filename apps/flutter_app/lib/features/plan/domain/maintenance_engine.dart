import 'dart:math' as math;

import 'package:meta/meta.dart';

import '../../../core/time/logical_date.dart';

/// Standard lead-window presets offered for Maintenance "To-Do Soon" overrides.
const List<int> kMaintenanceLeadPresets = <int>[1, 2, 7, 30];

/// Common cycle-length presets (in days) offered in the Maintenance task editor.
const List<int> kMaintenanceIntervalPresets = <int>[
  7,
  14,
  21,
  30,
  60,
  90,
  180,
  365,
];

/// Current timer state of a recurring Maintenance task relative to `today`.
enum MaintenanceStatus { fresh, soon, overdue }

/// Snaps `10%` of [intervalDays] to `{1, 2, 7, 30}` days using geometric
/// (ratio-closest) midpoints:
/// - `1–14` days -> `1` day
/// - `15–37` days -> `2` days
/// - `38–144` days -> `7` days (1 week)
/// - `145+` days -> `30` days (1 month)
int computeAutoMaintenanceLeadDays(int intervalDays) {
  final clamped = intervalDays.clamp(1, 36500);
  final target = clamped * 0.10;
  final cut1To2 = math.sqrt(1 * 2);
  final cut2To7 = math.sqrt(2 * 7);
  final cut7To30 = math.sqrt(7 * 30);

  if (target <= cut1To2) {
    return 1;
  }
  if (target <= cut2To7) {
    return 2;
  }
  if (target <= cut7To30) {
    return 7;
  }
  return 30;
}

/// Human-readable label for a Maintenance lead-time window in days.
String formatLeadWindowLabel(int days) {
  return switch (days) {
    1 => '1 day',
    2 => '2 days',
    7 => '1 week',
    30 => '1 month',
    _ => '$days days',
  };
}

/// Human-readable label for a Maintenance cycle length in days.
String formatMaintenanceCycleLabel(int days) {
  return days <= 1 ? 'Every day' : 'Every ${days}d';
}

/// Evaluated timer snapshot for an active or completed Maintenance task.
@immutable
class MaintenanceState {
  const MaintenanceState({
    required this.intervalDays,
    required this.autoLeadDays,
    required this.overrideLeadDays,
    required this.effectiveLeadDays,
    required this.lastCompletedDate,
    required this.daysSinceLastDone,
    required this.daysRemaining,
    required this.daysOverdue,
    required this.neverDone,
    required this.status,
    required this.progress,
  });

  final int intervalDays;
  final int autoLeadDays;
  final int? overrideLeadDays;
  final int effectiveLeadDays;
  final LogicalDate? lastCompletedDate;
  final int? daysSinceLastDone;
  final int? daysRemaining;
  final int daysOverdue;
  final bool neverDone;
  final MaintenanceStatus status;
  final double progress;

  bool get hasCustomLead => overrideLeadDays != null;

  String get statusBadgeLabel {
    if (neverDone) {
      return 'Never done';
    }
    return switch (status) {
      MaintenanceStatus.overdue => '${daysOverdue}d overdue',
      MaintenanceStatus.soon =>
        daysRemaining == 0 ? 'Due today' : '${daysRemaining}d left',
      MaintenanceStatus.fresh =>
        daysSinceLastDone == 0 ? 'Done today' : '${daysRemaining}d left',
    };
  }

  String get elapsedSummary {
    if (neverDone || daysSinceLastDone == null) {
      return formatMaintenanceCycleLabel(intervalDays);
    }
    return '$daysSinceLastDone / ${intervalDays}d';
  }

  /// Ratio used to rank Maintenance Overdue items (`neverDone` sorts highest,
  /// otherwise `daysOverdue / intervalDays`).
  double get overdueSortRatio {
    if (neverDone) {
      return double.infinity;
    }
    if (daysOverdue <= 0) {
      return 0;
    }
    return daysOverdue / intervalDays;
  }
}

/// Evaluates the Maintenance timer state for [today].
///
/// Completing a task on [today] (`lastCompletedDate >= today`) is always
/// treated as [MaintenanceStatus.fresh] even for a 1-day cycle.
MaintenanceState evaluateMaintenance({
  required int intervalDays,
  int? overrideLeadDays,
  required LogicalDate? lastCompletedDate,
  required LogicalDate today,
}) {
  final safeInterval = intervalDays < 1 ? 1 : intervalDays;
  final autoLead = computeAutoMaintenanceLeadDays(safeInterval);
  final normalizedOverride =
      (overrideLeadDays != null && overrideLeadDays >= 1)
          ? overrideLeadDays
          : null;
  final effectiveLead = normalizedOverride ?? autoLead;

  if (lastCompletedDate == null) {
    return MaintenanceState(
      intervalDays: safeInterval,
      autoLeadDays: autoLead,
      overrideLeadDays: normalizedOverride,
      effectiveLeadDays: effectiveLead,
      lastCompletedDate: null,
      daysSinceLastDone: null,
      daysRemaining: null,
      daysOverdue: 0,
      neverDone: true,
      status: MaintenanceStatus.overdue,
      progress: 1.0,
    );
  }

  final rawDaysSince = lastCompletedDate.daysUntil(today);
  if (rawDaysSince <= 0) {
    return MaintenanceState(
      intervalDays: safeInterval,
      autoLeadDays: autoLead,
      overrideLeadDays: normalizedOverride,
      effectiveLeadDays: effectiveLead,
      lastCompletedDate: lastCompletedDate,
      daysSinceLastDone: 0,
      daysRemaining: safeInterval,
      daysOverdue: 0,
      neverDone: false,
      status: MaintenanceStatus.fresh,
      progress: 0.0,
    );
  }

  final daysRemaining = safeInterval - rawDaysSince;
  final progress = (rawDaysSince / safeInterval).clamp(0.0, 1.0);

  final MaintenanceStatus status;
  final int daysOverdue;
  if (daysRemaining < 0) {
    status = MaintenanceStatus.overdue;
    daysOverdue = -daysRemaining;
  } else if (daysRemaining <= effectiveLead) {
    status = MaintenanceStatus.soon;
    daysOverdue = 0;
  } else {
    status = MaintenanceStatus.fresh;
    daysOverdue = 0;
  }

  return MaintenanceState(
    intervalDays: safeInterval,
    autoLeadDays: autoLead,
    overrideLeadDays: normalizedOverride,
    effectiveLeadDays: effectiveLead,
    lastCompletedDate: lastCompletedDate,
    daysSinceLastDone: rawDaysSince,
    daysRemaining: daysRemaining,
    daysOverdue: daysOverdue,
    neverDone: false,
    status: status,
    progress: progress,
  );
}
