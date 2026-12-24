import 'package:drift/drift.dart';

@DataClassName('AtlasRegion')
class AtlasRegions extends Table {
  @override
  String get tableName => 'atlas_regions';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get iconKey => text().named('icon_key').withDefault(const Constant('explore'))();
  TextColumn get accentToken => text().named('accent_token').nullable()();
  IntColumn get sortOrder => integer().named('sort_order').withDefault(const Constant(0))();
  IntColumn get archivedAtUtc => integer().named('archived_at_utc').nullable()();
  TextColumn get source => text().withDefault(const Constant('flutter-android'))();
  TextColumn get updatedHlc => text().named('updated_hlc')();
  IntColumn get deletedAtUtc => integer().named('deleted_at_utc').nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('AtlasEra')
class AtlasEras extends Table {
  @override
  String get tableName => 'atlas_eras';

  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get subtitle => text().withDefault(const Constant(''))();
  TextColumn get startDate => text().named('start_date')();
  TextColumn get endDate => text().named('end_date').nullable()();
  TextColumn get regionId =>
      text().named('region_id').nullable().references(AtlasRegions, #id)();
  TextColumn get notesMd => text().named('notes_md').withDefault(const Constant(''))();
  TextColumn get source => text().withDefault(const Constant('flutter-android'))();
  TextColumn get updatedHlc => text().named('updated_hlc')();
  IntColumn get deletedAtUtc => integer().named('deleted_at_utc').nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('AtlasGoal')
class AtlasGoals extends Table {
  @override
  String get tableName => 'atlas_goals';

  TextColumn get id => text()();
  TextColumn get regionId =>
      text().named('region_id').references(AtlasRegions, #id)();
  TextColumn get title => text()();
  TextColumn get descriptionMd =>
      text().named('description_md').withDefault(const Constant(''))();
  TextColumn get status => text().withDefault(const Constant('active'))();
  TextColumn get targetDate => text().named('target_date').nullable()();
  IntColumn get achievedAtUtc => integer().named('achieved_at_utc').nullable()();
  TextColumn get progressMode =>
      text().named('progress_mode').withDefault(const Constant('manual'))();
  RealColumn get manualProgressPct =>
      real().named('manual_progress_pct').withDefault(const Constant(0.0))();
  TextColumn get metricRuleJson => text().named('metric_rule_json').nullable()();
  BoolColumn get isPrivate =>
      boolean().named('is_private').withDefault(const Constant(false))();
  TextColumn get source => text().withDefault(const Constant('flutter-android'))();
  TextColumn get updatedHlc => text().named('updated_hlc')();
  IntColumn get deletedAtUtc => integer().named('deleted_at_utc').nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('AtlasMilestone')
class AtlasMilestones extends Table {
  @override
  String get tableName => 'atlas_milestones';

  TextColumn get id => text()();
  TextColumn get goalId => text().named('goal_id').references(AtlasGoals, #id)();
  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get targetDate => text().named('target_date').nullable()();
  IntColumn get completedAtUtc => integer().named('completed_at_utc').nullable()();
  IntColumn get sortOrder => integer().named('sort_order').withDefault(const Constant(0))();
  TextColumn get source => text().withDefault(const Constant('flutter-android'))();
  TextColumn get updatedHlc => text().named('updated_hlc')();
  IntColumn get deletedAtUtc => integer().named('deleted_at_utc').nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
