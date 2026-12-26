# LifeOS — Codebase Map

> Keep this map short (~70 lines) and up to date after every milestone so new chats can jump directly to the right files with minimal token overhead.

## Current Status
- **Stage**: **IA & Navigation Redesign complete** (built atop Phase 2: calm `Today · Plan · Atlas · Data · [+]` edge-to-edge bottom dock w/ docked swipeable sub-tabs, context-aware Quick Add, global `SavedViewsSheet`, Timeline in `Atlas`, `LogTypesView` in `Data → Types`, read-first `Edit` modes, unified single-day `Today` activity w/ body swipe, full-page categorized `SettingsPage`, **Logs / Log Types** terminology).
- **Next**: **Phase 1.6** (Privacy & Data Export/Import) or **Phase 3** (Sync, MCP & Private Vault).
- **Full Spec**: [`docs/architecture_plan.md`](architecture_plan.md) | **Design Spec Placeholder**: [`docs/visual_design_spec.md`](visual_design_spec.md)

> **Premade Profile Invariant**: Every new feature phase MUST add or extend a `PremadeProfileModule` in `apps/flutter_app/lib/core/demo/` (registering it in `PremadeProfileSeeder.defaultModules`) and bump `kCurrentPremadeProfileVersion` in `premade_profile_manifest.dart` so Settings' **Basic Profile Fill** / **Update Premade Profile** / **Clear Premade Profile** stay complete and safely removable for Owen Mercer across every feature.

## Implemented Files

### Docs, CI & Shared Contracts
- `README.md` — Project overview and 4-phase roadmap summary.
- `.github/workflows/android-apk.yml` — Automated Android APK build, test, artifact upload, and GitHub Release workflow (`main`).
- `.github/workflows/web-staging.yml` — Runs `flutter analyze`/`flutter test`, builds, and deploys the Flutter Web staging PWA to GitHub Pages (`staging` / `main`).
- `docs/architecture_plan.md` — Settled architecture, DB schema, sync/conflict design, MCP spec, UX/IA blueprint, verification plan.
- `docs/visual_design_spec.md` — Placeholder for Phase 4.1 Visual Graphic Design Specification (`LifeOsTokens` integration point).
- `packages/shared_contracts/README.md` — Schema overview and versioned `field_key` immutability rule.
- `packages/shared_contracts/schemas/` — `log_schema_definition.schema.json`, `sync_protocol.schema.json`, `metric_rule.schema.json` (JSON Schema Draft 2020-12).
- `packages/shared_contracts/starter_log_schemas/` — `sleep.json`, `workout.json` (includes `Running` & optional `distance_km`), `appointment.json`, `life_event.json`.

### Flutter App (`apps/flutter_app/`)
- `web/` — Standalone warm-paper PWA (`manifest.json`, cache-busting `index.html` w/ auto-update & `staging_version.json` check, icons) + Drift 2.36.0 `sqlite3.wasm` & `drift_worker.js`.
- `lib/main.dart` — Entry point enabling `SystemUiMode.edgeToEdge` and wrapping `LifeOsApp` in `ProviderScope`.
- `lib/app/` — `app.dart`, `providers.dart` (`LifeOsTab`: `today`, `plan`, `atlas`, `data`; `atlasEditModeProvider`, `logTypesEditModeProvider`), `lifeos_shell.dart` (slim per-view top ribbon w/ contextual `Photos`/`Filter`/`Edit`, persistent global `Saved Views`, active view bar, hidden MCP stub, edge-to-edge `Today · Plan · Atlas · Data · [+]` bottom dock w/ docked swipeable sub-tabs & wide-screen `NavigationRail`), `widgets/` (`paper_card.dart`, context-aware `quick_add_sheet.dart`, `search_sheet.dart`).
- `lib/core/quick_add/` — `quick_add_deeplink.dart` (`QuickAddRoute.tryParse` for `lifeos://quick-add` & web `?quick_add=`, `QuickAddDeepLinkBridge`).
- `lib/core/notifications/` — `notification_models.dart`, `notification_platform{,_stub,_io}.dart` (`MethodChannel`), `notification_engine.dart` (task/appointment/rhythm alarm sync & shade actions).
- `lib/core/photos/` — `photo_link_provider.dart` (Google Photos date templates + Android MediaStore), `photo_platform{,_stub,_web,_io}.dart`.
- `lib/core/theme/` — `lifeos_tokens.dart` (`LifeOsTokens` `ThemeExtension`, warm paper Light/Dark palettes), `lifeos_theme.dart` (brightness-aware edge-to-edge `SystemUiOverlayStyle`).
- `lib/core/time/` — `logical_date.dart` (DST-safe `YYYY-MM-DD`, rollover hour, travel math), `age_calculator.dart` (`LifeAge`).
- `lib/core/sync/` — `uuid_v7.dart` (monotonic RFC 9562, dart2js-safe), `hlc.dart`, `change_log_writer.dart`.
- `lib/core/demo/` — `premade_profile_manifest.dart` (v6), `premade_profile_module.dart`, `owen_mercer_modules.dart` (5 schemas, 37 logs, 8 journals, 11 tasks incl. 3 maintenance timers, 2 notification states, 4 saved views), `premade_profile_seeder.dart`.
- `lib/core/updates/` — `app_updater.dart`, `updater_factory*.dart`, `web_update_reloader*.dart`, `app_version.dart`, `release_info.dart`, `android_apk_installer.dart`, `github_release_updater.dart`.
- `lib/core/db/`
  - `app_database.dart` + `app_database.g.dart` — Drift schema v2 (16 tables, 8 DAOs, `PRAGMA foreign_keys = ON`, v1→v2 `tasks` kind & maintenance timer migration).
  - `fts_schema.dart` — `fts_search` FTS5 virtual table, insert/update/delete triggers, rebuild SQL.
  - `connection/`, `tables/`, `daos/` — 5 table files, 8 DAOs w/ `*.g.dart`.
- `lib/features/data_centre/`
  - `domain/` — `saved_view_models.dart` (`DataTabSubView`: `logs`, `charts`, `types`), `table_engine.dart`, `analytics_engine.dart`.
  - `application/` — `data_centre_repository.dart`, `data_centre_providers.dart` (cross-tab `applySavedViewToProviders` incl. `Atlas → Timeline`).
  - `presentation/` — `data_tab.dart` (`Logs | Charts | Types`), `views/` (`data_tables_view.dart` + `LogsFilterSheet`, `data_charts_view.dart`), `widgets/chart_painters.dart`, `sheets/` (`saved_views_sheet.dart` global sheet, `inline_cell_editor_dialog.dart`, `save_view_dialog.dart`, `table_field_filter_sheet.dart`).
- `lib/features/timeline/`
  - `domain/` — `timeline_models.dart`, `timeline_engine.dart`.
  - `application/` — `timeline_providers.dart` (incl. `activeTimelineSnapshotProvider`).
  - `presentation/` — `life_timeline_painter.dart`, `life_timeline_view.dart` (hosted under `Atlas → Timeline`) + `TimelineFilterSheet`.
- `lib/features/plan/`
  - `domain/` — `maintenance_engine.dart` (geometric ~10% To-Do Soon lead formula + optional override), `recurrence_engine.dart`, `task_models.dart` (`TaskKind`: `anytime`, `dated`, `maintenance`).
  - `application/` — `plan_repository.dart` (per-kind normalization, maintenance completion spawning, `undoSpawnedCompletion`), `plan_providers.dart` (`PlanTaskFilter`: `todo`, `upcoming`, `anytime`, `maintenance`, `byGoal`).
  - `presentation/` — `plan_tab.dart` (`Calendar | Tasks`, `To-Do` sections, `Anytime` quick-capture, `Maintenance` timer groups + Undo SnackBar) + `PlanTaskFilterSheet`, `widgets/task_card.dart`, `sheets/` (`task_editor_sheet.dart`, `media_store_photo_sheet.dart` + `openPhotosForDate`).
- `lib/features/journal/`
  - `domain/` — `journal_models.dart`, `journal_mention_parser.dart`, `journal_date_formatter.dart`.
  - `application/` — `journal_repository.dart`, `journal_providers.dart` (circular-safe `stepDays`).
  - `presentation/` — `today_tab.dart` (compact date stepper, body swipe day-stepping, Markdown editor, unified single-day chronological activity list, discreet collapsible Maintenance card), `sheets/`, `widgets/`.
- `lib/features/log_nodes/`
  - `domain/` — `log_schema_models.dart`, `log_payload_validator.dart`, `log_summary_formatter.dart`, `starter_log_schemas.dart`, `prefill_engine.dart`.
  - `application/` — `log_node_repository.dart`, `log_node_providers.dart`.
  - `presentation/` — `pages/schema_studio_page.dart` (exports read-first `LogTypesView` for `Data → Types` + thin `SchemaStudioPage` wrapper), `sheets/` (`log_node_editor_sheet.dart`, `schema_editor_sheet.dart`), `widgets/`.
- `lib/features/atlas/`
  - `domain/` — `atlas_models.dart`, `goal_progress_engine.dart`, `atlas_icons.dart`.
  - `application/` — `atlas_repository.dart`, `atlas_providers.dart` (`AtlasSubView`: `regions`, `eras`, `timeline`).
  - `presentation/` — `atlas_tab.dart` (read-first `Goals | Chapters | Timeline` w/ Edit mode) + `AtlasFilterSheet`, `goal_detail_page.dart`, `widgets/atlas_progress_bar.dart`, `sheets/`.
- `lib/features/settings/` — `application/` (`app_update_controller.dart`, `premade_profile_controller.dart`), `presentation/` (`settings_page.dart` full-page 5-section Settings w/o duplicate Schema Studio card; `settings_sheet.dart` forwarding wrapper).
- `android/app/src/main/` — `MainActivity.kt` (edge-to-edge `WindowCompat` + channels), `res/values{,-night}/styles.xml` (transparent system bars), receivers, MediaStore handler, Quick-Add widget.
- `test/` — `core/`, `app/lifeos_shell_test.dart`, `features/{atlas,log_nodes,journal,plan,data_centre,timeline,settings}/` (141 tests passing).

## Upcoming Phases
- **Phase 1.6**: Privacy & Data Export/Import.
- **Phase 3**: `apps/server/` (Hono sync + `/mcp`), `packages/mcp_core/`, `apps/mcp_local/`, `features/mcp_inbox/`, Private Vault AES-256-GCM, Desktop/Web/iOS.
