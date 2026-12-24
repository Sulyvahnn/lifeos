import 'package:material_ui/material_ui.dart';

import '../../atlas/domain/atlas_models.dart';
import 'log_schema_models.dart';

/// Metadata for a selectable Log Node schema icon persisted in `icon_key`.
@immutable
class LogIconOption {
  const LogIconOption({
    required this.key,
    required this.label,
    required this.icon,
  });

  final String key;
  final String label;
  final IconData icon;
}

/// Curated icon registry for Log Node schemas (all starter & custom icons).
const List<LogIconOption> logSchemaIconRegistry = <LogIconOption>[
  LogIconOption(key: 'bedtime', label: 'Sleep', icon: Icons.bedtime_outlined),
  LogIconOption(
    key: 'fitness_center',
    label: 'Workout',
    icon: Icons.fitness_center_outlined,
  ),
  LogIconOption(key: 'event', label: 'Event', icon: Icons.event_outlined),
  LogIconOption(
    key: 'auto_awesome',
    label: 'Highlight',
    icon: Icons.auto_awesome_outlined,
  ),
  LogIconOption(
    key: 'local_cafe',
    label: 'Coffee',
    icon: Icons.local_cafe_outlined,
  ),
  LogIconOption(
    key: 'restaurant',
    label: 'Meal',
    icon: Icons.restaurant_outlined,
  ),
  LogIconOption(
    key: 'mood',
    label: 'Mood',
    icon: Icons.sentiment_satisfied_outlined,
  ),
  LogIconOption(
    key: 'medication',
    label: 'Health',
    icon: Icons.medication_outlined,
  ),
  LogIconOption(
    key: 'directions_run',
    label: 'Run',
    icon: Icons.directions_run_outlined,
  ),
  LogIconOption(
    key: 'menu_book',
    label: 'Reading',
    icon: Icons.menu_book_outlined,
  ),
  LogIconOption(
    key: 'payments',
    label: 'Finance',
    icon: Icons.payments_outlined,
  ),
  LogIconOption(key: 'notes', label: 'Notes', icon: Icons.notes_outlined),
  LogIconOption(key: 'work', label: 'Work', icon: Icons.work_outline),
  LogIconOption(key: 'spa', label: 'Calm', icon: Icons.spa_outlined),
  LogIconOption(key: 'favorite', label: 'Heart', icon: Icons.favorite_outline),
  LogIconOption(key: 'bolt', label: 'Energy', icon: Icons.bolt_outlined),
];

/// Resolves a persisted `log_schemas.icon_key` string with safe fallback.
IconData resolveLogSchemaIcon(String iconKey) {
  for (final option in logSchemaIconRegistry) {
    if (option.key == iconKey) {
      return option.icon;
    }
  }
  return Icons.notes_outlined;
}

/// Default reminder lead times (minutes relative to `occurred_at_utc`) for
/// future-dated appointments.
const List<int> kDefaultAppointmentReminderOffsets = <int>[-15, -60];

/// Selectable reminder chips shown when creating or editing an Appointment.
@immutable
class AppointmentReminderOption {
  const AppointmentReminderOption({
    required this.offsetMin,
    required this.label,
  });

  final int offsetMin;
  final String label;
}

const List<AppointmentReminderOption> kAppointmentReminderOptions =
    <AppointmentReminderOption>[
  AppointmentReminderOption(offsetMin: -5, label: '5m before'),
  AppointmentReminderOption(offsetMin: -15, label: '15m before'),
  AppointmentReminderOption(offsetMin: -30, label: '30m before'),
  AppointmentReminderOption(offsetMin: -60, label: '1h before'),
  AppointmentReminderOption(offsetMin: -1440, label: '1 day before'),
];

/// Editable/deletable starter template mirroring
/// `packages/shared_contracts/starter_log_schemas/*.json`.
@immutable
class StarterLogSchemaSeed {
  const StarterLogSchemaSeed({
    required this.slug,
    required this.name,
    required this.iconKey,
    required this.nodeKind,
    required this.pinnedQuickAdd,
    required this.quickAddOrder,
    required this.prefillLastValues,
    required this.definition,
  });

  final String slug;
  final String name;
  final String iconKey;
  final LogNodeKind nodeKind;
  final bool pinnedQuickAdd;
  final int quickAddOrder;
  final bool prefillLastValues;
  final LogSchemaDefinition definition;
}

/// Canonical Sleep starter schema definition.
const LogSchemaDefinition kStarterSleepDefinition = LogSchemaDefinition(
  defaultChartMetric: 'duration_hrs',
  aggregation: MetricAggregation.avg,
  displaySummaryTemplate: '{{duration_hrs}}h · Quality {{quality}}/5',
  fields: <LogFieldDefinition>[
    LogFieldDefinition(
      key: 'duration_hrs',
      label: 'Duration',
      type: LogFieldType.number,
      unit: 'hrs',
      min: 0,
      max: 24,
      step: 0.25,
      required: true,
    ),
    LogFieldDefinition(
      key: 'quality',
      label: 'Quality',
      type: LogFieldType.rating,
      min: 1,
      max: 5,
      step: 1,
      required: true,
    ),
    LogFieldDefinition(
      key: 'bedtime',
      label: 'Bedtime',
      type: LogFieldType.timeOfDay,
    ),
    LogFieldDefinition(
      key: 'wake_time',
      label: 'Wake Time',
      type: LogFieldType.timeOfDay,
    ),
    LogFieldDefinition(
      key: 'notes',
      label: 'Notes',
      type: LogFieldType.longText,
    ),
  ],
);

/// Canonical Workout starter schema definition (with repeatable exercises and
/// optional Running `distance_km`).
const LogSchemaDefinition kStarterWorkoutDefinition = LogSchemaDefinition(
  defaultChartMetric: 'duration_min',
  aggregation: MetricAggregation.sum,
  displaySummaryTemplate: '{{session_type}} · {{duration_min}} min · {{distance_km}} km',
  fields: <LogFieldDefinition>[
    LogFieldDefinition(
      key: 'session_type',
      label: 'Session Type',
      type: LogFieldType.select,
      options: <String>[
        'Strength',
        'Running',
        'Cardio',
        'Mobility',
        'Sport',
        'Other',
      ],
      allowCustomOption: true,
      required: true,
    ),
    LogFieldDefinition(
      key: 'duration_min',
      label: 'Duration',
      type: LogFieldType.durationMin,
      unit: 'min',
      min: 1,
      max: 480,
    ),
    LogFieldDefinition(
      key: 'distance_km',
      label: 'Distance',
      type: LogFieldType.number,
      unit: 'km',
      min: 0,
      step: 0.1,
    ),
    LogFieldDefinition(
      key: 'exercises',
      label: 'Exercises',
      type: LogFieldType.repeatableGroup,
      subFields: <LogFieldDefinition>[
        LogFieldDefinition(
          key: 'exercise_name',
          label: 'Exercise',
          type: LogFieldType.text,
          required: true,
        ),
        LogFieldDefinition(
          key: 'sets',
          label: 'Sets',
          type: LogFieldType.number,
          min: 1,
          max: 100,
          step: 1,
        ),
        LogFieldDefinition(
          key: 'reps',
          label: 'Reps',
          type: LogFieldType.number,
          min: 1,
          max: 500,
          step: 1,
        ),
        LogFieldDefinition(
          key: 'weight',
          label: 'Weight',
          type: LogFieldType.unitNumber,
          unit: 'lb',
          units: <String>['lb', 'kg'],
          min: 0,
        ),
        LogFieldDefinition(
          key: 'rpe',
          label: 'RPE',
          type: LogFieldType.rating,
          min: 1,
          max: 10,
          step: 0.5,
        ),
      ],
    ),
  ],
);

/// Canonical Appointment starter schema definition.
const LogSchemaDefinition kStarterAppointmentDefinition = LogSchemaDefinition(
  defaultChartMetric: 'category',
  aggregation: MetricAggregation.count,
  displaySummaryTemplate: '{{category}} · {{location}}',
  fields: <LogFieldDefinition>[
    LogFieldDefinition(
      key: 'location',
      label: 'Location',
      type: LogFieldType.text,
    ),
    LogFieldDefinition(
      key: 'contact',
      label: 'Contact',
      type: LogFieldType.text,
    ),
    LogFieldDefinition(
      key: 'category',
      label: 'Category',
      type: LogFieldType.select,
      options: <String>['Health', 'Work', 'Personal', 'Errand', 'Social', 'Travel'],
      allowCustomOption: true,
    ),
    LogFieldDefinition(
      key: 'prep_notes',
      label: 'Prep Notes',
      type: LogFieldType.longText,
    ),
  ],
);

/// Canonical Life Event starter schema definition.
const LogSchemaDefinition kStarterLifeEventDefinition = LogSchemaDefinition(
  defaultChartMetric: 'significance',
  aggregation: MetricAggregation.count,
  displaySummaryTemplate: '{{category}} · Significance {{significance}}/5',
  fields: <LogFieldDefinition>[
    LogFieldDefinition(
      key: 'category',
      label: 'Category',
      type: LogFieldType.select,
      options: <String>[
        'Milestone',
        'Relationship',
        'Career',
        'Health',
        'Travel',
        'Home',
        'Learning',
        'Memory',
      ],
      allowCustomOption: true,
      required: true,
    ),
    LogFieldDefinition(
      key: 'significance',
      label: 'Significance',
      type: LogFieldType.rating,
      min: 1,
      max: 5,
      step: 1,
      required: true,
    ),
    LogFieldDefinition(
      key: 'location',
      label: 'Location',
      type: LogFieldType.text,
    ),
    LogFieldDefinition(
      key: 'people',
      label: 'People',
      type: LogFieldType.multiSelect,
      options: <String>[],
      allowCustomOption: true,
    ),
  ],
);

/// Ordered list of the 4 editable/deletable starter Log Node schemas.
const List<StarterLogSchemaSeed> kStarterLogSchemaSeeds =
    <StarterLogSchemaSeed>[
  StarterLogSchemaSeed(
    slug: 'sleep',
    name: 'Sleep',
    iconKey: 'bedtime',
    nodeKind: LogNodeKind.log,
    pinnedQuickAdd: true,
    quickAddOrder: 1,
    prefillLastValues: false,
    definition: kStarterSleepDefinition,
  ),
  StarterLogSchemaSeed(
    slug: 'workout',
    name: 'Workout',
    iconKey: 'fitness_center',
    nodeKind: LogNodeKind.log,
    pinnedQuickAdd: true,
    quickAddOrder: 2,
    prefillLastValues: true,
    definition: kStarterWorkoutDefinition,
  ),
  StarterLogSchemaSeed(
    slug: 'appointment',
    name: 'Appointment',
    iconKey: 'event',
    nodeKind: LogNodeKind.appointment,
    pinnedQuickAdd: true,
    quickAddOrder: 3,
    prefillLastValues: false,
    definition: kStarterAppointmentDefinition,
  ),
  StarterLogSchemaSeed(
    slug: 'life_event',
    name: 'Life Event',
    iconKey: 'auto_awesome',
    nodeKind: LogNodeKind.log,
    pinnedQuickAdd: true,
    quickAddOrder: 4,
    prefillLastValues: false,
    definition: kStarterLifeEventDefinition,
  ),
];
