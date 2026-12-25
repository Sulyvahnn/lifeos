import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/core/db/app_database.dart';
import 'package:lifeos_app/core/time/logical_date.dart';
import 'package:lifeos_app/features/data_centre/domain/saved_view_models.dart';
import 'package:lifeos_app/features/timeline/domain/timeline_engine.dart';
import 'package:lifeos_app/features/timeline/domain/timeline_models.dart';

void main() {
  const hlc = '2026-12-24T12:00:00.000Z-0000-test';

  test('logicalDateToDayIndex and dayIndexToLogicalDate round-trip across leap years and centuries', () {
    final samples = <LogicalDate>[
      LogicalDate(1900, 2, 28),
      LogicalDate(1991, 6, 14),
      LogicalDate(2000, 2, 29),
      LogicalDate(2024, 2, 29),
      LogicalDate(2026, 12, 24),
      LogicalDate(2100, 3, 1),
    ];
    for (final date in samples) {
      final idx = logicalDateToDayIndex(date);
      expect(dayIndexToLogicalDate(idx), date);
    }
  });

  test('TimelineViewport focal-point zoom keeps focal calendar day fixed and maps zoom bands accurately', () {
    const vp = TimelineViewport(centerDay: 1000, visibleDays: 4000);
    expect(vp.zoomLevel, TimelineZoomLevel.decades);

    const focalFraction = 0.25;
    final focalDayBefore = vp.startDay + focalFraction * vp.visibleDays;
    final zoomed = vp.zoomedAround(
      scaleFactor: 4.0,
      focalFraction: focalFraction,
      minDay: -5000,
      maxDay: 10000,
    );
    final focalDayAfter = zoomed.startDay + focalFraction * zoomed.visibleDays;
    expect(focalDayAfter, closeTo(focalDayBefore, 1e-6));
    expect(zoomed.zoomLevel, TimelineZoomLevel.years);

    final months = zoomed.copyWith(visibleDays: 120);
    expect(months.zoomLevel, TimelineZoomLevel.months);

    final weeks = zoomed.copyWith(visibleDays: 21);
    expect(weeks.zoomLevel, TimelineZoomLevel.weeks);
  });

  test('buildTimelineDataset packs overlapping eras into non-overlapping lanes and slices ledger via binary search', () {
    final birth = LogicalDate(1991, 6, 14);
    final today = LogicalDate(2026, 12, 24);
    final eras = <AtlasEra>[
      const AtlasEra(
        id: 'e1',
        title: 'Chapter A',
        subtitle: '',
        startDate: '2015-01-01',
        endDate: '2020-12-31',
        notesMd: '',
        source: 'test',
        updatedHlc: hlc,
      ),
      const AtlasEra(
        id: 'e2',
        title: 'Chapter B (Overlap)',
        subtitle: '',
        startDate: '2018-06-01',
        endDate: '2022-06-01',
        notesMd: '',
        source: 'test',
        updatedHlc: hlc,
      ),
      const AtlasEra(
        id: 'e3',
        title: 'Chapter C (Sequential)',
        subtitle: '',
        startDate: '2021-01-01',
        endDate: null,
        notesMd: '',
        source: 'test',
        updatedHlc: hlc,
      ),
    ];
    final journals = <JournalDay>[
      const JournalDay(
        logicalDate: '2016-05-10',
        bodyMd: 'Old memory',
        isPrivate: false,
        wordCount: 2,
        source: 'test',
        createdAtUtc: 1,
        updatedAtUtc: 1,
        updatedHlc: hlc,
      ),
      const JournalDay(
        logicalDate: '2026-12-20',
        bodyMd: 'Recent reflection',
        isPrivate: false,
        wordCount: 2,
        source: 'test',
        createdAtUtc: 2,
        updatedAtUtc: 2,
        updatedHlc: hlc,
      ),
    ];

    final dataset = buildTimelineDataset(
      birthDate: birth,
      today: today,
      eras: eras,
      regions: const [],
      goals: const [],
      milestones: const [],
      logNodeViews: const [],
      journalDays: journals,
      tasks: const [],
      config: const TimelineViewConfig(),
    );

    expect(dataset.eraLaneCount, 2);
    final byId = {for (final s in dataset.eraSpans) s.era.id: s};
    expect(byId['e1']!.laneIndex, 0);
    expect(byId['e2']!.laneIndex, 1);
    expect(byId['e3']!.laneIndex, 0);
    expect(byId['e3']!.isOngoing, isTrue);

    // Slice only 2019: includes overlapping Chapters A and B, excludes 2016/2026 journals.
    final visible2019 = queryVisibleLedgerItems(
      dataset,
      startDay: logicalDateToDayIndex(LogicalDate(2019, 1, 1)),
      endDay: logicalDateToDayIndex(LogicalDate(2019, 12, 31)),
      syncToViewport: true,
      newestFirst: true,
    );
    expect(visible2019.map((i) => i.id).toSet(), {'e1', 'e2'});

    // Unsynced feed returns all 5 items.
    final allItems = queryVisibleLedgerItems(
      dataset,
      startDay: logicalDateToDayIndex(LogicalDate(2019, 1, 1)),
      endDay: logicalDateToDayIndex(LogicalDate(2019, 12, 31)),
      syncToViewport: false,
      newestFirst: false,
    );
    expect(allItems.length, 5);
  });
}
