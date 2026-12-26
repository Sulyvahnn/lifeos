import 'dart:math' as math;

import '../../../core/db/app_database.dart';
import '../../../core/time/logical_date.dart';
import '../../data_centre/domain/saved_view_models.dart';
import '../../journal/domain/journal_mention_parser.dart';
import '../../log_nodes/domain/log_schema_models.dart';
import 'timeline_models.dart';

/// Returns the first index in [items] where `extractDay(items[i]) >= targetDay`.
int lowerBoundDay<T>(
  List<T> items,
  int targetDay,
  int Function(T item) extractDay,
) {
  var low = 0;
  var high = items.length;
  while (low < high) {
    final mid = low + ((high - low) >> 1);
    if (extractDay(items[mid]) < targetDay) {
      low = mid + 1;
    } else {
      high = mid;
    }
  }
  return low;
}

/// Returns the first index in [items] where `extractDay(items[i]) > targetDay`.
int upperBoundDay<T>(
  List<T> items,
  int targetDay,
  int Function(T item) extractDay,
) {
  var low = 0;
  var high = items.length;
  while (low < high) {
    final mid = low + ((high - low) >> 1);
    if (extractDay(items[mid]) <= targetDay) {
      low = mid + 1;
    } else {
      high = mid;
    }
  }
  return low;
}

/// Pre-indexes Atlas chapters, milestones, future appointments, log nodes,
/// journals, and tasks into a single 120fps-ready [TimelineDataset].
TimelineDataset buildTimelineDataset({
  required LogicalDate? birthDate,
  required LogicalDate today,
  required List<AtlasEra> eras,
  required List<AtlasRegion> regions,
  required List<AtlasGoal> goals,
  required List<AtlasMilestone> milestones,
  required List<LogNodeEntryView> logNodeViews,
  required List<JournalDay> journalDays,
  required List<TaskRow> tasks,
  required TimelineViewConfig config,
  int rolloverHour = 0,
}) {
  final todayDay = logicalDateToDayIndex(today);
  final birthDay = birthDate == null ? null : logicalDateToDayIndex(birthDate);

  final regionAccentById = <String, String?>{
    for (final region in regions)
      if (region.deletedAtUtc == null) region.id: region.accentToken,
  };
  final goalById = <String, AtlasGoal>{
    for (final goal in goals)
      if (goal.deletedAtUtc == null) goal.id: goal,
  };

  final searchLower = config.searchQuery.trim().toLowerCase();
  final enabledLayers = config.enabledLayers;
  final schemaFilterId = config.schemaFilterId;
  final schemaFilterSlug = config.schemaFilterSlug;

  bool matchesSearch(String a, [String b = '', String c = '']) {
    if (searchLower.isEmpty) return true;
    return a.toLowerCase().contains(searchLower) ||
        b.toLowerCase().contains(searchLower) ||
        c.toLowerCase().contains(searchLower);
  }

  var minDay = birthDay ?? (todayDay - 365 * 5);
  var maxDay = todayDay + 365 * 2;

  void expandBounds(int day) {
    if (day < minDay) minDay = day;
    if (day > maxDay) maxDay = day;
  }

  final densityAccum = <int, _DensityAccumulator>{};
  final monthAccum = <int, _MonthAccumulator>{};

  void addDensity(
    int dayIndex, {
    bool isJournal = false,
    bool isAppointment = false,
    bool isMilestone = false,
  }) {
    final acc = densityAccum.putIfAbsent(dayIndex, _DensityAccumulator.new);
    acc.count += 1;
    if (isJournal) acc.hasJournal = true;
    if (isAppointment) acc.hasAppointment = true;
    if (isMilestone) acc.hasMilestone = true;

    final date = dayIndexToLogicalDate(dayIndex);
    final monthKey = date.year * 12 + (date.month - 1);
    final mAcc = monthAccum.putIfAbsent(monthKey, () {
      final first = LogicalDate(date.year, date.month, 1);
      final last = LogicalDate(date.year, date.month, first.daysInMonth);
      return _MonthAccumulator(
        year: date.year,
        month: date.month,
        startDay: logicalDateToDayIndex(first),
        endDay: logicalDateToDayIndex(last),
      );
    });
    mAcc.count += 1;
  }

  // --- Life Chapters / Eras ---
  final liveEras = eras.where((e) => e.deletedAtUtc == null).toList();
  final rawSpans = <({
    AtlasEra era,
    int startDay,
    int endDay,
    bool isOngoing,
    String? accentToken,
  })>[];

  for (final era in liveEras) {
    final startDay = isoDateToDayIndex(era.startDate);
    if (startDay == null) continue;
    final parsedEnd = isoDateToDayIndex(era.endDate);
    final isOngoing = parsedEnd == null;
    final endDay = math.max(startDay, parsedEnd ?? (todayDay + 180));
    expandBounds(startDay);
    expandBounds(endDay);
    rawSpans.add((
      era: era,
      startDay: startDay,
      endDay: endDay,
      isOngoing: isOngoing,
      accentToken: era.regionId == null ? null : regionAccentById[era.regionId!],
    ));
  }

  rawSpans.sort((a, b) {
    final startCmp = a.startDay.compareTo(b.startDay);
    if (startCmp != 0) return startCmp;
    return b.endDay.compareTo(a.endDay);
  });

  // Greedy interval lane packing.
  final laneEnds = <int>[];
  final eraSpans = <TimelineEraSpan>[];
  for (final raw in rawSpans) {
    var assignedLane = -1;
    for (var i = 0; i < laneEnds.length; i++) {
      if (raw.startDay > laneEnds[i]) {
        assignedLane = i;
        laneEnds[i] = raw.endDay;
        break;
      }
    }
    if (assignedLane == -1) {
      assignedLane = laneEnds.length;
      laneEnds.add(raw.endDay);
    }
    eraSpans.add(
      TimelineEraSpan(
        era: raw.era,
        startDay: raw.startDay,
        endDay: raw.endDay,
        isOngoing: raw.isOngoing,
        accentToken: raw.accentToken,
        laneIndex: assignedLane,
      ),
    );
  }

  final ledgerItems = <TimelineLedgerItem>[];
  final milestoneItems = <TimelineLedgerItem>[];
  final appointmentItems = <TimelineLedgerItem>[];

  if (enabledLayers.contains(TimelineLayer.chapters)) {
    for (final span in eraSpans) {
      if (!matchesSearch(span.era.title, span.era.subtitle, span.era.notesMd)) {
        continue;
      }
      ledgerItems.add(
        TimelineLedgerItem(
          id: span.era.id,
          kind: TimelineEntryKind.era,
          logicalDate: span.era.startDate,
          dayIndex: span.startDay,
          endDate: span.isOngoing ? null : span.era.endDate,
          endDayIndex: span.endDay,
          title: span.era.title,
          subtitle: span.era.subtitle.isNotEmpty
              ? span.era.subtitle
              : (span.isOngoing ? 'Ongoing chapter' : 'Life chapter'),
          badgeLabel: span.isOngoing ? 'Ongoing' : 'Chapter',
          isFuture: span.startDay > todayDay,
          isHighlighted: span.isOngoing,
        ),
      );
    }
  }

  // --- Milestones ---
  if (enabledLayers.contains(TimelineLayer.milestones)) {
    for (final ms in milestones) {
      if (ms.deletedAtUtc != null) continue;
      final goal = goalById[ms.goalId];
      if (goal == null) continue;

      final String? isoDate;
      if (ms.completedAtUtc != null) {
        isoDate = LogicalDate.fromDateTime(
          DateTime.fromMillisecondsSinceEpoch(ms.completedAtUtc!),
          rolloverHour: rolloverHour,
        ).toIsoString();
      } else {
        isoDate = ms.targetDate;
      }
      final day = isoDateToDayIndex(isoDate);
      if (day == null) continue;

      if (!matchesSearch(ms.title, goal.title, ms.description)) {
        continue;
      }
      expandBounds(day);
      final isDone = ms.completedAtUtc != null;
      final item = TimelineLedgerItem(
        id: ms.id,
        kind: TimelineEntryKind.milestone,
        logicalDate: isoDate!,
        dayIndex: day,
        title: ms.title,
        subtitle: goal.title,
        badgeLabel: isDone ? 'Completed' : 'Milestone',
        goalId: goal.id,
        isPrivate: goal.isPrivate,
        isFuture: day > todayDay,
        isHighlighted: isDone,
        sortTimestampUtc: ms.completedAtUtc ?? 0,
      );
      milestoneItems.add(item);
      ledgerItems.add(item);
      addDensity(day, isMilestone: true);
    }
  }

  // --- Log Nodes & Appointments ---
  for (final view in logNodeViews) {
    final node = view.node;
    if (node.deletedAtUtc != null) continue;
    final isAppt = view.nodeKind == LogNodeKind.appointment;
    if (isAppt && !enabledLayers.contains(TimelineLayer.appointments)) {
      continue;
    }
    if (!isAppt && !enabledLayers.contains(TimelineLayer.logs)) {
      continue;
    }
    if (schemaFilterId != null && schemaFilterId.isNotEmpty) {
      final matchesId = node.schemaId == schemaFilterId;
      final matchesSlug =
          schemaFilterSlug != null && view.schema?.slug == schemaFilterSlug;
      if (!matchesId && !matchesSlug) {
        continue;
      }
    }
    final day = isoDateToDayIndex(node.logicalDate);
    if (day == null) continue;

    final subtitle = view.isEncrypted
        ? 'Encrypted private entry'
        : (view.summaryText.isNotEmpty ? view.summaryText : node.notesMd.trim());
    if (!matchesSearch(
      view.displayTitle,
      view.schema?.name ?? '',
      view.isEncrypted ? '' : subtitle,
    )) {
      continue;
    }

    expandBounds(day);
    final isHighSignificance = view.schema?.slug == 'life_event';
    final item = TimelineLedgerItem(
      id: node.id,
      kind: isAppt ? TimelineEntryKind.appointment : TimelineEntryKind.logNode,
      logicalDate: node.logicalDate,
      dayIndex: day,
      title: view.displayTitle,
      subtitle: subtitle,
      badgeLabel: isAppt
          ? view.status.label
          : (view.schema?.name ?? 'Log'),
      schemaId: node.schemaId,
      isPrivate: node.isPrivate,
      isFuture: day > todayDay,
      isHighlighted: isAppt || isHighSignificance,
      sortTimestampUtc: node.occurredAtUtc,
    );
    if (isAppt) {
      appointmentItems.add(item);
    }
    ledgerItems.add(item);
    addDensity(day, isAppointment: isAppt);
  }

  // --- Journal Days ---
  if (enabledLayers.contains(TimelineLayer.journal)) {
    for (final journal in journalDays) {
      if (journal.deletedAtUtc != null) continue;
      final day = isoDateToDayIndex(journal.logicalDate);
      if (day == null) continue;
      final isEncrypted = journal.encryptedPayload != null;
      final preview = isEncrypted
          ? 'Encrypted journal entry'
          : _condenseJournal(journal.bodyMd);
      if (!matchesSearch(
        'Journal',
        journal.logicalDate,
        isEncrypted ? '' : preview,
      )) {
        continue;
      }
      expandBounds(day);
      ledgerItems.add(
        TimelineLedgerItem(
          id: journal.logicalDate,
          kind: TimelineEntryKind.journalDay,
          logicalDate: journal.logicalDate,
          dayIndex: day,
          title: 'Journal Entry',
          subtitle: preview.isEmpty
              ? '${journal.wordCount} words'
              : preview,
          badgeLabel: '${journal.wordCount} words',
          isPrivate: journal.isPrivate,
          isFuture: day > todayDay,
          sortTimestampUtc: journal.updatedAtUtc,
        ),
      );
      addDensity(day, isJournal: true);
    }
  }

  // --- Tasks ---
  if (enabledLayers.contains(TimelineLayer.tasks)) {
    for (final task in tasks) {
      if (task.deletedAtUtc != null) continue;
      final isMaintenance = task.taskKind == 'maintenance';
      if (isMaintenance) {
        if (task.status != 'done' || task.completedAtUtc == null) continue;
      }
      final iso = isMaintenance
          ? LogicalDate.fromDateTime(
              DateTime.fromMillisecondsSinceEpoch(task.completedAtUtc!),
            ).toIsoString()
          : (task.scheduledDate ?? task.dueDate);
      final day = isoDateToDayIndex(iso);
      if (day == null) continue;
      if (!matchesSearch(task.title, task.notesMd, task.status)) {
        continue;
      }
      expandBounds(day);
      ledgerItems.add(
        TimelineLedgerItem(
          id: task.id,
          kind: TimelineEntryKind.task,
          logicalDate: iso!,
          dayIndex: day,
          title: task.title,
          subtitle: task.notesMd.trim().isNotEmpty
              ? task.notesMd.trim()
              : (isMaintenance
                  ? 'Maintenance completed'
                  : (task.status == 'done' ? 'Completed task' : 'Dated task')),
          badgeLabel: isMaintenance
              ? 'Maintenance'
              : (task.status == 'done' ? 'Done' : 'Task'),
          isPrivate: task.isPrivate,
          isFuture: day > todayDay,
          sortTimestampUtc: task.completedAtUtc ?? task.createdAtUtc,
        ),
      );
      addDensity(day);
    }
  }

  // Add comfortable timeline edge padding.
  final domainMinDay = minDay - 180;
  final domainMaxDay = maxDay + 180;

  milestoneItems.sort(_compareAsc);
  appointmentItems.sort(_compareAsc);
  ledgerItems.sort(_compareAsc);

  final dailyKeys = densityAccum.keys.toList()..sort();
  var maxDailyCount = 0;
  final dailyDensity = <TimelineDensityPoint>[];
  for (final day in dailyKeys) {
    final acc = densityAccum[day]!;
    if (acc.count > maxDailyCount) maxDailyCount = acc.count;
    dailyDensity.add(
      TimelineDensityPoint(
        dayIndex: day,
        count: acc.count,
        hasJournal: acc.hasJournal,
        hasAppointment: acc.hasAppointment,
        hasMilestone: acc.hasMilestone,
      ),
    );
  }

  final monthKeys = monthAccum.keys.toList()..sort();
  var maxMonthlyCount = 0;
  final monthlyDensity = <TimelineMonthDensity>[];
  for (final key in monthKeys) {
    final m = monthAccum[key]!;
    if (m.count > maxMonthlyCount) maxMonthlyCount = m.count;
    monthlyDensity.add(
      TimelineMonthDensity(
        year: m.year,
        month: m.month,
        startDay: m.startDay,
        endDay: m.endDay,
        count: m.count,
      ),
    );
  }

  return TimelineDataset(
    birthDate: birthDate,
    birthDay: birthDay,
    today: today,
    todayDay: todayDay,
    domainMinDay: domainMinDay,
    domainMaxDay: domainMaxDay,
    eraSpans: eraSpans,
    eraLaneCount: math.max(1, laneEnds.length),
    dailyDensity: dailyDensity,
    maxDailyCount: maxDailyCount,
    monthlyDensity: monthlyDensity,
    maxMonthlyCount: maxMonthlyCount,
    milestones: milestoneItems,
    appointments: appointmentItems,
    ledgerItems: ledgerItems,
  );
}

/// Slices [dataset.ledgerItems] in O(log N) using binary search when
/// [syncToViewport] is enabled, preserving overlapping chapter spans.
List<TimelineLedgerItem> queryVisibleLedgerItems(
  TimelineDataset dataset, {
  required int startDay,
  required int endDay,
  required bool syncToViewport,
  required bool newestFirst,
}) {
  final List<TimelineLedgerItem> result;
  if (!syncToViewport) {
    result = List<TimelineLedgerItem>.from(dataset.ledgerItems);
  } else {
    final lo = lowerBoundDay(
      dataset.ledgerItems,
      startDay,
      (item) => item.dayIndex,
    );
    final hi = upperBoundDay(
      dataset.ledgerItems,
      endDay,
      (item) => item.dayIndex,
    );
    result = <TimelineLedgerItem>[];
    final includedEraIds = <String>{};
    for (var i = lo; i < hi; i++) {
      final item = dataset.ledgerItems[i];
      if (item.kind == TimelineEntryKind.era) {
        includedEraIds.add(item.id);
      }
      result.add(item);
    }
    // Include any earlier-started chapters that still overlap [startDay, endDay].
    for (var i = 0; i < lo; i++) {
      final item = dataset.ledgerItems[i];
      if (item.kind == TimelineEntryKind.era &&
          item.endDayIndex != null &&
          item.endDayIndex! >= startDay &&
          includedEraIds.add(item.id)) {
        result.add(item);
      }
    }
  }

  result.sort(newestFirst ? _compareDesc : _compareAsc);
  return result;
}

int _compareAsc(TimelineLedgerItem a, TimelineLedgerItem b) {
  final dayCmp = a.dayIndex.compareTo(b.dayIndex);
  if (dayCmp != 0) return dayCmp;
  final tsCmp = a.sortTimestampUtc.compareTo(b.sortTimestampUtc);
  if (tsCmp != 0) return tsCmp;
  return a.id.compareTo(b.id);
}

int _compareDesc(TimelineLedgerItem a, TimelineLedgerItem b) {
  final dayCmp = b.dayIndex.compareTo(a.dayIndex);
  if (dayCmp != 0) return dayCmp;
  final tsCmp = b.sortTimestampUtc.compareTo(a.sortTimestampUtc);
  if (tsCmp != 0) return tsCmp;
  return b.id.compareTo(a.id);
}

String _condenseJournal(String bodyMd) {
  if (bodyMd.trim().isEmpty) {
    return '';
  }
  final plain = JournalMentionParser.toPlainDisplayText(bodyMd);
  final collapsed = plain.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (collapsed.length <= 140) {
    return collapsed;
  }
  return '${collapsed.substring(0, 137)}…';
}

class _DensityAccumulator {
  int count = 0;
  bool hasJournal = false;
  bool hasAppointment = false;
  bool hasMilestone = false;
}

class _MonthAccumulator {
  _MonthAccumulator({
    required this.year,
    required this.month,
    required this.startDay,
    required this.endDay,
  });

  final int year;
  final int month;
  final int startDay;
  final int endDay;
  int count = 0;
}
