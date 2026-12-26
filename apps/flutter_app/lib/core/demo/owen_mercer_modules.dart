import 'dart:convert';

import 'package:drift/drift.dart';

import '../../app/providers.dart';
import '../../features/atlas/domain/atlas_models.dart';
import '../../features/data_centre/domain/saved_view_models.dart';
import '../../features/journal/domain/journal_mention_parser.dart';
import '../../features/journal/domain/journal_models.dart';
import '../../features/log_nodes/domain/log_schema_models.dart';
import '../../features/log_nodes/domain/starter_log_schemas.dart';
import '../db/app_database.dart';
import 'premade_profile_manifest.dart';
import 'premade_profile_module.dart';

/// Shared deterministic ID slots for Owen Mercer's premade profile.
abstract final class _OwenSlots {
  // Regions (100..104)
  static const int regFamily = 100;
  static const int regCareer = 101;
  static const int regFitness = 102;
  static const int regFinances = 103;
  static const int regGaming = 104;

  // Goals (200..209)
  static const int goalCabinTrip = 200;
  static const int goalScreenFree = 201;
  static const int goalWayfindingMasterplan = 202;
  static const int goalPlaybookAchieved = 203;
  static const int goalRun500 = 204;
  static const int goalAvgSleep = 205;
  static const int goalEmergencyFund = 206;
  static const int goalEducationWillDrift = 207;
  static const int goalRpgBacklog = 208;
  static const int goalBoardGame = 209;

  // Milestones (300..314)
  static const int msCabinDates = 300;
  static const int msCabinBook = 301;
  static const int msCabinGear = 302;
  static const int msCabinDrive = 303;

  static const int msWayfindingAudit = 304;
  static const int msWayfindingGrid = 305;
  static const int msWayfindingAda = 306;
  static const int msWayfindingSignoff = 307;

  static const int msRespTransfer = 308;
  static const int msWillDraft = 309;
  static const int msExecutorSign = 310;

  static const int msRpgBg3 = 311;
  static const int msRpgHollow = 312;
  static const int msRpgDisco = 313;
  static const int msRpgRetro = 314;

  // Life Chapters / Eras (400..404)
  static const int eraFatherhoodStudio = 400;
  static const int eraCivicTransit = 401;
  static const int eraFirstApt = 402;
  static const int eraDesignDegree = 403;
  static const int eraChildhood = 404;

  // Schemas (500..504)
  static const int schemaSleep = 500;
  static const int schemaWorkout = 501;
  static const int schemaAppointment = 502;
  static const int schemaLifeEvent = 503;
  static const int schemaCaffeine = 504;

  // Log Nodes (600..616)
  static const int logWorkout1 = 600;
  static const int logWorkout2 = 601;
  static const int logWorkout3 = 602;
  static const int logWorkout4 = 603;
  static const int logWorkout5 = 604;
  static const int logSleep1 = 605;
  static const int logSleep2 = 606;
  static const int logSleep3 = 607;
  static const int logSleep4 = 608;
  static const int logStrengthWorkout = 609;
  static const int logApptBoard = 610;
  static const int logApptLeo = 611;
  static const int logEventStudio = 612;
  static const int logEventBike = 613;
  static const int logCaffeine1 = 614;
  static const int logCaffeine2 = 615;
  static const int logEventPlaybookDraft = 616;

  // Tasks (700..710)
  static const int taskLine2Arrows = 700;
  static const int taskLeoBoots = 701;
  static const int taskTempoLoop = 702;
  static const int taskRespTransfer = 703;
  static const int taskCoopController = 704;
  static const int taskInboxDeckLights = 705;
  static const int taskRolledOverInvoice = 706;
  static const int taskRecurringMobility = 707;
  static const int taskMaintCatchUpSam = 708;
  static const int taskMaintHvacFilter = 709;
  static const int taskMaintDeepCleanFridge = 710;

  // Entity Links (800..819)
  static const int linkJournalMasterplan = 800;
  static const int linkJournalAda = 801;
  static const int linkJournalBg3 = 802;
  static const int linkJournalCabin = 803;
  static const int linkJournalEduDrift = 804;
  static const int linkTaskLine2 = 805;
  static const int linkTaskBoots = 806;
  static const int linkTaskTempo = 807;
  static const int linkTaskResp = 808;
  static const int linkTaskCoop = 809;
  static const int linkLogWorkout1 = 810;
  static const int linkLogWorkout2 = 811;
  static const int linkLogWorkout3 = 812;
  static const int linkLogSleep1 = 813;
  static const int linkApptBoard = 814;
  static const int linkEventBike = 815;
  static const int linkStrengthWorkout = 816;
  static const int linkJournalCabinBook = 817;
  static const int linkJournalOtdPlaybook = 818;
  static const int linkTaskMobility = 819;

  // Notification States (900..901)
  static const int notifTaskLine2 = 900;
  static const int notifApptBoard = 901;

  // Phase 2 Data Centre Log Nodes (620..639)
  static const int logSleep5 = 620;
  static const int logSleep6 = 621;
  static const int logSleep7 = 622;
  static const int logSleep8 = 623;
  static const int logSleep9 = 624;
  static const int logSleep10 = 625;
  static const int logSleep11 = 626;
  static const int logSleep12 = 627;

  static const int logCaffeine3 = 628;
  static const int logCaffeine4 = 629;
  static const int logCaffeine5 = 630;
  static const int logCaffeine6 = 631;
  static const int logCaffeine7 = 632;
  static const int logCaffeine8 = 633;
  static const int logCaffeine9 = 634;
  static const int logCaffeine10 = 635;

  static const int logEventGrad = 636;
  static const int logEventWedding = 637;
  static const int logEventLeoBirth = 638;
  static const int logWorkoutMobility = 639;

  // Phase 2 Saved Views (950..953)
  static const int viewRunningLogbook = 950;
  static const int viewSleepTrend = 951;
  static const int viewCoffeeSleep = 952;
  static const int viewLifeArc = 953;
}

/// Seeds Owen Mercer's core identity preferences (`profile_name`,
/// `profile_birthdate`, `profile_bio`).
class ProfilePrefsDemoModule extends PremadeProfileModule {
  @override
  String get moduleId => 'profile_prefs';

  @override
  int get moduleVersion => 1;

  @override
  String get featureLabel => 'Profile Identity & Age';

  @override
  Future<void> seed(PremadeSeedContext ctx) async {
    const entries = <String, String>{
      kPrefProfileName: 'Owen Mercer',
      kPrefProfileBirthdate: '1991-06-14',
      kPrefProfileBio:
          '35 · Wayfinding & signage consultant · Husband to Maya, dad to Leo (4)',
    };

    for (final entry in entries.entries) {
      final existing = await ctx.db.preferencesDao.getValue(entry.key);
      final canWrite = existing == null ||
          existing.trim().isEmpty ||
          ctx.wasPreviouslyTracked(PremadeBuckets.preferences, entry.key);
      if (canWrite) {
        await ctx.db.preferencesDao
            .setValue(entry.key, entry.value, nowMs: ctx.nowMs);
        ctx.track(PremadeBuckets.preferences, entry.key);
      }
    }
  }
}

/// Seeds Owen Mercer's 5 Atlas Regions, 10 Goals (all modes, statuses,
/// privacy, and 19-day drift example), 15 Milestones, and 5 Life Chapters.
class AtlasDemoModule extends PremadeProfileModule {
  @override
  String get moduleId => 'atlas';

  @override
  int get moduleVersion => 1;

  @override
  String get featureLabel => 'Atlas Regions, Goals, Milestones & Life Chapters';

  @override
  Future<void> seed(PremadeSeedContext ctx) async {
    final db = ctx.db;
    final today = ctx.today;
    final nowMs = ctx.nowMs;
    final hlc = ctx.hlc;
    final src = ctx.source;

    int msAgo(int days) => nowMs - days * Duration.millisecondsPerDay;

    // --- Regions ---
    final regFamily = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasRegions,
      slot: _OwenSlots.regFamily,
      daysAgo: 90,
    );
    final regCareer = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasRegions,
      slot: _OwenSlots.regCareer,
      daysAgo: 90,
    );
    final regFitness = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasRegions,
      slot: _OwenSlots.regFitness,
      daysAgo: 90,
    );
    final regFinances = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasRegions,
      slot: _OwenSlots.regFinances,
      daysAgo: 90,
    );
    final regGaming = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasRegions,
      slot: _OwenSlots.regGaming,
      daysAgo: 90,
    );

    final regions = <AtlasRegionsCompanion>[
      AtlasRegionsCompanion.insert(
        id: regFamily,
        name: 'Family',
        description: const Value(
          'Maya, Leo (4), slow weekends, and home traditions.',
        ),
        iconKey: const Value('groups'),
        accentToken: const Value('accent'),
        sortOrder: const Value(0),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasRegionsCompanion.insert(
        id: regCareer,
        name: 'Wayfinding Career',
        description: const Value(
          'Transit signage systems, spatial legibility, and studio consulting.',
        ),
        iconKey: const Value('explore'),
        accentToken: const Value('accent'),
        sortOrder: const Value(1),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasRegionsCompanion.insert(
        id: regFitness,
        name: 'Fitness',
        description: const Value(
          'Running, kettlebell strength, and steady recovery.',
        ),
        iconKey: const Value('favorite'),
        accentToken: const Value(null),
        sortOrder: const Value(2),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasRegionsCompanion.insert(
        id: regFinances,
        name: 'Finances',
        description: const Value(
          "Family runway, Leo's education fund, and consulting cashflow.",
        ),
        iconKey: const Value('account_balance'),
        accentToken: const Value(null),
        sortOrder: const Value(3),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasRegionsCompanion.insert(
        id: regGaming,
        name: 'Gaming',
        description: const Value(
          'Co-op evenings with Maya, narrative RPGs, and tabletop design.',
        ),
        iconKey: const Value('sports_esports'),
        accentToken: const Value('muted'),
        sortOrder: const Value(4),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
    ];

    for (final region in regions) {
      await db.into(db.atlasRegions).insertOnConflictUpdate(region);
      ctx.track(PremadeBuckets.atlasRegions, region.id.value);
    }

    // --- Goals ---
    final gCabin = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalCabinTrip,
      daysAgo: 10,
    );
    final gScreenFree = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalScreenFree,
      daysAgo: 8,
    );
    final gMasterplan = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalWayfindingMasterplan,
      daysAgo: 35,
    );
    final gPlaybook = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalPlaybookAchieved,
      daysAgo: 120,
    );
    final gRun500 = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalRun500,
      daysAgo: 15,
    );
    final gSleep = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalAvgSleep,
      daysAgo: 12,
    );
    final gEmergency = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalEmergencyFund,
      daysAgo: 10,
    );
    final gEduDrift = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalEducationWillDrift,
      daysAgo: 21,
    );
    final gRpg = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalRpgBacklog,
      daysAgo: 18,
    );
    final gBoardGame = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalBoardGame,
      daysAgo: 45,
    );

    final runRule = MetricRule(
      schemaId: 'workout',
      fieldKey: 'distance_km',
      aggregation: MetricAggregation.sum,
      targetValue: 500,
      windowStart: '${today.year}-01-01',
      windowEnd: '${today.year}-12-31',
    );
    const sleepRule = MetricRule(
      schemaId: 'sleep',
      fieldKey: 'duration_hrs',
      aggregation: MetricAggregation.avg,
      targetValue: 7.5,
    );

    final goals = <AtlasGoalsCompanion>[
      AtlasGoalsCompanion.insert(
        id: gCabin,
        regionId: regFamily,
        title: "Plan Maya & Leo's Coastal Cabin Trip",
        descriptionMd: const Value(
          'Long weekend near the tide pools with trail carriers, rain boots, '
          'and zero work laptops.',
        ),
        status: const Value('active'),
        targetDate: Value(today.addDays(75).toIsoString()),
        progressMode: const Value('milestones'),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasGoalsCompanion.insert(
        id: gScreenFree,
        regionId: regFamily,
        title: 'Screen-Free Sunday Mornings with Leo',
        descriptionMd: const Value(
          'Pancakes, chalk maps on the driveway, and library visits before noon.',
        ),
        status: const Value('active'),
        progressMode: const Value('manual'),
        manualProgressPct: const Value(75),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasGoalsCompanion.insert(
        id: gMasterplan,
        regionId: regCareer,
        title: 'Deliver Metro Rail Wayfinding Masterplan',
        descriptionMd: const Value(
          'Full station-to-street directional signage system, bilingual '
          'pictogram grid, and accessibility sightlines across 14 stations.',
        ),
        status: const Value('active'),
        targetDate: Value(today.addDays(120).toIsoString()),
        progressMode: const Value('milestones'),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasGoalsCompanion.insert(
        id: gPlaybook,
        regionId: regCareer,
        title: 'Publish Civic Signage Legibility Playbook',
        descriptionMd: const Value(
          'Open studio reference covering x-height ratios, glare testing, '
          'and high-contrast arrows for municipal teams.',
        ),
        status: const Value('achieved'),
        achievedAtUtc: Value(msAgo(40)),
        progressMode: const Value('manual'),
        manualProgressPct: const Value(100),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasGoalsCompanion.insert(
        id: gRun500,
        regionId: regFitness,
        title: 'Run 500 km This Year',
        descriptionMd: const Value(
          'Steady aerobic base mixed with Saturday tempo loops before Leo wakes.',
        ),
        status: const Value('active'),
        targetDate: Value('${today.year}-12-31'),
        progressMode: const Value('log_metric'),
        metricRuleJson: Value(runRule.toJsonString()),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasGoalsCompanion.insert(
        id: gSleep,
        regionId: regFitness,
        title: 'Average 7.5h Sleep',
        descriptionMd: const Value(
          'Lights out by 10:45 PM on weeknights so early mornings stay sharp.',
        ),
        status: const Value('active'),
        progressMode: const Value('log_metric'),
        metricRuleJson: Value(sleepRule.toJsonString()),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasGoalsCompanion.insert(
        id: gEmergency,
        regionId: regFinances,
        title: 'Grow Family Emergency Fund to 6 Months',
        descriptionMd: const Value(
          'Keep six full months of household expenses and studio buffer in '
          'high-interest savings.',
        ),
        status: const Value('active'),
        progressMode: const Value('manual'),
        manualProgressPct: const Value(68),
        isPrivate: const Value(true),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasGoalsCompanion.insert(
        id: gEduDrift,
        regionId: regFinances,
        title: "Rebalance Leo's Education Fund & Will Review",
        descriptionMd: const Value(
          'Check annual RESP allocation and finalize updated guardianship '
          'clauses with Maya and our lawyer.',
        ),
        status: const Value('active'),
        targetDate: Value(today.addDays(45).toIsoString()),
        progressMode: const Value('milestones'),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasGoalsCompanion.insert(
        id: gRpg,
        regionId: regGaming,
        title: 'Finish Narrative RPG Backlog',
        descriptionMd: const Value(
          'One focused story game at a time instead of bouncing across six.',
        ),
        status: const Value('active'),
        progressMode: const Value('milestones'),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasGoalsCompanion.insert(
        id: gBoardGame,
        regionId: regGaming,
        title: 'Design a Wayfinding-Themed Board Game',
        descriptionMd: const Value(
          'Small-box transit map deduction prototype — paused until the Metro '
          'masterplan wraps.',
        ),
        status: const Value('paused'),
        progressMode: const Value('manual'),
        manualProgressPct: const Value(20),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
    ];

    for (final goal in goals) {
      await db.into(db.atlasGoals).insertOnConflictUpdate(goal);
      ctx.track(PremadeBuckets.atlasGoals, goal.id.value);
    }

    // --- Milestones ---
    final milestones = <AtlasMilestonesCompanion>[
      // Cabin trip (2/4 -> 50%)
      AtlasMilestonesCompanion.insert(
        id: ctx.resolveUuidV7(
          bucket: PremadeBuckets.atlasMilestones,
          slot: _OwenSlots.msCabinDates,
          daysAgo: 9,
        ),
        goalId: gCabin,
        title: 'Align spring dates with Maya',
        completedAtUtc: Value(msAgo(7)),
        sortOrder: const Value(0),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasMilestonesCompanion.insert(
        id: ctx.resolveUuidV7(
          bucket: PremadeBuckets.atlasMilestones,
          slot: _OwenSlots.msCabinBook,
          daysAgo: 9,
        ),
        goalId: gCabin,
        title: 'Book cedar cabin near tide pools',
        completedAtUtc: Value(msAgo(4)),
        sortOrder: const Value(1),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasMilestonesCompanion.insert(
        id: ctx.resolveUuidV7(
          bucket: PremadeBuckets.atlasMilestones,
          slot: _OwenSlots.msCabinGear,
          daysAgo: 9,
        ),
        goalId: gCabin,
        title: "Pack Leo's rain boots & beach layers",
        targetDate: Value(today.addDays(65).toIsoString()),
        sortOrder: const Value(2),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasMilestonesCompanion.insert(
        id: ctx.resolveUuidV7(
          bucket: PremadeBuckets.atlasMilestones,
          slot: _OwenSlots.msCabinDrive,
          daysAgo: 9,
        ),
        goalId: gCabin,
        title: 'Map scenic ferry & picnic stops',
        targetDate: Value(today.addDays(72).toIsoString()),
        sortOrder: const Value(3),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),

      // Metro Rail Wayfinding Masterplan (3/4 -> 75%)
      AtlasMilestonesCompanion.insert(
        id: ctx.resolveUuidV7(
          bucket: PremadeBuckets.atlasMilestones,
          slot: _OwenSlots.msWayfindingAudit,
          daysAgo: 30,
        ),
        goalId: gMasterplan,
        title: 'Complete peak-hour sightlines audit',
        completedAtUtc: Value(msAgo(26)),
        sortOrder: const Value(0),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasMilestonesCompanion.insert(
        id: ctx.resolveUuidV7(
          bucket: PremadeBuckets.atlasMilestones,
          slot: _OwenSlots.msWayfindingGrid,
          daysAgo: 28,
        ),
        goalId: gMasterplan,
        title: 'Finalize multilingual pictogram grid',
        completedAtUtc: Value(msAgo(14)),
        sortOrder: const Value(1),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasMilestonesCompanion.insert(
        id: ctx.resolveUuidV7(
          bucket: PremadeBuckets.atlasMilestones,
          slot: _OwenSlots.msWayfindingAda,
          daysAgo: 20,
        ),
        goalId: gMasterplan,
        title: 'Pass tactile braille & accessibility review',
        completedAtUtc: Value(msAgo(3)),
        sortOrder: const Value(2),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasMilestonesCompanion.insert(
        id: ctx.resolveUuidV7(
          bucket: PremadeBuckets.atlasMilestones,
          slot: _OwenSlots.msWayfindingSignoff,
          daysAgo: 20,
        ),
        goalId: gMasterplan,
        title: 'City transit board final sign-off',
        targetDate: Value(today.addDays(110).toIsoString()),
        sortOrder: const Value(3),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),

      // Drifting Finances goal (1/3 -> 33%, last touched 19d ago -> Untouched 19d)
      AtlasMilestonesCompanion.insert(
        id: ctx.resolveUuidV7(
          bucket: PremadeBuckets.atlasMilestones,
          slot: _OwenSlots.msRespTransfer,
          daysAgo: 21,
        ),
        goalId: gEduDrift,
        title: 'Download current RESP fund allocation sheet',
        completedAtUtc: Value(msAgo(19)),
        sortOrder: const Value(0),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasMilestonesCompanion.insert(
        id: ctx.resolveUuidV7(
          bucket: PremadeBuckets.atlasMilestones,
          slot: _OwenSlots.msWillDraft,
          daysAgo: 21,
        ),
        goalId: gEduDrift,
        title: 'Draft updated guardianship notes with Maya',
        sortOrder: const Value(1),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasMilestonesCompanion.insert(
        id: ctx.resolveUuidV7(
          bucket: PremadeBuckets.atlasMilestones,
          slot: _OwenSlots.msExecutorSign,
          daysAgo: 21,
        ),
        goalId: gEduDrift,
        title: 'Sign revised will with estate lawyer',
        sortOrder: const Value(2),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),

      // Narrative RPG Backlog (2/4 -> 50%)
      AtlasMilestonesCompanion.insert(
        id: ctx.resolveUuidV7(
          bucket: PremadeBuckets.atlasMilestones,
          slot: _OwenSlots.msRpgBg3,
          daysAgo: 18,
        ),
        goalId: gRpg,
        title: "Baldur's Gate 3 Act 2 co-op with Maya",
        completedAtUtc: Value(msAgo(6)),
        sortOrder: const Value(0),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasMilestonesCompanion.insert(
        id: ctx.resolveUuidV7(
          bucket: PremadeBuckets.atlasMilestones,
          slot: _OwenSlots.msRpgHollow,
          daysAgo: 18,
        ),
        goalId: gRpg,
        title: 'Hollow Knight pantheon run',
        completedAtUtc: Value(msAgo(11)),
        sortOrder: const Value(1),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasMilestonesCompanion.insert(
        id: ctx.resolveUuidV7(
          bucket: PremadeBuckets.atlasMilestones,
          slot: _OwenSlots.msRpgDisco,
          daysAgo: 18,
        ),
        goalId: gRpg,
        title: 'Disco Elysium weekend replay',
        sortOrder: const Value(2),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasMilestonesCompanion.insert(
        id: ctx.resolveUuidV7(
          bucket: PremadeBuckets.atlasMilestones,
          slot: _OwenSlots.msRpgRetro,
          daysAgo: 18,
        ),
        goalId: gRpg,
        title: 'Archive retro handheld saves',
        sortOrder: const Value(3),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
    ];

    for (final ms in milestones) {
      await db.into(db.atlasMilestones).insertOnConflictUpdate(ms);
      ctx.track(PremadeBuckets.atlasMilestones, ms.id.value);
    }

    // --- Life Chapters / Eras ---
    final eras = <AtlasErasCompanion>[
      AtlasErasCompanion.insert(
        id: ctx.resolveUuidV7(
          bucket: PremadeBuckets.atlasEras,
          slot: _OwenSlots.eraFatherhoodStudio,
          daysAgo: 60,
        ),
        title: 'Fatherhood & Independent Wayfinding Practice',
        subtitle: const Value('Maya, Leo & Mercer Spatial Studio'),
        startDate: '2022-04-01',
        regionId: Value(regFamily),
        notesMd: const Value(
          'Balancing independent civic signage consulting with preschool runs '
          'and slow family mornings.',
        ),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasErasCompanion.insert(
        id: ctx.resolveUuidV7(
          bucket: PremadeBuckets.atlasEras,
          slot: _OwenSlots.eraCivicTransit,
          daysAgo: 60,
        ),
        title: 'Lead Signage Architect — Civic Transit Studio',
        subtitle: const Value('Airport concourses & urban rail'),
        startDate: '2018-03-01',
        endDate: const Value('2022-03-31'),
        regionId: Value(regCareer),
        notesMd: const Value(
          'Led cross-disciplinary teams designing high-traffic transit clarity '
          'and accessibility systems.',
        ),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasErasCompanion.insert(
        id: ctx.resolveUuidV7(
          bucket: PremadeBuckets.atlasEras,
          slot: _OwenSlots.eraFirstApt,
          daysAgo: 60,
        ),
        title: 'First Apartment & Co-Op Nights with Maya',
        subtitle: const Value('Learning to cook & build a home'),
        startDate: '2015-08-15',
        endDate: const Value('2018-02-28'),
        regionId: Value(regFamily),
        notesMd: const Value(
          'Tiny kitchen, second-hand dining table, and long Friday co-op '
          'campaign sessions.',
        ),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasErasCompanion.insert(
        id: ctx.resolveUuidV7(
          bucket: PremadeBuckets.atlasEras,
          slot: _OwenSlots.eraDesignDegree,
          daysAgo: 60,
        ),
        title: 'Environmental & Industrial Design Degree',
        subtitle: const Value('Typography, architecture & cartography'),
        startDate: '2009-09-01',
        endDate: const Value('2013-05-31'),
        regionId: Value(regCareer),
        notesMd: const Value(
          'Discovered wayfinding while sketching campus pedestrian flow diagrams.',
        ),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      AtlasErasCompanion.insert(
        id: ctx.resolveUuidV7(
          bucket: PremadeBuckets.atlasEras,
          slot: _OwenSlots.eraChildhood,
          daysAgo: 60,
        ),
        title: 'Childhood & Early Mapmaking',
        subtitle: const Value('Hand-drawn dungeon maps & bike trails'),
        startDate: '1991-06-14',
        endDate: const Value('2009-08-31'),
        regionId: Value(regGaming),
        notesMd: const Value(
          'Graph-paper game levels, camping trips, and taking apart atlases.',
        ),
        source: Value(src),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
    ];

    for (final era in eras) {
      await db.into(db.atlasEras).insertOnConflictUpdate(era);
      ctx.track(PremadeBuckets.atlasEras, era.id.value);
    }
  }
}

/// Seeds realistic Sleep/Workout schemas + log nodes, sparse journal days,
/// tasks, and entity links powering Owen's live `log_metric` rollups, reverse
/// activity timelines, and FTS5 search.
class AtlasActivityDemoModule extends PremadeProfileModule {
  @override
  String get moduleId => 'atlas_activity';

  @override
  int get moduleVersion => 1;

  @override
  String get featureLabel => 'Sample Logs, Journals, Tasks & Goal Backlinks';

  @override
  Future<void> seed(PremadeSeedContext ctx) async {
    final db = ctx.db;
    final today = ctx.today;
    final nowMs = ctx.nowMs;
    final hlc = ctx.hlc;
    final src = ctx.source;

    int msAgo(int days) => nowMs - days * Duration.millisecondsPerDay;
    String dateAgo(int days) => today.addDays(-days).toIsoString();

    // Ensure `sleep` and `workout` schemas exist without hijacking user schemas.
    final sleepSchemaId = await _ensureSchema(
      ctx: ctx,
      slug: 'sleep',
      fallbackSlot: _OwenSlots.schemaSleep,
      name: 'Sleep',
      iconKey: 'bedtime',
      quickAddOrder: 1,
      definitionJson: kStarterSleepDefinition.toJsonString(),
    );
    final workoutSchemaId = await _ensureSchema(
      ctx: ctx,
      slug: 'workout',
      fallbackSlot: _OwenSlots.schemaWorkout,
      name: 'Workout',
      iconKey: 'fitness_center',
      quickAddOrder: 2,
      prefillLastValues: true,
      definitionJson: kStarterWorkoutDefinition.toJsonString(),
    );

    // Clamp workout dates inside current year so windowStart/windowEnd always match.
    String workoutDate(int daysAgo) {
      final candidate = today.addDays(-daysAgo);
      return candidate.year == today.year
          ? candidate.toIsoString()
          : '${today.year}-01-01';
    }

    // 5 workouts totaling 142.5 km (29% of 500 km).
    final workoutLogs = <({int slot, int daysAgo, String title, double km, int min, String notes})>[
      (
        slot: _OwenSlots.logWorkout1,
        daysAgo: 1,
        title: 'Riverfront Easy Run',
        km: 12.5,
        min: 68,
        notes: 'Steady cadence before school drop-off with Leo.',
      ),
      (
        slot: _OwenSlots.logWorkout2,
        daysAgo: 3,
        title: 'Neighborhood Tempo Loop',
        km: 18.0,
        min: 94,
        notes: 'Good negative splits along the greenway.',
      ),
      (
        slot: _OwenSlots.logWorkout3,
        daysAgo: 5,
        title: 'Trail Progression Run',
        km: 32.0,
        min: 175,
        notes: 'Long endurance test checking wayfinding trail markers.',
      ),
      (
        slot: _OwenSlots.logWorkout4,
        daysAgo: 8,
        title: 'Park Hills & Strides',
        km: 38.0,
        min: 205,
        notes: 'Cumulative base block from morning intervals.',
      ),
      (
        slot: _OwenSlots.logWorkout5,
        daysAgo: 10,
        title: 'Base Endurance Block',
        km: 42.0,
        min: 228,
        notes: 'Comfortable aerobic pace with Maya meeting at the coffee stop.',
      ),
    ];

    final logIds = <int, String>{};
    for (final w in workoutLogs) {
      final id = ctx.resolveUuidV7(
        bucket: PremadeBuckets.logNodes,
        slot: w.slot,
        daysAgo: w.daysAgo,
      );
      logIds[w.slot] = id;
      await db.into(db.logNodes).insertOnConflictUpdate(
            LogNodesCompanion.insert(
              id: id,
              schemaId: workoutSchemaId,
              schemaVersion: 1,
              logicalDate: workoutDate(w.daysAgo),
              occurredAtUtc: msAgo(w.daysAgo),
              status: const Value('logged'),
              title: Value(w.title),
              payloadJson: Value(
                '{"session_type":"Running","duration_min":${w.min},"distance_km":${w.km}}',
              ),
              notesMd: Value(w.notes),
              source: Value(src),
              createdAtUtc: msAgo(w.daysAgo),
              updatedHlc: hlc,
              deletedAtUtc: const Value<int?>(null),
            ),
          );
      ctx.track(PremadeBuckets.logNodes, id);
    }

    // 4 sleep logs averaging 7.1 hrs (95% of 7.5 hrs).
    final sleepLogs = <({int slot, int daysAgo, double hrs, int quality, String notes})>[
      (
        slot: _OwenSlots.logSleep1,
        daysAgo: 0,
        hrs: 7.4,
        quality: 4,
        notes: 'Quiet night, woke up right before the alarm.',
      ),
      (
        slot: _OwenSlots.logSleep2,
        daysAgo: 1,
        hrs: 6.8,
        quality: 3,
        notes: 'Late Co-op Baldur’s Gate session with Maya.',
      ),
      (
        slot: _OwenSlots.logSleep3,
        daysAgo: 2,
        hrs: 7.2,
        quality: 4,
        notes: 'Solid stretch after evening kettlebells.',
      ),
      (
        slot: _OwenSlots.logSleep4,
        daysAgo: 4,
        hrs: 7.0,
        quality: 4,
        notes: 'Leo slept straight through the storm.',
      ),
    ];

    for (final s in sleepLogs) {
      final id = ctx.resolveUuidV7(
        bucket: PremadeBuckets.logNodes,
        slot: s.slot,
        daysAgo: s.daysAgo,
      );
      logIds[s.slot] = id;
      await db.into(db.logNodes).insertOnConflictUpdate(
            LogNodesCompanion.insert(
              id: id,
              schemaId: sleepSchemaId,
              schemaVersion: 1,
              logicalDate: dateAgo(s.daysAgo),
              occurredAtUtc: msAgo(s.daysAgo),
              status: const Value('logged'),
              title: const Value('Sleep'),
              payloadJson: Value(
                '{"duration_hrs":${s.hrs},"quality":${s.quality}}',
              ),
              notesMd: Value(s.notes),
              source: Value(src),
              createdAtUtc: msAgo(s.daysAgo),
              updatedHlc: hlc,
              deletedAtUtc: const Value<int?>(null),
            ),
          );
      ctx.track(PremadeBuckets.logNodes, id);
    }

    // --- Sparse Journal Days (skip dates with non-premade user entries) ---
    final journals = <({int daysAgo, String body, bool isPrivate})>[
      (
        daysAgo: 0,
        body: 'Walked the transfer mezzanine mockup with Maya and Leo before lunch. '
            'The high-contrast yellow directional arrows read clearly even from 40m. '
            'Checked in on @[Deliver Metro Rail Wayfinding Masterplan].',
        isPrivate: false,
      ),
      (
        daysAgo: 2,
        body: 'Wrapped tactile braille sample review with zero major revisions. '
            'Evening co-op run after Leo went down — finally cleared Act 2!',
        isPrivate: false,
      ),
      (
        daysAgo: 5,
        body: 'Booked the coastal cedar cabin for spring break. Leo keeps asking if '
            'we can draw a treasure map for the tide pools.',
        isPrivate: false,
      ),
      (
        daysAgo: 19,
        body: 'Private financial check-in: emergency savings hit 68% of the six-month '
            'household target. Still need to schedule the RESP rebalance and will '
            'review with Maya next month.',
        isPrivate: true,
      ),
    ];

    final seededJournalDates = <String>{};
    for (final j in journals) {
      final logicalDate = dateAgo(j.daysAgo);
      final existing = await (db.select(db.journalDays)
            ..where((t) => t.logicalDate.equals(logicalDate)))
          .getSingleOrNull();
      final canWrite = existing == null ||
          ctx.wasPreviouslyTracked(PremadeBuckets.journalDays, logicalDate);
      if (!canWrite) {
        continue;
      }
      final wordCount =
          j.body.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
      await db.into(db.journalDays).insertOnConflictUpdate(
            JournalDaysCompanion.insert(
              logicalDate: logicalDate,
              bodyMd: Value(j.body),
              isPrivate: Value(j.isPrivate),
              wordCount: Value(wordCount),
              source: Value(src),
              createdAtUtc: msAgo(j.daysAgo),
              updatedAtUtc: msAgo(j.daysAgo),
              updatedHlc: hlc,
              deletedAtUtc: const Value<int?>(null),
            ),
          );
      ctx.track(PremadeBuckets.journalDays, logicalDate);
      seededJournalDates.add(logicalDate);
    }

    // --- Tasks ---
    final taskLine2 = ctx.resolveUuidV7(
      bucket: PremadeBuckets.tasks,
      slot: _OwenSlots.taskLine2Arrows,
      daysAgo: 2,
    );
    final taskBoots = ctx.resolveUuidV7(
      bucket: PremadeBuckets.tasks,
      slot: _OwenSlots.taskLeoBoots,
      daysAgo: 3,
    );
    final taskTempo = ctx.resolveUuidV7(
      bucket: PremadeBuckets.tasks,
      slot: _OwenSlots.taskTempoLoop,
      daysAgo: 1,
    );
    final taskResp = ctx.resolveUuidV7(
      bucket: PremadeBuckets.tasks,
      slot: _OwenSlots.taskRespTransfer,
      daysAgo: 19,
    );
    final taskCoop = ctx.resolveUuidV7(
      bucket: PremadeBuckets.tasks,
      slot: _OwenSlots.taskCoopController,
      daysAgo: 4,
    );

    final tasks = <TasksCompanion>[
      TasksCompanion.insert(
        id: taskLine2,
        title: 'Finalize Line 2 arrow contrast mockups',
        notesMd: const Value('Export 1:20 elevation PDFs for transit board packet.'),
        status: const Value('todo'),
        taskKind: const Value('dated'),
        scheduledDate: Value(today.toIsoString()),
        priority: const Value(3),
        source: Value(src),
        createdAtUtc: msAgo(2),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      TasksCompanion.insert(
        id: taskBoots,
        title: "Buy Leo's rain boots for coastal trip",
        notesMd: const Value('Check size 10 waterproof slip-ons before spring.'),
        status: const Value('todo'),
        taskKind: const Value('dated'),
        scheduledDate: Value(today.addDays(2).toIsoString()),
        priority: const Value(2),
        source: Value(src),
        createdAtUtc: msAgo(3),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      TasksCompanion.insert(
        id: taskTempo,
        title: 'Log Saturday 10K tempo loop',
        notesMd: const Value('Warm up easy along the riverfront first.'),
        status: const Value('done'),
        taskKind: const Value('dated'),
        scheduledDate: Value(dateAgo(1)),
        completedAtUtc: Value(msAgo(1)),
        priority: const Value(1),
        source: Value(src),
        createdAtUtc: msAgo(1),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      TasksCompanion.insert(
        id: taskResp,
        title: 'Download annual RESP statement',
        notesMd: const Value('Saved PDF ahead of portfolio rebalance.'),
        status: const Value('done'),
        taskKind: const Value('dated'),
        scheduledDate: Value(dateAgo(19)),
        completedAtUtc: Value(msAgo(19)),
        priority: const Value(2),
        isPrivate: const Value(true),
        source: Value(src),
        createdAtUtc: msAgo(19),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
      TasksCompanion.insert(
        id: taskCoop,
        title: 'Update couch co-op controller firmware',
        notesMd: const Value('Fix left-stick drift before Friday game night.'),
        status: const Value('done'),
        taskKind: const Value('dated'),
        scheduledDate: Value(dateAgo(4)),
        completedAtUtc: Value(msAgo(4)),
        priority: const Value(0),
        source: Value(src),
        createdAtUtc: msAgo(4),
        updatedHlc: hlc,
        deletedAtUtc: const Value<int?>(null),
      ),
    ];

    for (final task in tasks) {
      await db.into(db.tasks).insertOnConflictUpdate(task);
      ctx.track(PremadeBuckets.tasks, task.id.value);
    }

    // --- Entity Links (backlinks feeding GoalDetailPage timelines) ---
    final gCabin = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalCabinTrip,
      daysAgo: 10,
    );
    final gMasterplan = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalWayfindingMasterplan,
      daysAgo: 35,
    );
    final gRun500 = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalRun500,
      daysAgo: 15,
    );
    final gSleep = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalAvgSleep,
      daysAgo: 12,
    );
    final gEduDrift = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalEducationWillDrift,
      daysAgo: 21,
    );
    final gRpg = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalRpgBacklog,
      daysAgo: 18,
    );

    final msAda = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasMilestones,
      slot: _OwenSlots.msWayfindingAda,
      daysAgo: 20,
    );
    final msCabinGear = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasMilestones,
      slot: _OwenSlots.msCabinGear,
      daysAgo: 9,
    );
    final msResp = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasMilestones,
      slot: _OwenSlots.msRespTransfer,
      daysAgo: 21,
    );
    final msBg3 = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasMilestones,
      slot: _OwenSlots.msRpgBg3,
      daysAgo: 18,
    );

    Future<void> link({
      required int slot,
      required String sourceType,
      required String sourceId,
      required String targetType,
      required String targetId,
      required String kind,
      required int daysAgo,
    }) async {
      final id = ctx.resolveUuidV7(
        bucket: PremadeBuckets.entityLinks,
        slot: slot,
        daysAgo: daysAgo,
      );
      await db.into(db.entityLinks).insertOnConflictUpdate(
            EntityLinksCompanion.insert(
              id: id,
              sourceType: sourceType,
              sourceId: sourceId,
              targetType: targetType,
              targetId: targetId,
              linkKind: Value(kind),
              createdAtUtc: msAgo(daysAgo),
              updatedHlc: hlc,
              deletedAtUtc: const Value<int?>(null),
            ),
          );
      ctx.track(PremadeBuckets.entityLinks, id);
    }

    if (seededJournalDates.contains(dateAgo(0))) {
      await link(
        slot: _OwenSlots.linkJournalMasterplan,
        sourceType: 'journal_day',
        sourceId: dateAgo(0),
        targetType: 'goal',
        targetId: gMasterplan,
        kind: 'inline_mention',
        daysAgo: 0,
      );
    }
    if (seededJournalDates.contains(dateAgo(2))) {
      await link(
        slot: _OwenSlots.linkJournalAda,
        sourceType: 'journal_day',
        sourceId: dateAgo(2),
        targetType: 'milestone',
        targetId: msAda,
        kind: 'inline_mention',
        daysAgo: 2,
      );
      await link(
        slot: _OwenSlots.linkJournalBg3,
        sourceType: 'journal_day',
        sourceId: dateAgo(2),
        targetType: 'milestone',
        targetId: msBg3,
        kind: 'inline_mention',
        daysAgo: 2,
      );
    }
    if (seededJournalDates.contains(dateAgo(5))) {
      await link(
        slot: _OwenSlots.linkJournalCabin,
        sourceType: 'journal_day',
        sourceId: dateAgo(5),
        targetType: 'goal',
        targetId: gCabin,
        kind: 'inline_mention',
        daysAgo: 5,
      );
    }
    if (seededJournalDates.contains(dateAgo(19))) {
      await link(
        slot: _OwenSlots.linkJournalEduDrift,
        sourceType: 'journal_day',
        sourceId: dateAgo(19),
        targetType: 'goal',
        targetId: gEduDrift,
        kind: 'inline_mention',
        daysAgo: 19,
      );
    }

    await link(
      slot: _OwenSlots.linkTaskLine2,
      sourceType: 'task',
      sourceId: taskLine2,
      targetType: 'goal',
      targetId: gMasterplan,
      kind: 'manual',
      daysAgo: 2,
    );
    await link(
      slot: _OwenSlots.linkTaskBoots,
      sourceType: 'task',
      sourceId: taskBoots,
      targetType: 'milestone',
      targetId: msCabinGear,
      kind: 'manual',
      daysAgo: 3,
    );
    await link(
      slot: _OwenSlots.linkTaskTempo,
      sourceType: 'task',
      sourceId: taskTempo,
      targetType: 'goal',
      targetId: gRun500,
      kind: 'progress_tag',
      daysAgo: 1,
    );
    await link(
      slot: _OwenSlots.linkTaskResp,
      sourceType: 'task',
      sourceId: taskResp,
      targetType: 'milestone',
      targetId: msResp,
      kind: 'manual',
      daysAgo: 19,
    );
    await link(
      slot: _OwenSlots.linkTaskCoop,
      sourceType: 'task',
      sourceId: taskCoop,
      targetType: 'goal',
      targetId: gRpg,
      kind: 'manual',
      daysAgo: 4,
    );

    // Link representative workout & sleep logs to Fitness goals.
    for (final pair in const [
      (logSlot: _OwenSlots.logWorkout1, linkSlot: _OwenSlots.linkLogWorkout1),
      (logSlot: _OwenSlots.logWorkout2, linkSlot: _OwenSlots.linkLogWorkout2),
      (logSlot: _OwenSlots.logWorkout3, linkSlot: _OwenSlots.linkLogWorkout3),
    ]) {
      await link(
        slot: pair.linkSlot,
        sourceType: 'log_node',
        sourceId: logIds[pair.logSlot]!,
        targetType: 'goal',
        targetId: gRun500,
        kind: 'progress_tag',
        daysAgo: 1,
      );
    }
    await link(
      slot: _OwenSlots.linkLogSleep1,
      sourceType: 'log_node',
      sourceId: logIds[_OwenSlots.logSleep1]!,
      targetType: 'goal',
      targetId: gSleep,
      kind: 'progress_tag',
      daysAgo: 0,
    );
    // gEduDrift is intentionally last touched 19d ago (msResp, taskResp, and 19d journal).
  }
}

/// Seeds Phase 1.3 Log Node Engine showcase data: upgraded premade starter
/// schemas, custom `Coffee & Focus` schema, repeatable Kettlebell Strength
/// workout (no `distance_km` so Run 500 km stays exact 142.5 km), upcoming
/// appointments with reminders, milestone life events, and goal backlinks.
class LogNodeEngineDemoModule extends PremadeProfileModule {
  @override
  String get moduleId => 'log_node_engine';

  @override
  int get moduleVersion => 1;

  @override
  String get featureLabel =>
      'Schemas, Strength Workouts, Appointments & Life Events';

  @override
  Future<void> seed(PremadeSeedContext ctx) async {
    final db = ctx.db;
    final today = ctx.today;
    final nowMs = ctx.nowMs;
    final hlc = ctx.hlc;
    final src = ctx.source;

    int msAgo(int days) => nowMs - days * Duration.millisecondsPerDay;
    int futureMs(int daysAhead, {required int hour}) {
      final date = today.addDays(daysAhead);
      return DateTime.utc(date.year, date.month, date.day, hour)
          .millisecondsSinceEpoch;
    }

    String dateAgo(int days) => today.addDays(-days).toIsoString();

    // Upgrade premade-owned v1 `sleep` and `workout` schemas to full starter
    // definitions without modifying user-created or bootstrap starter schemas.
    await _upgradePremadeSchemaIfTracked(
      ctx: ctx,
      slug: 'sleep',
      definition: kStarterSleepDefinition,
      prefillLastValues: false,
    );
    await _upgradePremadeSchemaIfTracked(
      ctx: ctx,
      slug: 'workout',
      definition: kStarterWorkoutDefinition,
      prefillLastValues: true,
    );

    final workoutSchema = await (db.select(db.logSchemas)
          ..where((t) => t.slug.equals('workout')))
        .getSingleOrNull();
    final workoutSchemaId = workoutSchema?.id ??
        await _ensureSchema(
          ctx: ctx,
          slug: 'workout',
          fallbackSlot: _OwenSlots.schemaWorkout,
          name: 'Workout',
          iconKey: 'fitness_center',
          quickAddOrder: 2,
          prefillLastValues: true,
          definitionJson: kStarterWorkoutDefinition.toJsonString(),
        );
    final workoutSchemaVersion = workoutSchema?.currentVersion ?? 1;

    final appointmentSchemaId = await _ensureSchema(
      ctx: ctx,
      slug: 'appointment',
      fallbackSlot: _OwenSlots.schemaAppointment,
      name: 'Appointment',
      iconKey: 'event',
      nodeKind: LogNodeKind.appointment,
      pinnedQuickAdd: true,
      quickAddOrder: 3,
      definitionJson: kStarterAppointmentDefinition.toJsonString(),
    );
    final appointmentSchemaVersion = (await (db.select(db.logSchemas)
              ..where((t) => t.id.equals(appointmentSchemaId)))
            .getSingle())
        .currentVersion;

    final lifeEventSchemaId = await _ensureSchema(
      ctx: ctx,
      slug: 'life_event',
      fallbackSlot: _OwenSlots.schemaLifeEvent,
      name: 'Life Event',
      iconKey: 'auto_awesome',
      nodeKind: LogNodeKind.log,
      pinnedQuickAdd: true,
      quickAddOrder: 4,
      definitionJson: kStarterLifeEventDefinition.toJsonString(),
    );
    final lifeEventSchemaVersion = (await (db.select(db.logSchemas)
              ..where((t) => t.id.equals(lifeEventSchemaId)))
            .getSingle())
        .currentVersion;

    const caffeineDefinition = LogSchemaDefinition(
      defaultChartMetric: 'cups',
      aggregation: MetricAggregation.sum,
      displaySummaryTemplate: '{{cups}} cups · {{drink}}',
      fields: <LogFieldDefinition>[
        LogFieldDefinition(
          key: 'cups',
          label: 'Cups',
          type: LogFieldType.number,
          min: 0,
          max: 12,
          step: 1,
          required: true,
        ),
        LogFieldDefinition(
          key: 'drink',
          label: 'Drink',
          type: LogFieldType.select,
          options: <String>['Pour-over', 'Espresso', 'Cold Brew', 'Tea'],
          allowCustomOption: true,
        ),
        LogFieldDefinition(
          key: 'after_2pm',
          label: 'After 2 PM',
          type: LogFieldType.boolean,
        ),
      ],
    );
    final caffeineSchemaId = await _ensureSchema(
      ctx: ctx,
      slug: 'caffeine',
      fallbackSlot: _OwenSlots.schemaCaffeine,
      name: 'Coffee & Focus',
      iconKey: 'local_cafe',
      nodeKind: LogNodeKind.log,
      pinnedQuickAdd: false,
      quickAddOrder: 5,
      definitionJson: caffeineDefinition.toJsonString(),
    );
    final caffeineSchemaVersion = (await (db.select(db.logSchemas)
              ..where((t) => t.id.equals(caffeineSchemaId)))
            .getSingle())
        .currentVersion;

    // 1. Repeatable Strength workout (deliberately omits `distance_km` so
    // `Run 500 km This Year` stays exact 142.5 km).
    final strengthId = ctx.resolveUuidV7(
      bucket: PremadeBuckets.logNodes,
      slot: _OwenSlots.logStrengthWorkout,
      daysAgo: 0,
    );
    await db.into(db.logNodes).insertOnConflictUpdate(
          LogNodesCompanion.insert(
            id: strengthId,
            schemaId: workoutSchemaId,
            schemaVersion: workoutSchemaVersion,
            nodeKind: const Value('log'),
            logicalDate: today.toIsoString(),
            occurredAtUtc: msAgo(0),
            status: const Value('logged'),
            title: const Value('Morning Kettlebell Strength'),
            payloadJson: Value(
              jsonEncode(<String, Object?>{
                'session_type': 'Strength',
                'duration_min': 48,
                'exercises': <Map<String, Object?>>[
                  <String, Object?>{
                    'exercise_name': 'Kettlebell Press',
                    'sets': 4,
                    'reps': 8,
                    'weight': <String, Object?>{'value': 53, 'unit': 'lb'},
                    'rpe': 8,
                  },
                  <String, Object?>{
                    'exercise_name': 'Goblet Squat',
                    'sets': 4,
                    'reps': 12,
                    'weight': <String, Object?>{'value': 70, 'unit': 'lb'},
                    'rpe': 7.5,
                  },
                  <String, Object?>{
                    'exercise_name': 'Pull-Ups',
                    'sets': 3,
                    'reps': 10,
                    'weight': <String, Object?>{'value': 25, 'unit': 'lb'},
                    'rpe': 8.5,
                  },
                ],
              }),
            ),
            notesMd: const Value(
              'Clean tempo before Maya and Leo woke up. Left shoulder felt mobile.',
            ),
            source: Value(src),
            createdAtUtc: msAgo(0),
            updatedHlc: hlc,
            deletedAtUtc: const Value<int?>(null),
          ),
        );
    ctx.track(PremadeBuckets.logNodes, strengthId);

    // 2. Upcoming Appointment: Metro Rail Board Review (+3 days).
    final apptBoardId = ctx.resolveUuidV7(
      bucket: PremadeBuckets.logNodes,
      slot: _OwenSlots.logApptBoard,
      daysAgo: 0,
    );
    await db.into(db.logNodes).insertOnConflictUpdate(
          LogNodesCompanion.insert(
            id: apptBoardId,
            schemaId: appointmentSchemaId,
            schemaVersion: appointmentSchemaVersion,
            nodeKind: const Value('appointment'),
            logicalDate: today.addDays(3).toIsoString(),
            occurredAtUtc: futureMs(3, hour: 10),
            endAtUtc: Value(futureMs(3, hour: 11)),
            status: const Value('scheduled'),
            title: const Value('Metro Rail Board Review'),
            payloadJson: Value(
              jsonEncode(<String, Object?>{
                'location': 'Civic Annex Room 4B',
                'contact': 'Transit Board Chair',
                'category': 'Work',
                'prep_notes':
                    'Bring 1:20 elevation mockups and ADA braille samples.',
              }),
            ),
            reminderOffsetsJson: const Value('[-60,-15]'),
            source: Value(src),
            createdAtUtc: msAgo(1),
            updatedHlc: hlc,
            deletedAtUtc: const Value<int?>(null),
          ),
        );
    ctx.track(PremadeBuckets.logNodes, apptBoardId);

    // 3. Upcoming Appointment: Leo Pediatric Checkup (+6 days).
    final apptLeoId = ctx.resolveUuidV7(
      bucket: PremadeBuckets.logNodes,
      slot: _OwenSlots.logApptLeo,
      daysAgo: 0,
    );
    await db.into(db.logNodes).insertOnConflictUpdate(
          LogNodesCompanion.insert(
            id: apptLeoId,
            schemaId: appointmentSchemaId,
            schemaVersion: appointmentSchemaVersion,
            nodeKind: const Value('appointment'),
            logicalDate: today.addDays(6).toIsoString(),
            occurredAtUtc: futureMs(6, hour: 14),
            endAtUtc: Value(futureMs(6, hour: 15)),
            status: const Value('scheduled'),
            title: const Value('Leo Pediatric Checkup'),
            payloadJson: Value(
              jsonEncode(<String, Object?>{
                'location': 'Cedar Street Clinic',
                'contact': 'Dr. Patel',
                'category': 'Health',
                'prep_notes': 'Confirm spring allergy plan before cabin trip.',
              }),
            ),
            reminderOffsetsJson: const Value('[-1440,-60]'),
            source: Value(src),
            createdAtUtc: msAgo(1),
            updatedHlc: hlc,
            deletedAtUtc: const Value<int?>(null),
          ),
        );
    ctx.track(PremadeBuckets.logNodes, apptLeoId);

    // 4. Life Event: Launched Mercer Spatial Studio (2022-04-01).
    final eventStudioId = ctx.resolveUuidV7(
      bucket: PremadeBuckets.logNodes,
      slot: _OwenSlots.logEventStudio,
      daysAgo: 120,
    );
    await db.into(db.logNodes).insertOnConflictUpdate(
          LogNodesCompanion.insert(
            id: eventStudioId,
            schemaId: lifeEventSchemaId,
            schemaVersion: lifeEventSchemaVersion,
            nodeKind: const Value('log'),
            logicalDate: '2022-04-01',
            occurredAtUtc: DateTime.utc(2022, 4, 1, 10).millisecondsSinceEpoch,
            status: const Value('logged'),
            title: const Value('Launched Mercer Spatial Studio'),
            payloadJson: Value(
              jsonEncode(<String, Object?>{
                'category': 'Career',
                'significance': 5,
                'location': 'Portland, OR',
                'people': <String>['Maya'],
              }),
            ),
            notesMd: const Value(
              'Left Civic Transit Studio to open an independent wayfinding practice.',
            ),
            source: Value(src),
            createdAtUtc: msAgo(120),
            updatedHlc: hlc,
            deletedAtUtc: const Value<int?>(null),
          ),
        );
    ctx.track(PremadeBuckets.logNodes, eventStudioId);

    // 5. Life Event: Leo's First Bike Ride (-5 days, keeps gScreenFree fresh).
    final eventBikeId = ctx.resolveUuidV7(
      bucket: PremadeBuckets.logNodes,
      slot: _OwenSlots.logEventBike,
      daysAgo: 5,
    );
    await db.into(db.logNodes).insertOnConflictUpdate(
          LogNodesCompanion.insert(
            id: eventBikeId,
            schemaId: lifeEventSchemaId,
            schemaVersion: lifeEventSchemaVersion,
            nodeKind: const Value('log'),
            logicalDate: dateAgo(5),
            occurredAtUtc: msAgo(5),
            status: const Value('logged'),
            title: const Value("Leo's First Bike Ride"),
            payloadJson: Value(
              jsonEncode(<String, Object?>{
                'category': 'Milestone',
                'significance': 5,
                'location': 'Riverfront Trail',
                'people': <String>['Maya', 'Leo'],
              }),
            ),
            notesMd: const Value(
              'Two full blocks along the park loop without training wheels.',
            ),
            source: Value(src),
            createdAtUtc: msAgo(5),
            updatedHlc: hlc,
            deletedAtUtc: const Value<int?>(null),
          ),
        );
    ctx.track(PremadeBuckets.logNodes, eventBikeId);

    // 6–7. Coffee & Focus custom schema entries.
    final caffeine1Id = ctx.resolveUuidV7(
      bucket: PremadeBuckets.logNodes,
      slot: _OwenSlots.logCaffeine1,
      daysAgo: 0,
    );
    await db.into(db.logNodes).insertOnConflictUpdate(
          LogNodesCompanion.insert(
            id: caffeine1Id,
            schemaId: caffeineSchemaId,
            schemaVersion: caffeineSchemaVersion,
            nodeKind: const Value('log'),
            logicalDate: dateAgo(0),
            occurredAtUtc: msAgo(0),
            status: const Value('logged'),
            title: const Value('Coffee & Focus'),
            payloadJson: Value(
              jsonEncode(<String, Object?>{
                'cups': 2,
                'drink': 'Pour-over',
                'after_2pm': false,
              }),
            ),
            source: Value(src),
            createdAtUtc: msAgo(0),
            updatedHlc: hlc,
            deletedAtUtc: const Value<int?>(null),
          ),
        );
    ctx.track(PremadeBuckets.logNodes, caffeine1Id);

    final caffeine2Id = ctx.resolveUuidV7(
      bucket: PremadeBuckets.logNodes,
      slot: _OwenSlots.logCaffeine2,
      daysAgo: 1,
    );
    await db.into(db.logNodes).insertOnConflictUpdate(
          LogNodesCompanion.insert(
            id: caffeine2Id,
            schemaId: caffeineSchemaId,
            schemaVersion: caffeineSchemaVersion,
            nodeKind: const Value('log'),
            logicalDate: dateAgo(1),
            occurredAtUtc: msAgo(1),
            status: const Value('logged'),
            title: const Value('Coffee & Focus'),
            payloadJson: Value(
              jsonEncode(<String, Object?>{
                'cups': 3,
                'drink': 'Espresso',
                'after_2pm': true,
              }),
            ),
            source: Value(src),
            createdAtUtc: msAgo(1),
            updatedHlc: hlc,
            deletedAtUtc: const Value<int?>(null),
          ),
        );
    ctx.track(PremadeBuckets.logNodes, caffeine2Id);

    // Goal backlinks (never touch gEducationWillDrift so drift stays 19d).
    final gMasterplan = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalWayfindingMasterplan,
      daysAgo: 35,
    );
    final gScreenFree = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalScreenFree,
      daysAgo: 10,
    );
    final gRun500 = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalRun500,
      daysAgo: 15,
    );

    final extraLinks = <({
      int slot,
      String sourceId,
      String targetId,
      String kind,
      int daysAgo,
    })>[
      (
        slot: _OwenSlots.linkApptBoard,
        sourceId: apptBoardId,
        targetId: gMasterplan,
        kind: 'progress_tag',
        daysAgo: 1,
      ),
      (
        slot: _OwenSlots.linkEventBike,
        sourceId: eventBikeId,
        targetId: gScreenFree,
        kind: 'manual',
        daysAgo: 5,
      ),
      (
        slot: _OwenSlots.linkStrengthWorkout,
        sourceId: strengthId,
        targetId: gRun500,
        kind: 'progress_tag',
        daysAgo: 0,
      ),
    ];

    for (final entry in extraLinks) {
      final linkId = ctx.resolveUuidV7(
        bucket: PremadeBuckets.entityLinks,
        slot: entry.slot,
        daysAgo: entry.daysAgo,
      );
      await db.into(db.entityLinks).insertOnConflictUpdate(
            EntityLinksCompanion.insert(
              id: linkId,
              sourceType: 'log_node',
              sourceId: entry.sourceId,
              targetType: 'goal',
              targetId: entry.targetId,
              linkKind: Value(entry.kind),
              createdAtUtc: msAgo(entry.daysAgo),
              updatedHlc: hlc,
              deletedAtUtc: const Value<int?>(null),
            ),
          );
      ctx.track(PremadeBuckets.entityLinks, linkId);
    }
  }
}

/// Seeds Phase 1.4 Sparse Journal showcase content: upgrades Owen's 4 recent
/// journal days to canonical `@[Goal](goal:id)` / `#[Milestone](milestone:id)`
/// Markdown, adds 3 prior-year "On This Day" journal echoes plus 1 "On This
/// Day" Life Event, and adds a childhood 10th-birthday page (`2001-06-14`).
class SparseJournalDemoModule extends PremadeProfileModule {
  @override
  String get moduleId => 'sparse_journal';

  @override
  int get moduleVersion => 1;

  @override
  String get featureLabel => 'Sparse Journals, Inline Mentions & On This Day Echoes';

  @override
  Future<void> seed(PremadeSeedContext ctx) async {
    final db = ctx.db;
    final today = ctx.today;
    final nowMs = ctx.nowMs;
    final hlc = ctx.hlc;
    final src = ctx.source;

    int msAgo(int days) => nowMs - days * Duration.millisecondsPerDay;
    String dateAgo(int days) => today.addDays(-days).toIsoString();

    final gMasterplan = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalWayfindingMasterplan,
      daysAgo: 35,
    );
    final gCabin = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalCabinTrip,
      daysAgo: 10,
    );
    final gEduDrift = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalEducationWillDrift,
      daysAgo: 21,
    );
    final gPlaybook = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalPlaybookAchieved,
      daysAgo: 120,
    );
    final msAda = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasMilestones,
      slot: _OwenSlots.msWayfindingAda,
      daysAgo: 20,
    );
    final msBg3 = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasMilestones,
      slot: _OwenSlots.msRpgBg3,
      daysAgo: 18,
    );
    final msCabinBook = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasMilestones,
      slot: _OwenSlots.msCabinBook,
      daysAgo: 9,
    );

    final mentionMasterplan = JournalMentionParser.formatMention(
      type: JournalMentionType.goal,
      label: 'Deliver Metro Rail Wayfinding Masterplan',
      targetId: gMasterplan,
    );
    final mentionAda = JournalMentionParser.formatMention(
      type: JournalMentionType.milestone,
      label: 'Pass tactile braille & accessibility review',
      targetId: msAda,
    );
    final mentionBg3 = JournalMentionParser.formatMention(
      type: JournalMentionType.milestone,
      label: "Baldur's Gate 3 Act 2 co-op with Maya",
      targetId: msBg3,
    );
    final mentionCabin = JournalMentionParser.formatMention(
      type: JournalMentionType.goal,
      label: "Plan Maya & Leo's Coastal Cabin Trip",
      targetId: gCabin,
    );
    final mentionCabinBook = JournalMentionParser.formatMention(
      type: JournalMentionType.milestone,
      label: 'Book cedar cabin near tide pools',
      targetId: msCabinBook,
    );
    final mentionEduDrift = JournalMentionParser.formatMention(
      type: JournalMentionType.goal,
      label: "Rebalance Leo's Education Fund & Will Review",
      targetId: gEduDrift,
    );
    final mentionPlaybook = JournalMentionParser.formatMention(
      type: JournalMentionType.goal,
      label: 'Publish Civic Signage Legibility Playbook',
      targetId: gPlaybook,
    );

    Future<bool> upsertJournalIfOwned({
      required String logicalDate,
      required String bodyMd,
      required bool isPrivate,
      required int timestampMs,
    }) async {
      final existing = await (db.select(db.journalDays)
            ..where((t) => t.logicalDate.equals(logicalDate)))
          .getSingleOrNull();
      final canWrite = existing == null ||
          ctx.wasPreviouslyTracked(PremadeBuckets.journalDays, logicalDate) ||
          ctx.isTrackedInCurrentRun(PremadeBuckets.journalDays, logicalDate);
      if (!canWrite) {
        return false;
      }
      await db.into(db.journalDays).insertOnConflictUpdate(
            JournalDaysCompanion.insert(
              logicalDate: logicalDate,
              bodyMd: Value(bodyMd),
              isPrivate: Value(isPrivate),
              wordCount: Value(JournalMentionParser.countWords(bodyMd)),
              source: Value(src),
              createdAtUtc: timestampMs,
              updatedAtUtc: timestampMs,
              updatedHlc: hlc,
              deletedAtUtc: const Value<int?>(null),
            ),
          );
      ctx.track(PremadeBuckets.journalDays, logicalDate);
      return true;
    }

    // 1. Upgrade the 4 recent premade entries with rich Markdown & canonical mentions.
    await upsertJournalIfOwned(
      logicalDate: dateAgo(0),
      bodyMd: '## Transfer Mezzanine Walkthrough\n'
          'Walked the mockups with Maya and Leo before lunch. The high-contrast '
          'yellow directional arrows read cleanly from 40m even under overcast light.\n\n'
          '- Checked in on $mentionMasterplan.\n'
          '> Good wayfinding stays quiet until the exact second you need it.',
      isPrivate: false,
      timestampMs: msAgo(0),
    );

    await upsertJournalIfOwned(
      logicalDate: dateAgo(2),
      bodyMd: 'Wrapped $mentionAda with zero major revisions.\n\n'
          'Evening co-op run after Leo went down — finally cleared $mentionBg3!',
      isPrivate: false,
      timestampMs: msAgo(2),
    );

    final wroteCabinDay = await upsertJournalIfOwned(
      logicalDate: dateAgo(5),
      bodyMd: 'Completed $mentionCabinBook for $mentionCabin.\n\n'
          'Leo keeps asking if we can draw a waterproof treasure map for the tide pools.',
      isPrivate: false,
      timestampMs: msAgo(5),
    );

    // Keep -19d private and untouched on newer dates so drift stays exact 19d.
    await upsertJournalIfOwned(
      logicalDate: dateAgo(19),
      bodyMd: '### Private Financial Check-In\n'
          'Emergency savings hit 68% of the six-month household target. '
          'Still need to schedule $mentionEduDrift with Maya next month.',
      isPrivate: true,
      timestampMs: msAgo(19),
    );

    // 2. Three "On This Day" journal echoes (-1y, -2y, -4y).
    final otd1Date = today.addYears(-1);
    final otd2Date = today.addYears(-2);
    final otd4Date = today.addYears(-4);

    final wroteOtd1 = await upsertJournalIfOwned(
      logicalDate: otd1Date.toIsoString(),
      bodyMd: 'Finished rough glare-test notes and arrow spacing sheets for '
          '$mentionPlaybook.\n\n'
          '- Tested warm matte vinyl under low winter sun.\n'
          '- Sketched cover grid after Leo fell asleep.',
      isPrivate: false,
      timestampMs: DateTime.utc(otd1Date.year, otd1Date.month, otd1Date.day, 21)
          .millisecondsSinceEpoch,
    );

    await upsertJournalIfOwned(
      logicalDate: otd2Date.toIsoString(),
      bodyMd: 'Winter chalk-map afternoon with Leo (2) across the living room rug. '
          'Maya baked cardamom buns while rain drummed on the skylight.',
      isPrivate: false,
      timestampMs: DateTime.utc(otd2Date.year, otd2Date.month, otd2Date.day, 19)
          .millisecondsSinceEpoch,
    );

    await upsertJournalIfOwned(
      logicalDate: otd4Date.toIsoString(),
      bodyMd: 'First winter running Mercer Spatial Studio full-time. '
          'Wrapped three station feasibility studies without missing family dinner.',
      isPrivate: false,
      timestampMs: DateTime.utc(otd4Date.year, otd4Date.month, otd4Date.day, 20)
          .millisecondsSinceEpoch,
    );

    // 3. Childhood 10th-birthday page (inside Childhood & Early Mapmaking era).
    await upsertJournalIfOwned(
      logicalDate: '2001-06-14',
      bodyMd: '## Tenth Birthday Map\n'
          'Spent the whole afternoon drawing a two-page dungeon atlas on graph paper '
          'with colored pencils and mapping every bike shortcut to the park.',
      isPrivate: false,
      timestampMs: DateTime.utc(2001, 6, 14, 18).millisecondsSinceEpoch,
    );

    // 4. "On This Day" Life Event log node (-1y) using `life_event` so Run/Sleep metrics stay untouched.
    final lifeEventSchemaId = await _ensureSchema(
      ctx: ctx,
      slug: 'life_event',
      fallbackSlot: _OwenSlots.schemaLifeEvent,
      name: 'Life Event',
      iconKey: 'auto_awesome',
      nodeKind: LogNodeKind.log,
      pinnedQuickAdd: true,
      quickAddOrder: 4,
      definitionJson: kStarterLifeEventDefinition.toJsonString(),
    );
    final lifeEventSchemaVersion = (await (db.select(db.logSchemas)
              ..where((t) => t.id.equals(lifeEventSchemaId)))
            .getSingle())
        .currentVersion;

    final otdEventId = ctx.resolveUuidV7(
      bucket: PremadeBuckets.logNodes,
      slot: _OwenSlots.logEventPlaybookDraft,
      daysAgo: 365,
    );
    final otdEventMs =
        DateTime.utc(otd1Date.year, otd1Date.month, otd1Date.day, 15)
            .millisecondsSinceEpoch;
    await db.into(db.logNodes).insertOnConflictUpdate(
          LogNodesCompanion.insert(
            id: otdEventId,
            schemaId: lifeEventSchemaId,
            schemaVersion: lifeEventSchemaVersion,
            nodeKind: const Value('log'),
            logicalDate: otd1Date.toIsoString(),
            occurredAtUtc: otdEventMs,
            status: const Value('logged'),
            title: const Value('Completed Playbook Field Glare Tests'),
            payloadJson: Value(
              jsonEncode(<String, Object?>{
                'category': 'Career',
                'significance': 4,
                'location': 'Union Station Concourse',
                'people': <String>['Maya'],
              }),
            ),
            notesMd: const Value(
              'Verified high-contrast arrow x-heights at 30m and 45m sightlines.',
            ),
            source: Value(src),
            createdAtUtc: otdEventMs,
            updatedHlc: hlc,
            deletedAtUtc: const Value<int?>(null),
          ),
        );
    ctx.track(PremadeBuckets.logNodes, otdEventId);

    // 5. Additional inline_mention entity_links for newly mentioned targets.
    if (wroteCabinDay) {
      final linkId = ctx.resolveUuidV7(
        bucket: PremadeBuckets.entityLinks,
        slot: _OwenSlots.linkJournalCabinBook,
        daysAgo: 5,
      );
      await db.into(db.entityLinks).insertOnConflictUpdate(
            EntityLinksCompanion.insert(
              id: linkId,
              sourceType: 'journal_day',
              sourceId: dateAgo(5),
              targetType: 'milestone',
              targetId: msCabinBook,
              linkKind: const Value('inline_mention'),
              createdAtUtc: msAgo(5),
              updatedHlc: hlc,
              deletedAtUtc: const Value<int?>(null),
            ),
          );
      ctx.track(PremadeBuckets.entityLinks, linkId);
    }

    if (wroteOtd1) {
      final linkId = ctx.resolveUuidV7(
        bucket: PremadeBuckets.entityLinks,
        slot: _OwenSlots.linkJournalOtdPlaybook,
        daysAgo: 365,
      );
      await db.into(db.entityLinks).insertOnConflictUpdate(
            EntityLinksCompanion.insert(
              id: linkId,
              sourceType: 'journal_day',
              sourceId: otd1Date.toIsoString(),
              targetType: 'goal',
              targetId: gPlaybook,
              linkKind: const Value('inline_mention'),
              createdAtUtc: otdEventMs,
              updatedHlc: hlc,
              deletedAtUtc: const Value<int?>(null),
            ),
          );
      ctx.track(PremadeBuckets.entityLinks, linkId);
    }
  }
}

/// Extends Owen Mercer's profile to v4 with Plan module filler data:
/// enriched Line 2 task (3-item checklist + future reminder), Inbox task,
/// auto-rollover overdue task, recurring mobility task linked to Run 500 km,
/// and 2 scheduled `notification_state` rows.
class PlanModuleDemoModule extends PremadeProfileModule {
  @override
  String get moduleId => 'plan_module';

  @override
  int get moduleVersion => 2;

  @override
  String get featureLabel => 'Plan Calendar, Tasks, Maintenance & Reminders';

  @override
  Future<void> seed(PremadeSeedContext ctx) async {
    final db = ctx.db;
    final today = ctx.today;
    final hlc = ctx.hlc;
    final src = ctx.source;

    int msAgo(int days) =>
        ctx.nowMs - Duration(days: days).inMilliseconds;

    final gRun500 = ctx.resolveUuidV7(
      bucket: PremadeBuckets.atlasGoals,
      slot: _OwenSlots.goalRun500,
      daysAgo: 15,
    );
    final taskLine2Id = ctx.resolveUuidV7(
      bucket: PremadeBuckets.tasks,
      slot: _OwenSlots.taskLine2Arrows,
      daysAgo: 2,
    );
    final apptBoardId = ctx.resolveUuidV7(
      bucket: PremadeBuckets.logNodes,
      slot: _OwenSlots.logApptBoard,
      daysAgo: 0,
    );

    final taskReminderUtc = ctx.nowMs + const Duration(hours: 3).inMilliseconds;
    final apptReminderUtc =
        ctx.nowMs + const Duration(days: 3).inMilliseconds - const Duration(hours: 1).inMilliseconds;

    // 1. Enrich tracked Line 2 task with checklist and future reminder (single date).
    final existingLine2 = await (db.select(db.tasks)
          ..where((t) => t.id.equals(taskLine2Id)))
        .getSingleOrNull();
    if (existingLine2 != null &&
        (ctx.wasPreviouslyTracked(PremadeBuckets.tasks, taskLine2Id) ||
            existingLine2.source == src)) {
      final checklistJson = jsonEncode(<Map<String, Object?>>[
        <String, Object?>{
          'id': 'owen-line2-c1',
          'text': 'Check 40m sightline glare ratios',
          'done': true,
        },
        <String, Object?>{
          'id': 'owen-line2-c2',
          'text': 'Export high-contrast yellow PDFs',
          'done': false,
        },
        <String, Object?>{
          'id': 'owen-line2-c3',
          'text': 'Upload packet for board review',
          'done': false,
        },
      ]);
      await (db.update(db.tasks)..where((t) => t.id.equals(taskLine2Id))).write(
        TasksCompanion(
          taskKind: const Value<String>('dated'),
          dueDate: const Value<String?>(null),
          checklistJson: Value<String>(checklistJson),
          reminderAtUtc: Value<int?>(taskReminderUtc),
          updatedHlc: Value<String>(hlc),
        ),
      );
      ctx.track(PremadeBuckets.tasks, taskLine2Id);
    }

    // 2. Non-dated Anytime task.
    final inboxId = ctx.resolveUuidV7(
      bucket: PremadeBuckets.tasks,
      slot: _OwenSlots.taskInboxDeckLights,
      daysAgo: 1,
    );
    await db.into(db.tasks).insertOnConflictUpdate(
          TasksCompanion.insert(
            id: inboxId,
            title: 'Order warm deck string lights for summer',
            notesMd: const Value('Check shatterproof LED bulbs before patio season.'),
            status: const Value('inbox'),
            taskKind: const Value('anytime'),
            scheduledDate: const Value<String?>(null),
            priority: const Value(1),
            source: Value(src),
            createdAtUtc: msAgo(1),
            updatedHlc: hlc,
            deletedAtUtc: const Value<int?>(null),
          ),
        );
    ctx.track(PremadeBuckets.tasks, inboxId);

    // 3. Overdue dated task (intentionally not linked to gEduDrift).
    final rolledId = ctx.resolveUuidV7(
      bucket: PremadeBuckets.tasks,
      slot: _OwenSlots.taskRolledOverInvoice,
      daysAgo: 3,
    );
    await db.into(db.tasks).insertOnConflictUpdate(
          TasksCompanion.insert(
            id: rolledId,
            title: 'Send transit signage revision invoice',
            notesMd: const Value('Attach hours summary from tactile sample review.'),
            status: const Value('todo'),
            taskKind: const Value('dated'),
            scheduledDate: Value<String?>(today.addDays(-2).toIsoString()),
            autoRollover: const Value(true),
            priority: const Value(2),
            source: Value(src),
            createdAtUtc: msAgo(3),
            updatedHlc: hlc,
            deletedAtUtc: const Value<int?>(null),
          ),
        );
    ctx.track(PremadeBuckets.tasks, rolledId);

    // 4. Recurring dated mobility routine linked to Run 500 km goal.
    final mobilityId = ctx.resolveUuidV7(
      bucket: PremadeBuckets.tasks,
      slot: _OwenSlots.taskRecurringMobility,
      daysAgo: 1,
    );
    final mobilityChecklist = jsonEncode(<Map<String, Object?>>[
      <String, Object?>{
        'id': 'owen-mob-c1',
        'text': 'Foam roll calves (2 min)',
        'done': false,
      },
      <String, Object?>{
        'id': 'owen-mob-c2',
        'text': '90/90 hip switches (10 reps)',
        'done': false,
      },
    ]);
    await db.into(db.tasks).insertOnConflictUpdate(
          TasksCompanion.insert(
            id: mobilityId,
            title: 'Hip & ankle mobility routine',
            notesMd: const Value('Keeps knees happy during winter tempo blocks.'),
            status: const Value('todo'),
            taskKind: const Value('dated'),
            scheduledDate: Value<String?>(today.toIsoString()),
            priority: const Value(2),
            checklistJson: Value(mobilityChecklist),
            recurrenceRrule: const Value('FREQ=WEEKLY;BYDAY=TU,TH,SA'),
            source: Value(src),
            createdAtUtc: msAgo(1),
            updatedHlc: hlc,
            deletedAtUtc: const Value<int?>(null),
          ),
        );
    ctx.track(PremadeBuckets.tasks, mobilityId);

    // 5. Three Maintenance timer tasks (Overdue, Soon, On Track).
    // Intentionally unlinked from gEduDrift to keep the 19d drift metric exact.
    final maintSamId = ctx.resolveUuidV7(
      bucket: PremadeBuckets.tasks,
      slot: _OwenSlots.taskMaintCatchUpSam,
      daysAgo: 25,
    );
    await db.into(db.tasks).insertOnConflictUpdate(
          TasksCompanion.insert(
            id: maintSamId,
            title: 'Catch up with Sam over coffee',
            notesMd: const Value('Text about Saturday morning roastery walk.'),
            status: const Value('todo'),
            taskKind: const Value('maintenance'),
            scheduledDate: const Value<String?>(null),
            maintenanceIntervalDays: const Value<int?>(21),
            lastCompletedDate: Value<String?>(today.addDays(-25).toIsoString()),
            autoRollover: const Value(false),
            priority: const Value(1),
            source: Value(src),
            createdAtUtc: msAgo(25),
            updatedHlc: hlc,
            deletedAtUtc: const Value<int?>(null),
          ),
        );
    ctx.track(PremadeBuckets.tasks, maintSamId);

    final maintHvacId = ctx.resolveUuidV7(
      bucket: PremadeBuckets.tasks,
      slot: _OwenSlots.taskMaintHvacFilter,
      daysAgo: 85,
    );
    await db.into(db.tasks).insertOnConflictUpdate(
          TasksCompanion.insert(
            id: maintHvacId,
            title: 'Replace HVAC air filter',
            notesMd: const Value('16x25x1 MERV 11 pleated filter stored under stairs.'),
            status: const Value('todo'),
            taskKind: const Value('maintenance'),
            scheduledDate: const Value<String?>(null),
            maintenanceIntervalDays: const Value<int?>(90),
            lastCompletedDate: Value<String?>(today.addDays(-85).toIsoString()),
            autoRollover: const Value(false),
            priority: const Value(1),
            source: Value(src),
            createdAtUtc: msAgo(85),
            updatedHlc: hlc,
            deletedAtUtc: const Value<int?>(null),
          ),
        );
    ctx.track(PremadeBuckets.tasks, maintHvacId);

    final maintFridgeId = ctx.resolveUuidV7(
      bucket: PremadeBuckets.tasks,
      slot: _OwenSlots.taskMaintDeepCleanFridge,
      daysAgo: 14,
    );
    await db.into(db.tasks).insertOnConflictUpdate(
          TasksCompanion.insert(
            id: maintFridgeId,
            title: 'Deep clean fridge & pantry',
            notesMd: const Value('Wipe produce drawers and check spice jars.'),
            status: const Value('todo'),
            taskKind: const Value('maintenance'),
            scheduledDate: const Value<String?>(null),
            maintenanceIntervalDays: const Value<int?>(60),
            lastCompletedDate: Value<String?>(today.addDays(-14).toIsoString()),
            autoRollover: const Value(false),
            priority: const Value(0),
            source: Value(src),
            createdAtUtc: msAgo(14),
            updatedHlc: hlc,
            deletedAtUtc: const Value<int?>(null),
          ),
        );
    ctx.track(PremadeBuckets.tasks, maintFridgeId);

    final runGoalExists = await (db.select(db.atlasGoals)
          ..where((t) => t.id.equals(gRun500)))
        .getSingleOrNull();
    if (runGoalExists != null) {
      final linkId = ctx.resolveUuidV7(
        bucket: PremadeBuckets.entityLinks,
        slot: _OwenSlots.linkTaskMobility,
        daysAgo: 1,
      );
      await db.into(db.entityLinks).insertOnConflictUpdate(
            EntityLinksCompanion.insert(
              id: linkId,
              sourceType: 'task',
              sourceId: mobilityId,
              targetType: 'goal',
              targetId: gRun500,
              linkKind: const Value('manual'),
              createdAtUtc: msAgo(1),
              updatedHlc: hlc,
              deletedAtUtc: const Value<int?>(null),
            ),
          );
      ctx.track(PremadeBuckets.entityLinks, linkId);
    }

    // 5. Two scheduled notification_state rows (Line 2 task & Board Review appt).
    final notifTaskId = ctx.resolveUuidV7(
      bucket: PremadeBuckets.notificationStates,
      slot: _OwenSlots.notifTaskLine2,
      daysAgo: 0,
    );
    await db.into(db.notificationStates).insertOnConflictUpdate(
          NotificationStatesCompanion.insert(
            id: notifTaskId,
            entityType: 'task',
            entityId: taskLine2Id,
            occurrenceKey: 'default',
            fireAtUtc: taskReminderUtc,
            status: const Value('scheduled'),
            snoozedUntilUtc: const Value<int?>(null),
            updatedHlc: hlc,
          ),
        );
    ctx.track(PremadeBuckets.notificationStates, notifTaskId);

    final notifApptId = ctx.resolveUuidV7(
      bucket: PremadeBuckets.notificationStates,
      slot: _OwenSlots.notifApptBoard,
      daysAgo: 0,
    );
    await db.into(db.notificationStates).insertOnConflictUpdate(
          NotificationStatesCompanion.insert(
            id: notifApptId,
            entityType: 'log_node',
            entityId: apptBoardId,
            occurrenceKey: 'offset:-60',
            fireAtUtc: apptReminderUtc,
            status: const Value('scheduled'),
            snoozedUntilUtc: const Value<int?>(null),
            updatedHlc: hlc,
          ),
        );
    ctx.track(PremadeBuckets.notificationStates, notifApptId);
  }
}

/// Phase 2 premade module adding 20 historical/analytics log nodes (bringing
/// Owen's log count to 37 while preserving exact 142.5 km run sum, 7.1h sleep
/// average, and 19d drift) plus 4 curated Data Centre Saved Views.
class DataCentreDemoModule extends PremadeProfileModule {
  @override
  String get moduleId => 'data_centre';

  @override
  int get moduleVersion => 1;

  @override
  String get featureLabel =>
      'Data Centre History, Correlations, Timeline Milestones & Saved Views';

  @override
  Future<void> seed(PremadeSeedContext ctx) async {
    final db = ctx.db;
    final today = ctx.today;
    final nowMs = ctx.nowMs;
    final hlc = ctx.hlc;
    final src = ctx.source;

    int msAgo(int days) => nowMs - days * Duration.millisecondsPerDay;
    String dateAgo(int days) => today.addDays(-days).toIsoString();

    final sleepSchema = await (db.select(db.logSchemas)
          ..where((t) => t.slug.equals('sleep')))
        .getSingleOrNull();
    final workoutSchema = await (db.select(db.logSchemas)
          ..where((t) => t.slug.equals('workout')))
        .getSingleOrNull();
    final lifeEventSchema = await (db.select(db.logSchemas)
          ..where((t) => t.slug.equals('life_event')))
        .getSingleOrNull();
    final caffeineSchema = await (db.select(db.logSchemas)
          ..where((t) => t.slug.equals('caffeine')))
        .getSingleOrNull();

    // 1. 8 additional Sleep logs (sum 56.8, avg 7.10 -> combined 12 nights avg exact 7.1 hrs).
    if (sleepSchema != null) {
      const extraSleeps = <({int slot, int daysAgo, double hrs, int quality, String notes})>[
        (slot: _OwenSlots.logSleep5, daysAgo: 3, hrs: 6.6, quality: 3, notes: 'Late studio sketches after a double espresso.'),
        (slot: _OwenSlots.logSleep6, daysAgo: 5, hrs: 7.6, quality: 5, notes: 'Deep recovery sleep after trail progression run.'),
        (slot: _OwenSlots.logSleep7, daysAgo: 6, hrs: 7.3, quality: 4, notes: 'Calm evening reading before lights out.'),
        (slot: _OwenSlots.logSleep8, daysAgo: 7, hrs: 6.9, quality: 3, notes: 'Early rainstorm woke Leo briefly at 3 AM.'),
        (slot: _OwenSlots.logSleep9, daysAgo: 8, hrs: 7.5, quality: 5, notes: 'Zero afternoon caffeine paid off.'),
        (slot: _OwenSlots.logSleep10, daysAgo: 9, hrs: 6.7, quality: 3, notes: 'Tight deadline push on station pictogram grid.'),
        (slot: _OwenSlots.logSleep11, daysAgo: 11, hrs: 7.0, quality: 4, notes: 'Consistent wake time before morning mobility.'),
        (slot: _OwenSlots.logSleep12, daysAgo: 12, hrs: 7.2, quality: 4, notes: 'Good wind-down routine with herbal tea.'),
      ];
      for (final s in extraSleeps) {
        final id = ctx.resolveUuidV7(
          bucket: PremadeBuckets.logNodes,
          slot: s.slot,
          daysAgo: s.daysAgo,
        );
        await db.into(db.logNodes).insertOnConflictUpdate(
              LogNodesCompanion.insert(
                id: id,
                schemaId: sleepSchema.id,
                schemaVersion: sleepSchema.currentVersion,
                nodeKind: const Value('log'),
                logicalDate: dateAgo(s.daysAgo),
                occurredAtUtc: msAgo(s.daysAgo),
                status: const Value('logged'),
                title: const Value('Sleep'),
                payloadJson: Value(
                  '{"duration_hrs":${s.hrs},"quality":${s.quality}}',
                ),
                notesMd: Value(s.notes),
                source: Value(src),
                createdAtUtc: msAgo(s.daysAgo),
                updatedHlc: hlc,
                deletedAtUtc: const Value<int?>(null),
              ),
            );
        ctx.track(PremadeBuckets.logNodes, id);
      }
    }

    // 2. 8 additional Coffee & Focus logs paired with Sleep for strong negative correlation.
    if (caffeineSchema != null) {
      const extraCaffeine = <({int slot, int daysAgo, int cups, String drink, bool after2pm})>[
        (slot: _OwenSlots.logCaffeine3, daysAgo: 2, cups: 2, drink: 'Pour-over', after2pm: false),
        (slot: _OwenSlots.logCaffeine4, daysAgo: 3, cups: 4, drink: 'Espresso', after2pm: true),
        (slot: _OwenSlots.logCaffeine5, daysAgo: 4, cups: 2, drink: 'Cold Brew', after2pm: false),
        (slot: _OwenSlots.logCaffeine6, daysAgo: 5, cups: 1, drink: 'Tea', after2pm: false),
        (slot: _OwenSlots.logCaffeine7, daysAgo: 6, cups: 2, drink: 'Pour-over', after2pm: false),
        (slot: _OwenSlots.logCaffeine8, daysAgo: 7, cups: 3, drink: 'Espresso', after2pm: true),
        (slot: _OwenSlots.logCaffeine9, daysAgo: 8, cups: 1, drink: 'Tea', after2pm: false),
        (slot: _OwenSlots.logCaffeine10, daysAgo: 9, cups: 4, drink: 'Cold Brew', after2pm: true),
      ];
      for (final c in extraCaffeine) {
        final id = ctx.resolveUuidV7(
          bucket: PremadeBuckets.logNodes,
          slot: c.slot,
          daysAgo: c.daysAgo,
        );
        await db.into(db.logNodes).insertOnConflictUpdate(
              LogNodesCompanion.insert(
                id: id,
                schemaId: caffeineSchema.id,
                schemaVersion: caffeineSchema.currentVersion,
                nodeKind: const Value('log'),
                logicalDate: dateAgo(c.daysAgo),
                occurredAtUtc: msAgo(c.daysAgo),
                status: const Value('logged'),
                title: const Value('Coffee & Focus'),
                payloadJson: Value(
                  jsonEncode(<String, Object?>{
                    'cups': c.cups,
                    'drink': c.drink,
                    'after_2pm': c.after2pm,
                  }),
                ),
                source: Value(src),
                createdAtUtc: msAgo(c.daysAgo),
                updatedHlc: hlc,
                deletedAtUtc: const Value<int?>(null),
              ),
            );
        ctx.track(PremadeBuckets.logNodes, id);
      }
    }

    // 3. 3 historical Life Events anchoring Owen's multi-decade timeline.
    if (lifeEventSchema != null) {
      const historicalEvents = <({
        int slot,
        String isoDate,
        int utcYear,
        int utcMonth,
        int utcDay,
        String title,
        String category,
        String location,
        List<String> people,
        String notes,
      })>[
        (
          slot: _OwenSlots.logEventGrad,
          isoDate: '2013-05-24',
          utcYear: 2013,
          utcMonth: 5,
          utcDay: 24,
          title: 'Graduated Industrial Design',
          category: 'Career',
          location: 'Portland, OR',
          people: <String>['Maya'],
          notes: 'Presented campus wayfinding thesis model to faculty.',
        ),
        (
          slot: _OwenSlots.logEventWedding,
          isoDate: '2017-09-16',
          utcYear: 2017,
          utcMonth: 9,
          utcDay: 16,
          title: 'Married Maya',
          category: 'Relationship',
          location: 'Oregon Coast',
          people: <String>['Maya'],
          notes: 'Cloudy cedar grove ceremony overlooking the tide pools.',
        ),
        (
          slot: _OwenSlots.logEventLeoBirth,
          isoDate: '2022-08-19',
          utcYear: 2022,
          utcMonth: 8,
          utcDay: 19,
          title: 'Leo Was Born',
          category: 'Milestone',
          location: 'Portland, OR',
          people: <String>['Maya', 'Leo'],
          notes: 'First morning holding Leo while dawn light hit the window.',
        ),
      ];
      for (final ev in historicalEvents) {
        final id = ctx.resolveUuidV7(
          bucket: PremadeBuckets.logNodes,
          slot: ev.slot,
          daysAgo: 120,
        );
        await db.into(db.logNodes).insertOnConflictUpdate(
              LogNodesCompanion.insert(
                id: id,
                schemaId: lifeEventSchema.id,
                schemaVersion: lifeEventSchema.currentVersion,
                nodeKind: const Value('log'),
                logicalDate: ev.isoDate,
                occurredAtUtc: DateTime.utc(
                  ev.utcYear,
                  ev.utcMonth,
                  ev.utcDay,
                  12,
                ).millisecondsSinceEpoch,
                status: const Value('logged'),
                title: Value(ev.title),
                payloadJson: Value(
                  jsonEncode(<String, Object?>{
                    'category': ev.category,
                    'significance': 5,
                    'location': ev.location,
                    'people': ev.people,
                  }),
                ),
                notesMd: Value(ev.notes),
                source: Value(src),
                createdAtUtc: msAgo(120),
                updatedHlc: hlc,
                deletedAtUtc: const Value<int?>(null),
              ),
            );
        ctx.track(PremadeBuckets.logNodes, id);
      }
    }

    // 4. 1 Mobility workout (omits distance_km so Run 500 km stays 142.5 km).
    if (workoutSchema != null) {
      final mobId = ctx.resolveUuidV7(
        bucket: PremadeBuckets.logNodes,
        slot: _OwenSlots.logWorkoutMobility,
        daysAgo: 7,
      );
      await db.into(db.logNodes).insertOnConflictUpdate(
            LogNodesCompanion.insert(
              id: mobId,
              schemaId: workoutSchema.id,
              schemaVersion: workoutSchema.currentVersion,
              nodeKind: const Value('log'),
              logicalDate: dateAgo(7),
              occurredAtUtc: msAgo(7),
              status: const Value('logged'),
              title: const Value('Evening Mobility & Stretch'),
              payloadJson: const Value(
                '{"session_type":"Mobility","duration_min":35}',
              ),
              notesMd: const Value(
                'Focused on hips and calves ahead of weekend tempo miles.',
              ),
              source: Value(src),
              createdAtUtc: msAgo(7),
              updatedHlc: hlc,
              deletedAtUtc: const Value<int?>(null),
            ),
          );
      ctx.track(PremadeBuckets.logNodes, mobId);
    }

    // 5. 4 curated Saved Views (storing both schemaId and schemaSlug).
    final views = <({int slot, int order, String name, SavedViewKind kind, String config})>[
      (
        slot: _OwenSlots.viewRunningLogbook,
        order: 0,
        name: 'Running Logbook',
        kind: SavedViewKind.table,
        config: TableViewConfig(
          schemaId: workoutSchema?.id,
          schemaSlug: 'workout',
          fieldFilter: const TableFieldFilter(
            fieldKey: 'session_type',
            operator: TableFilterOperator.equals,
            value: 'Running',
          ),
        ).toJsonString(),
      ),
      (
        slot: _OwenSlots.viewSleepTrend,
        order: 1,
        name: 'Sleep Recovery Trend',
        kind: SavedViewKind.chart,
        config: ChartViewConfig(
          chartKind: ChartKind.line,
          schemaId: sleepSchema?.id,
          schemaSlug: 'sleep',
          metricFieldKey: 'duration_hrs',
          aggregation: ChartAggregation.avg,
          dateRange: DateRangePreset.last30Days,
        ).toJsonString(),
      ),
      (
        slot: _OwenSlots.viewCoffeeSleep,
        order: 2,
        name: 'Coffee vs Sleep Correlation',
        kind: SavedViewKind.chart,
        config: ChartViewConfig(
          chartKind: ChartKind.correlation,
          schemaId: caffeineSchema?.id,
          schemaSlug: 'caffeine',
          metricFieldKey: 'cups',
          aggregation: ChartAggregation.sum,
          secondarySchemaId: sleepSchema?.id,
          secondarySchemaSlug: 'sleep',
          secondaryMetricFieldKey: 'duration_hrs',
          secondaryAggregation: ChartAggregation.avg,
          dateRange: DateRangePreset.last30Days,
        ).toJsonString(),
      ),
      (
        slot: _OwenSlots.viewLifeArc,
        order: 3,
        name: 'Birth-to-Future Life Arc',
        kind: SavedViewKind.timeline,
        config: const TimelineViewConfig(
          zoomLevel: TimelineZoomLevel.decades,
          enabledLayers: kDefaultTimelineLayers,
        ).toJsonString(),
      ),
    ];

    for (final v in views) {
      final viewId = ctx.resolveUuidV7(
        bucket: PremadeBuckets.savedViews,
        slot: v.slot,
        daysAgo: 0,
      );
      await db.into(db.savedViews).insertOnConflictUpdate(
            SavedViewsCompanion.insert(
              id: viewId,
              name: v.name,
              viewKind: v.kind.dbValue,
              configJson: v.config,
              sortOrder: Value(v.order),
              updatedHlc: hlc,
              deletedAtUtc: const Value<int?>(null),
            ),
          );
      ctx.track(PremadeBuckets.savedViews, viewId);
    }
  }
}

Future<void> _upgradePremadeSchemaIfTracked({
  required PremadeSeedContext ctx,
  required String slug,
  required LogSchemaDefinition definition,
  required bool prefillLastValues,
}) async {
  final db = ctx.db;
  final existing = await (db.select(db.logSchemas)
        ..where((t) => t.slug.equals(slug)))
      .getSingleOrNull();
  if (existing == null ||
      !ctx.wasPreviouslyTracked(PremadeBuckets.logSchemas, existing.id)) {
    return;
  }

  final definitionJson = definition.toJsonString();
  final existingVersion = await (db.select(db.logSchemaVersions)
        ..where(
          (t) =>
              t.schemaId.equals(existing.id) &
              t.version.equals(existing.currentVersion),
        ))
      .getSingleOrNull();
  if (existingVersion == null || existingVersion.definitionJson != definitionJson) {
    await db.into(db.logSchemaVersions).insertOnConflictUpdate(
          LogSchemaVersionsCompanion.insert(
            schemaId: existing.id,
            version: existing.currentVersion,
            definitionJson: definitionJson,
            createdAtUtc: existingVersion?.createdAtUtc ?? ctx.nowMs,
            updatedHlc: ctx.hlc,
          ),
        );
  }

  await (db.update(db.logSchemas)..where((t) => t.id.equals(existing.id))).write(
    LogSchemasCompanion(
      prefillLastValues: Value(prefillLastValues),
      deletedAtUtc: const Value<int?>(null),
      archivedAtUtc: const Value<int?>(null),
      updatedHlc: Value(ctx.hlc),
    ),
  );
  ctx.track(PremadeBuckets.logSchemas, existing.id);
}

Future<String> _ensureSchema({
  required PremadeSeedContext ctx,
  required String slug,
  required int fallbackSlot,
  required String name,
  required String iconKey,
  required int quickAddOrder,
  required String definitionJson,
  LogNodeKind nodeKind = LogNodeKind.log,
  bool pinnedQuickAdd = true,
  bool prefillLastValues = false,
}) async {
  final db = ctx.db;
  final existing = await (db.select(db.logSchemas)
        ..where((t) => t.slug.equals(slug)))
      .getSingleOrNull();
  if (existing != null) {
    if (ctx.wasPreviouslyTracked(PremadeBuckets.logSchemas, existing.id)) {
      if (existing.deletedAtUtc != null || existing.archivedAtUtc != null) {
        await (db.update(db.logSchemas)
              ..where((t) => t.id.equals(existing.id)))
            .write(
          LogSchemasCompanion(
            deletedAtUtc: const Value<int?>(null),
            archivedAtUtc: const Value<int?>(null),
            updatedHlc: Value(ctx.hlc),
          ),
        );
      }
      ctx.track(PremadeBuckets.logSchemas, existing.id);
    }
    return existing.id;
  }

  final id = ctx.resolveUuidV7(
    bucket: PremadeBuckets.logSchemas,
    slot: fallbackSlot,
    daysAgo: 90,
  );
  await db.into(db.logSchemas).insertOnConflictUpdate(
        LogSchemasCompanion.insert(
          id: id,
          slug: slug,
          name: name,
          iconKey: Value(iconKey),
          nodeKind: Value(nodeKind.dbValue),
          currentVersion: const Value(1),
          pinnedQuickAdd: Value(pinnedQuickAdd),
          quickAddOrder: Value(quickAddOrder),
          prefillLastValues: Value(prefillLastValues),
          source: Value(ctx.source),
          updatedHlc: ctx.hlc,
          deletedAtUtc: const Value<int?>(null),
          archivedAtUtc: const Value<int?>(null),
        ),
      );
  await db.into(db.logSchemaVersions).insertOnConflictUpdate(
        LogSchemaVersionsCompanion.insert(
          schemaId: id,
          version: 1,
          definitionJson: definitionJson,
          createdAtUtc: ctx.nowMs,
          updatedHlc: ctx.hlc,
        ),
      );
  ctx.track(PremadeBuckets.logSchemas, id);
  return id;
}
