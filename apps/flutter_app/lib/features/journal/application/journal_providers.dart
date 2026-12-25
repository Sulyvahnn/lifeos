import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/db/app_database.dart';
import '../../../core/time/age_calculator.dart';
import '../../../core/time/logical_date.dart';
import '../../atlas/application/atlas_providers.dart';
import '../../atlas/domain/atlas_models.dart';
import '../../log_nodes/application/log_node_providers.dart';
import '../../log_nodes/domain/log_schema_models.dart';
import '../domain/journal_date_formatter.dart';
import '../domain/journal_mention_parser.dart';
import '../domain/journal_models.dart';
import 'journal_repository.dart';

const String kPrefOnThisDayEnabled = 'on_this_day_enabled';

final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  final clock = ref.watch(atlasClockProvider);
  return JournalRepository(
    db: ref.watch(appDatabaseProvider),
    changeLogWriter: ref.watch(changeLogWriterProvider),
    uuidV7: ref.watch(uuidV7Provider),
    nowMs: () => clock().millisecondsSinceEpoch,
  );
});

class OnThisDayEnabledNotifier extends Notifier<bool> {
  bool _hasLocalOverride = false;

  @override
  bool build() {
    _hasLocalOverride = false;
    unawaited(_loadPersisted());
    return true;
  }

  Future<void> _loadPersisted() async {
    final raw = await ref
        .read(appDatabaseProvider)
        .preferencesDao
        .getValue(kPrefOnThisDayEnabled);
    if (!ref.mounted || _hasLocalOverride || raw == null) {
      return;
    }
    state = raw != 'false';
  }

  Future<void> setEnabled(bool enabled) async {
    _hasLocalOverride = true;
    state = enabled;
    await ref
        .read(appDatabaseProvider)
        .preferencesDao
        .setValue(kPrefOnThisDayEnabled, enabled ? 'true' : 'false');
  }
}

final onThisDayEnabledProvider =
    NotifierProvider<OnThisDayEnabledNotifier, bool>(
  OnThisDayEnabledNotifier.new,
);

/// Selected Journal calendar date; `null` follows live Today.
class JournalDateSelectionNotifier extends Notifier<LogicalDate?> {
  @override
  LogicalDate? build() => null;

  void selectDate(LogicalDate date) {
    final today = LogicalDate.today(
      rolloverHour: ref.read(dayRolloverHourProvider),
      clock: ref.read(atlasClockProvider),
    );
    state = date == today ? null : date;
  }

  void selectIsoDate(String iso) {
    final parsed = LogicalDate.tryParse(iso);
    if (parsed != null) {
      selectDate(parsed);
    }
  }

  void goToToday() => state = null;

  void stepDays(int delta) {
    final current = state ??
        LogicalDate.today(
          rolloverHour: ref.read(dayRolloverHourProvider),
          clock: ref.read(atlasClockProvider),
        );
    selectDate(current.addDays(delta));
  }
}

final journalDateSelectionProvider =
    NotifierProvider<JournalDateSelectionNotifier, LogicalDate?>(
  JournalDateSelectionNotifier.new,
);

final activeJournalDateProvider = Provider<LogicalDate>((ref) {
  final override = ref.watch(journalDateSelectionProvider);
  if (override != null) {
    return override;
  }
  return LogicalDate.today(
    rolloverHour: ref.watch(dayRolloverHourProvider),
    clock: ref.watch(atlasClockProvider),
  );
});

final isViewingTodayJournalProvider = Provider<bool>((ref) {
  final selected = ref.watch(activeJournalDateProvider);
  final today = LogicalDate.today(
    rolloverHour: ref.watch(dayRolloverHourProvider),
    clock: ref.watch(atlasClockProvider),
  );
  return selected == today;
});

// -----------------------------------------------------------------------------
// Raw Drift Stream Providers
// -----------------------------------------------------------------------------

final journalDayStreamProvider =
    StreamProvider.family<JournalDay?, String>((ref, logicalDate) {
  return ref.watch(appDatabaseProvider).journalDao.watchJournalDay(logicalDate);
});

final journalConflictsStreamProvider =
    StreamProvider.family<List<JournalConflict>, String>((ref, logicalDate) {
  return ref
      .watch(appDatabaseProvider)
      .journalDao
      .watchUnresolvedConflicts(logicalDate);
});

final dayLogNodesStreamProvider =
    StreamProvider.family<List<LogNode>, String>((ref, logicalDate) {
  return ref
      .watch(appDatabaseProvider)
      .logNodeDao
      .watchLogNodesForDate(logicalDate);
});

final dayLogNodeViewsProvider =
    Provider.family<AsyncValue<List<LogNodeEntryView>>, String>(
  (ref, logicalDate) {
    return buildLogNodeEntryViews(
      nodesAsync: ref.watch(dayLogNodesStreamProvider(logicalDate)),
      bundlesAsync: ref.watch(allLogSchemaBundlesProvider),
    );
  },
);

final dayTasksStreamProvider =
    StreamProvider.family<List<TaskRow>, String>((ref, logicalDate) {
  return ref
      .watch(appDatabaseProvider)
      .journalDao
      .watchTasksForDate(logicalDate);
});

final recentJournalDaysStreamProvider =
    StreamProvider<List<JournalDay>>((ref) {
  return ref.watch(appDatabaseProvider).journalDao.watchRecentJournalDays();
});

final journalMonthJournalDatesStreamProvider =
    StreamProvider.family<List<String>, ({int year, int month})>((ref, ym) {
  final start = LogicalDate(ym.year, ym.month, 1).toIsoString();
  final end = LogicalDate(
    ym.year,
    ym.month,
    LogicalDate.daysIn(ym.year, ym.month),
  ).toIsoString();
  return ref
      .watch(appDatabaseProvider)
      .journalDao
      .watchJournalDatesInRange(start, end);
});

final journalMonthLogDatesStreamProvider =
    StreamProvider.family<List<String>, ({int year, int month})>((ref, ym) {
  final start = LogicalDate(ym.year, ym.month, 1).toIsoString();
  final end = LogicalDate(
    ym.year,
    ym.month,
    LogicalDate.daysIn(ym.year, ym.month),
  ).toIsoString();
  return ref
      .watch(appDatabaseProvider)
      .journalDao
      .watchLogDatesInRange(start, end);
});

// -----------------------------------------------------------------------------
// Day Context: Eras, Milestones & Mentions
// -----------------------------------------------------------------------------

final dayActiveErasProvider =
    Provider.family<List<AtlasEra>, String>((ref, logicalDate) {
  final eras = ref.watch(atlasErasStreamProvider).value ?? const <AtlasEra>[];
  return eras.where((era) {
    if (era.startDate.compareTo(logicalDate) > 0) {
      return false;
    }
    final end = era.endDate;
    return end == null || end.isEmpty || end.compareTo(logicalDate) >= 0;
  }).toList(growable: false);
});

final dayMilestonesProvider =
    Provider.family<List<({AtlasMilestone milestone, AtlasGoal? goal})>, String>(
  (ref, logicalDate) {
    final milestones = ref.watch(atlasMilestonesStreamProvider).value ??
        const <AtlasMilestone>[];
    final goals =
        ref.watch(atlasGoalsStreamProvider).value ?? const <AtlasGoal>[];
    final rolloverHour = ref.watch(dayRolloverHourProvider);
    final goalById = <String, AtlasGoal>{for (final g in goals) g.id: g};

    final matches = <({AtlasMilestone milestone, AtlasGoal? goal})>[];
    for (final m in milestones) {
      final matchesTarget = m.targetDate == logicalDate;
      final completedDate = m.completedAtUtc == null
          ? null
          : LogicalDate.fromDateTime(
              DateTime.fromMillisecondsSinceEpoch(m.completedAtUtc!),
              rolloverHour: rolloverHour,
            ).toIsoString();
      if (matchesTarget || completedDate == logicalDate) {
        matches.add((milestone: m, goal: goalById[m.goalId]));
      }
    }
    return matches;
  },
);

final journalMentionContextProvider = Provider<JournalMentionContext>((ref) {
  final goals =
      ref.watch(atlasGoalsStreamProvider).value ?? const <AtlasGoal>[];
  final regions = ref.watch(atlasAllRegionsStreamProvider).value ??
      const <AtlasRegion>[];
  final milestones = ref.watch(atlasMilestonesStreamProvider).value ??
      const <AtlasMilestone>[];

  final regionNames = <String, String>{for (final r in regions) r.id: r.name};
  final goalTitlesById = <String, String>{};
  final milestoneTitlesById = <String, String>{};
  final milestoneToGoalId = <String, String>{};
  final candidates = <MentionCandidate>[];

  for (final goal in goals) {
    goalTitlesById[goal.id] = goal.title;
    final status = GoalStatus.fromDb(goal.status);
    final regionName = regionNames[goal.regionId];
    final subtitle = regionName == null
        ? status.label
        : '$regionName · ${status.label}';
    candidates.add(
      MentionCandidate(
        type: JournalMentionType.goal,
        id: goal.id,
        title: goal.title,
        subtitle: subtitle,
        isCompletedOrArchived:
            status == GoalStatus.achieved || status == GoalStatus.abandoned,
      ),
    );
  }

  for (final ms in milestones) {
    milestoneTitlesById[ms.id] = ms.title;
    milestoneToGoalId[ms.id] = ms.goalId;
    final goalTitle = goalTitlesById[ms.goalId];
    final completed = ms.completedAtUtc != null;
    candidates.add(
      MentionCandidate(
        type: JournalMentionType.milestone,
        id: ms.id,
        title: ms.title,
        subtitle: goalTitle == null
            ? (completed ? 'Completed' : 'Milestone')
            : (completed ? '$goalTitle · Completed' : goalTitle),
        parentGoalId: ms.goalId,
        isCompletedOrArchived: completed,
      ),
    );
  }

  return JournalMentionContext(
    candidates: candidates,
    goalTitlesById: goalTitlesById,
    milestoneTitlesById: milestoneTitlesById,
    milestoneToGoalId: milestoneToGoalId,
  );
});

// -----------------------------------------------------------------------------
// On This Day Echoes
// -----------------------------------------------------------------------------

final _onThisDayJournalsStreamProvider =
    StreamProvider.family<List<JournalDay>, String>((ref, logicalDate) {
  final parsed = LogicalDate.tryParse(logicalDate);
  if (parsed == null) {
    return Stream<List<JournalDay>>.value(const <JournalDay>[]);
  }
  return ref.watch(appDatabaseProvider).journalDao.watchOnThisDayJournals(
        currentLogicalDate: logicalDate,
        monthDaySuffixes:
            JournalDateFormatter.monthDaySuffixesForOnThisDay(parsed),
      );
});

final _onThisDayLogNodesStreamProvider =
    StreamProvider.family<List<LogNode>, String>((ref, logicalDate) {
  final parsed = LogicalDate.tryParse(logicalDate);
  if (parsed == null) {
    return Stream<List<LogNode>>.value(const <LogNode>[]);
  }
  return ref.watch(appDatabaseProvider).journalDao.watchOnThisDayLogNodes(
        currentLogicalDate: logicalDate,
        monthDaySuffixes:
            JournalDateFormatter.monthDaySuffixesForOnThisDay(parsed),
      );
});

final onThisDayGroupsProvider =
    Provider.family<AsyncValue<List<OnThisDayYearGroup>>, String>(
  (ref, logicalDate) {
    final targetDate = LogicalDate.tryParse(logicalDate);
    if (targetDate == null) {
      return const AsyncValue.data(<OnThisDayYearGroup>[]);
    }

    final journalsAsync =
        ref.watch(_onThisDayJournalsStreamProvider(logicalDate));
    final logViewsAsync = buildLogNodeEntryViews(
      nodesAsync: ref.watch(_onThisDayLogNodesStreamProvider(logicalDate)),
      bundlesAsync: ref.watch(allLogSchemaBundlesProvider),
    );
    final milestonesAsync = ref.watch(atlasMilestonesStreamProvider);
    final mentionCtx = ref.watch(journalMentionContextProvider);
    final rolloverHour = ref.watch(dayRolloverHourProvider);
    final birthDateRaw = ref.watch(profileBirthdateProvider);
    final birthDate =
        birthDateRaw == null ? null : LogicalDate.tryParse(birthDateRaw);

    if (journalsAsync.hasError) {
      return AsyncValue.error(journalsAsync.error!, journalsAsync.stackTrace!);
    }
    if (logViewsAsync.hasError) {
      return AsyncValue.error(logViewsAsync.error!, logViewsAsync.stackTrace!);
    }
    if (milestonesAsync.hasError) {
      return AsyncValue.error(
        milestonesAsync.error!,
        milestonesAsync.stackTrace!,
      );
    }
    if (!journalsAsync.hasValue ||
        !logViewsAsync.hasValue ||
        !milestonesAsync.hasValue) {
      return const AsyncValue.loading();
    }

    final suffixes =
        JournalDateFormatter.monthDaySuffixesForOnThisDay(targetDate).toSet();
    final entriesByYear = <int, List<OnThisDayEntry>>{};

    void addEntry(OnThisDayEntry entry) {
      entriesByYear.putIfAbsent(entry.year, () => <OnThisDayEntry>[]).add(entry);
    }

    for (final day in journalsAsync.requireValue) {
      final parsed = LogicalDate.tryParse(day.logicalDate);
      if (parsed == null || parsed.year >= targetDate.year) {
        continue;
      }
      final isEncrypted = day.encryptedPayload != null;
      final preview = isEncrypted
          ? 'Encrypted private entry'
          : _condensePlainPreview(
              JournalMentionParser.toPlainDisplayText(
                day.bodyMd,
                goalTitlesById: mentionCtx.goalTitlesById,
                milestoneTitlesById: mentionCtx.milestoneTitlesById,
              ),
            );
      addEntry(
        OnThisDayEntry(
          logicalDate: day.logicalDate,
          year: parsed.year,
          yearsAgo: targetDate.year - parsed.year,
          kind: 'journal',
          sourceId: day.logicalDate,
          badgeLabel: 'Journal',
          title: day.logicalDate,
          preview: preview,
          isPrivate: day.isPrivate,
          isEncrypted: isEncrypted,
          isLeapDayFallback: parsed.month == 2 &&
              parsed.day == 29 &&
              targetDate.month == 2 &&
              targetDate.day == 28,
        ),
      );
    }

    for (final view in logViewsAsync.requireValue) {
      final parsed = LogicalDate.tryParse(view.node.logicalDate);
      if (parsed == null || parsed.year >= targetDate.year) {
        continue;
      }
      final isEncrypted = view.node.encryptedPayload != null;
      final preview = isEncrypted
          ? 'Encrypted private entry'
          : _condensePlainPreview(
              view.summaryText.isNotEmpty
                  ? view.summaryText
                  : view.node.notesMd,
            );
      addEntry(
        OnThisDayEntry(
          logicalDate: view.node.logicalDate,
          year: parsed.year,
          yearsAgo: targetDate.year - parsed.year,
          kind: 'log_node',
          sourceId: view.node.id,
          badgeLabel: view.schema?.name ?? 'Log',
          title: view.displayTitle,
          preview: preview,
          isPrivate: view.node.isPrivate,
          isEncrypted: isEncrypted,
          isLeapDayFallback: parsed.month == 2 &&
              parsed.day == 29 &&
              targetDate.month == 2 &&
              targetDate.day == 28,
        ),
      );
    }

    for (final ms in milestonesAsync.requireValue) {
      if (ms.completedAtUtc == null) {
        continue;
      }
      final completedDate = LogicalDate.fromDateTime(
        DateTime.fromMillisecondsSinceEpoch(ms.completedAtUtc!),
        rolloverHour: rolloverHour,
      );
      if (completedDate.year >= targetDate.year) {
        continue;
      }
      final iso = completedDate.toIsoString();
      if (!suffixes.contains(iso.substring(5, 10))) {
        continue;
      }
      final parentTitle = mentionCtx.goalTitlesById[ms.goalId];
      addEntry(
        OnThisDayEntry(
          logicalDate: iso,
          year: completedDate.year,
          yearsAgo: targetDate.year - completedDate.year,
          kind: 'milestone',
          sourceId: ms.id,
          badgeLabel: 'Milestone',
          title: ms.title,
          preview: parentTitle ?? ms.description,
          isLeapDayFallback: completedDate.month == 2 &&
              completedDate.day == 29 &&
              targetDate.month == 2 &&
              targetDate.day == 28,
        ),
      );
    }

    final years = entriesByYear.keys.toList()..sort((a, b) => b.compareTo(a));
    final groups = <OnThisDayYearGroup>[];
    for (final year in years) {
      final entries = entriesByYear[year]!;
      String? ageLabel;
      if (birthDate != null && year >= birthDate.year) {
        final sampleDate = LogicalDate.tryParse(entries.first.logicalDate);
        if (sampleDate != null) {
          final age = AgeCalculator.calculate(
            birthDate: birthDate,
            targetDate: sampleDate,
          );
          if (!age.isBeforeBirth) {
            ageLabel = 'Age ${age.years}';
          }
        }
      }
      groups.add(
        OnThisDayYearGroup(
          year: year,
          yearsAgo: targetDate.year - year,
          ageLabel: ageLabel,
          entries: entries,
        ),
      );
    }
    return AsyncValue.data(groups);
  },
);

String _condensePlainPreview(String text) {
  final collapsed = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (collapsed.length <= 140) {
    return collapsed;
  }
  return '${collapsed.substring(0, 137)}…';
}
