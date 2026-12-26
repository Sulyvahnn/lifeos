import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/core/time/logical_date.dart';
import 'package:lifeos_app/features/plan/domain/maintenance_engine.dart';

void main() {
  final today = LogicalDate(2026, 12, 26);

  test('computeAutoMaintenanceLeadDays uses geometric ~10% midpoints across all buckets', () {
    const expected = <int, int>{
      1: 1,
      2: 1,
      7: 1,
      14: 1,
      15: 2,
      21: 2,
      30: 2,
      37: 2,
      38: 7,
      45: 7,
      60: 7,
      90: 7,
      144: 7,
      145: 30,
      180: 30,
      365: 30,
    };
    expected.forEach((interval, lead) {
      expect(
        computeAutoMaintenanceLeadDays(interval),
        lead,
        reason: 'interval=$interval should map to lead=$lead',
      );
    });
  });

  test('formatLeadWindowLabel and formatMaintenanceCycleLabel produce readable copy', () {
    expect(formatLeadWindowLabel(1), '1 day');
    expect(formatLeadWindowLabel(2), '2 days');
    expect(formatLeadWindowLabel(7), '1 week');
    expect(formatLeadWindowLabel(30), '1 month');
    expect(formatLeadWindowLabel(10), '10 days');
    expect(formatMaintenanceCycleLabel(1), 'Every day');
    expect(formatMaintenanceCycleLabel(21), 'Every 21d');
  });

  test('evaluateMaintenance keeps daysSince == 0 always fresh even on a 1-day cycle', () {
    final state = evaluateMaintenance(
      intervalDays: 1,
      lastCompletedDate: today,
      today: today,
    );
    expect(state.status, MaintenanceStatus.fresh);
    expect(state.daysSinceLastDone, 0);
    expect(state.daysRemaining, 1);
    expect(state.daysOverdue, 0);
    expect(state.progress, 0.0);
    expect(state.statusBadgeLabel, 'Done today');
    expect(state.elapsedSummary, '0 / 1d');
  });

  test('evaluateMaintenance transitions fresh -> soon -> Due today -> overdue', () {
    // 21-day cycle -> auto lead is 2 days (soon when daysRemaining <= 2).
    final fresh = evaluateMaintenance(
      intervalDays: 21,
      lastCompletedDate: today.addDays(-18),
      today: today,
    );
    expect(fresh.autoLeadDays, 2);
    expect(fresh.status, MaintenanceStatus.fresh);
    expect(fresh.daysRemaining, 3);
    expect(fresh.statusBadgeLabel, '3d left');

    final soonEdge = evaluateMaintenance(
      intervalDays: 21,
      lastCompletedDate: today.addDays(-19),
      today: today,
    );
    expect(soonEdge.status, MaintenanceStatus.soon);
    expect(soonEdge.daysRemaining, 2);
    expect(soonEdge.statusBadgeLabel, '2d left');

    final finalDay = evaluateMaintenance(
      intervalDays: 21,
      lastCompletedDate: today.addDays(-21),
      today: today,
    );
    expect(finalDay.status, MaintenanceStatus.soon);
    expect(finalDay.daysRemaining, 0);
    expect(finalDay.statusBadgeLabel, 'Due today');
    expect(finalDay.progress, 1.0);

    final overdue = evaluateMaintenance(
      intervalDays: 21,
      lastCompletedDate: today.addDays(-25),
      today: today,
    );
    expect(overdue.status, MaintenanceStatus.overdue);
    expect(overdue.daysOverdue, 4);
    expect(overdue.statusBadgeLabel, '4d overdue');
    expect(overdue.overdueSortRatio, closeTo(4 / 21, 1e-6));
  });

  test('evaluateMaintenance treats never-done tasks as highest-priority overdue', () {
    final state = evaluateMaintenance(
      intervalDays: 90,
      lastCompletedDate: null,
      today: today,
    );
    expect(state.neverDone, isTrue);
    expect(state.status, MaintenanceStatus.overdue);
    expect(state.statusBadgeLabel, 'Never done');
    expect(state.elapsedSummary, 'Every 90d');
    expect(state.overdueSortRatio, double.infinity);
    expect(state.progress, 1.0);
  });

  test('evaluateMaintenance respects custom overrideLeadDays', () {
    final autoState = evaluateMaintenance(
      intervalDays: 30,
      lastCompletedDate: today.addDays(-25), // 5d remaining (auto lead = 2d -> fresh)
      today: today,
    );
    expect(autoState.status, MaintenanceStatus.fresh);
    expect(autoState.hasCustomLead, isFalse);

    final overrideState = evaluateMaintenance(
      intervalDays: 30,
      overrideLeadDays: 7,
      lastCompletedDate: today.addDays(-25), // 5d remaining <= 7d -> soon
      today: today,
    );
    expect(overrideState.status, MaintenanceStatus.soon);
    expect(overrideState.effectiveLeadDays, 7);
    expect(overrideState.autoLeadDays, 2);
    expect(overrideState.hasCustomLead, isTrue);
  });
}
