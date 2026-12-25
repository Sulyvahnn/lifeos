# LifeOS — Codebase Map

> Keep this map short (~65 lines) and up to date after every milestone so new chats can jump directly to the right files with minimal token overhead.

## Current Status
- **Stage**: **Phase 1.5 complete** (Plan Module: native Month/Week/Agenda Calendar, clean To-Do Tasks w/ Inbox/Auto-Rollover/Checklists/RFC-5545 Recurrence, Android exact-alarm notifications & Daily Rhythm nudges, zero-storage Photo date deep-links, and Owen Mercer v4).
- **Next**: **Phase 1.6** — Settings, Privacy & Data Export/Import.
- **Full Spec**: [`docs/architecture_plan.md`](architecture_plan.md) | **Design Spec Placeholder**: [`docs/visual_design_spec.md`](visual_design_spec.md)

> **Premade Profile Invariant**: Every new feature phase MUST add or extend a `PremadeProfileModule` in `apps/flutter_app/lib/core/demo/` (registering it in `PremadeProfileSeeder.defaultModules`) and bump `kCurrentPremadeProfileVersion` in `premade_profile_manifest.dart` so Settings' **Basic Profile Fill** / **Update Premade Profile** / **Clear Premade Profile** stay complete and safely removable for Owen Mercer across every feature.

## Implemented Files

### Docs, CI & Shared Contracts
- `README.md` — Project overview and 4-phase roadmap summary.
- `.github/workflows/android-apk.yml` — Automated Android APK build, test, artifact upload, and GitHub Release workflow (`main`).
- `.github/workflows/web-staging.yml` — Runs `flutter analyze`/`flutter test`, builds, and deploys the Flutter Web staging PWA to GitHub Pages (`staging` / `main`).
- `docs/architecture_plan.md` — Settled architecture, DB schema, sync/conflict design, MCP spec, UX blueprint, verification plan.
- `docs/visual_design_spec.md` — Placeholder for Phase 4.1 Visual Graphic Design Specification (`LifeOsTokens` integration point).
- `packages/shared_contracts/README.md` — Schema overview and versioned `field_key` immutability rule.
- `packages/shared_contracts/schemas/` — `log_schema_definition.schema.json`, `sync_protocol.schema.json`, `metric_rule.schema.json` (JSON Schema Draft 2020-12).
- `packages/shared_contracts/starter_log_schemas/` — `sleep.json`, `workout.json` (includes `Running` & optional `distance_km`), `appointment.json`, `life_event.json`.

### Flutter App (`apps/flutter_app/`)
- `web/` — Standalone warm-paper PWA (`manifest.json`, cache-busting `index.html` w/ auto-update & `staging_version.json` check, icons) + Drift 2.36.0 `sqlite3.wasm` & `drift_worker.js`.
- `lib/main.dart` — Entry point wrapping `LifeOsApp` in `ProviderScope`.
- `lib/app/` — `app.dart`, `providers.dart`, `lifeos_shell.dart` (starter schema bootstrap, `QuickAddDeepLinkBridge` incl. `journal`/`task`, notification shade action drain + alarm reschedule observer), `widgets/` (`paper_card.dart`, `quick_add_sheet.dart` w/ `TaskEditorSheet` & `JournalSnippetSheet`, `search_sheet.dart` w/ Atlas, `log_node`, `journal_day`, & `task` deep-links).
- `lib/core/quick_add/` — `quick_add_deeplink.dart` (`QuickAddRoute.tryParse` for `lifeos://quick-add` & web `?quick_add=`, `QuickAddDeepLinkBridge`).
- `lib/core/notifications/` — `notification_models.dart`, `notification_platform{,_stub,_io}.dart` (`MethodChannel`), `notification_engine.dart` (task/appointment/rhythm alarm sync & shade actions).
- `lib/core/photos/` — `photo_link_provider.dart` (Google Photos date templates + Android MediaStore), `photo_platform{,_stub,_web,_io}.dart`.
- `lib/core/theme/` — `lifeos_tokens.dart` (`LifeOsTokens` `ThemeExtension`, warm paper Light/Dark palettes), `lifeos_theme.dart`.
- `lib/core/time/` — `logical_date.dart` (DST-safe `YYYY-MM-DD`, rollover hour, travel math), `age_calculator.dart` (`LifeAge`).
- `lib/core/sync/` — `uuid_v7.dart` (monotonic RFC 9562, dart2js-safe), `hlc.dart`, `change_log_writer.dart`.
- `lib/core/demo/` — `premade_profile_manifest.dart` (v4), `premade_profile_module.dart`, `owen_mercer_modules.dart` (`ProfilePrefs`, `Atlas`, `AtlasActivity`, `LogNodeEngine`, `SparseJournalDemoModule`, `PlanModuleDemoModule`: 5 schemas, 17 logs, 8 journals, 8 tasks, 2 notification states), `premade_profile_seeder.dart` (cleans `notification_state`).
- `lib/core/updates/` — `app_updater.dart`, `updater_factory*.dart`, `web_update_reloader*.dart`, `app_version.dart`, `release_info.dart`, `android_apk_installer.dart`, `github_release_updater.dart`.
- `lib/core/db/`
  - `app_database.dart` + `app_database.g.dart` — Drift schema v1 (16 tables, 7 DAOs, `PRAGMA foreign_keys = ON`).
  - `fts_schema.dart` — `fts_search` FTS5 virtual table, insert/update/delete triggers (with `is_private` cascade & encrypted payload guard), rebuild SQL.
  - `connection/` — Conditional export (`connection.dart`, `connection_native.dart`, `connection_web.dart`, `connection_unsupported.dart`).
  - `tables/` — `atlas_tables.dart`, `journal_tables.dart`, `log_node_tables.dart`, `task_tables.dart`, `system_tables.dart`.
  - `daos/` — `atlas_dao.dart`, `journal_dao.dart`, `log_node_dao.dart`, `plan_dao.dart`, `search_dao.dart`, `change_log_dao.dart`, `preferences_dao.dart` (with `*.g.dart`).
- `lib/features/plan/`
  - `domain/` — `recurrence_engine.dart` (drift-free RFC-5545 subset), `task_models.dart` (`TaskView`, rollover, checklist, `CalendarDayBundle`).
  - `application/` — `plan_repository.dart` (CRUD, checklist toggle, rollover, deterministic recurrence spawning), `plan_providers.dart`.
  - `presentation/` — `plan_tab.dart` (Month/Week/Agenda Calendar + Inbox/Today/Upcoming/By Goal Tasks), `widgets/task_card.dart`, `sheets/` (`task_editor_sheet.dart`, `media_store_photo_sheet.dart` + `openPhotosForDate`).
- `lib/features/journal/`
  - `domain/` — `journal_models.dart`, `journal_mention_parser.dart`, `journal_date_formatter.dart`.
  - `application/` — `journal_repository.dart`, `journal_providers.dart`.
  - `presentation/` — `today_tab.dart` (inline Photos button + interactive task context strip w/ rollover badges), `sheets/` (`journal_date_navigator_sheet.dart`, `journal_snippet_sheet.dart`), `widgets/` (`journal_editor_card.dart`, `journal_markdown_view.dart`, `on_this_day_card.dart`).
- `lib/features/log_nodes/`
  - `domain/` — `log_schema_models.dart` (12 field types), `log_payload_validator.dart`, `log_summary_formatter.dart`, `starter_log_schemas.dart`, `prefill_engine.dart`.
  - `application/` — `log_node_repository.dart` (`onAppointmentChanged` hook), `log_node_providers.dart`.
  - `presentation/` — `pages/schema_studio_page.dart`, `sheets/` (`log_node_editor_sheet.dart`, `schema_editor_sheet.dart`), `widgets/` (`dynamic_field_widgets.dart`, `log_node_card.dart`).
- `lib/features/atlas/`
  - `domain/` — `atlas_models.dart`, `goal_progress_engine.dart`, `atlas_icons.dart`.
  - `application/` — `atlas_repository.dart`, `atlas_providers.dart`.
  - `presentation/` — `atlas_tab.dart`, `goal_detail_page.dart` (`log_node`, `journal_day`, & `task` timeline taps), `widgets/atlas_progress_bar.dart`, `sheets/` (`region_editor_sheet.dart`, `goal_editor_sheet.dart`, `milestone_editor_sheet.dart`, `era_editor_sheet.dart`).
- `lib/features/` (other tabs & settings) — `data_centre/presentation/data_tab.dart`, `settings/` (`application/app_update_controller.dart`, `application/premade_profile_controller.dart`, `presentation/settings_sheet.dart` w/ Daily Rhythm, Photos, Drift, On This Day, Schema Studio, Basic Profile Fill/Clear, Web Staging reloader).
- `android/app/src/main/` — `MainActivity.kt` (`app_updater`, `quick_add_deeplink`, `notifications`, `photo_links` channels), `QuickAddWidgetProvider.kt`, `LifeOsAlarmStore.kt`, `NotificationAlarmReceiver.kt`, `NotificationActionReceiver.kt`, `BootRescheduleReceiver.kt`, `MediaStorePhotoHandler.kt`, `AndroidManifest.xml`, `res/`.
- `test/` — `core/{time,sync,updates,demo,db,theme}/`, `app/lifeos_shell_test.dart`, `features/atlas/`, `features/log_nodes/`, `features/journal/`, `features/plan/` (`recurrence_and_photo_test.dart`, `plan_dao_repository_test.dart`, `plan_ui_test.dart`), `features/settings/basic_profile_fill_ui_test.dart` (120 tests passing).

## Upcoming Phases
- **Phase 1.6**: Settings, Privacy & Data Export/Import.
- **Phase 2**: `features/data_centre/` (tables, charts, heatmaps, Saved Views), `features/timeline/` (120fps Birth-to-Future canvas).
- **Phase 3**: `apps/server/` (Hono sync + `/mcp`), `packages/mcp_core/`, `apps/mcp_local/`, `features/mcp_inbox/`, Private Vault AES-256-GCM, Desktop/Web/iOS.
