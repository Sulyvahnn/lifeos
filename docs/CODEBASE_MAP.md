# LifeOS — Codebase Map

> Keep this map short (~65 lines) and up to date after every milestone so new chats can jump directly to the right files with minimal token overhead.

## Current Status
- **Stage**: **Phase 1.2 complete + Basic Profile Fill** (Atlas Module + extensible **Owen Mercer** premade demo profile & selective Clear in Settings + dart2js-safe `UuidV7`).
- **Next**: **Phase 1.3** — Log Node Engine & Quick-Add (versioned schema registry, dynamic form renderer, starter templates, Schema Studio, Quick-Add FAB & Android Home Widget).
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
- `packages/shared_contracts/starter_log_schemas/` — `sleep.json`, `workout.json`, `appointment.json`, `life_event.json`.

### Flutter App (`apps/flutter_app/`)
- `web/` — Standalone warm-paper PWA (`manifest.json`, `index.html`, icons) + Drift 2.36.0 `sqlite3.wasm` & `drift_worker.js`.
- `lib/main.dart` — Entry point wrapping `LifeOsApp` in `ProviderScope`.
- `lib/app/` — `app.dart`, `providers.dart` (Riverpod 3.5 DB/sync/tab/theme/rollover/profile/updater providers), `lifeos_shell.dart`, `widgets/` (`paper_card.dart`, `quick_add_sheet.dart`, `search_sheet.dart` with Atlas goal/milestone deep-links & error handling).
- `lib/core/theme/` — `lifeos_tokens.dart` (`LifeOsTokens` `ThemeExtension`, warm paper Light/Dark palettes), `lifeos_theme.dart`.
- `lib/core/time/` — `logical_date.dart` (DST-safe `YYYY-MM-DD`, rollover hour, travel math), `age_calculator.dart` (`LifeAge`).
- `lib/core/sync/` — `uuid_v7.dart` (monotonic RFC 9562, dart2js 53-bit division-safe timestamp encoding), `hlc.dart`, `change_log_writer.dart`.
- `lib/core/demo/` — `premade_profile_manifest.dart` (versioned entity manifest), `premade_profile_module.dart` (contributor interface + slot-stable UUIDv7 reuse), `owen_mercer_modules.dart` (35yo wayfinding consultant, wife Maya, son Leo; explicit link slots & schema restore), `premade_profile_seeder.dart` (idempotent fill/update with stale pruning + FK-safe selective clear).
- `lib/core/updates/` — `app_updater.dart`, `updater_factory*.dart`, `app_version.dart`, `release_info.dart`, `android_apk_installer.dart`, `github_release_updater.dart`.
- `lib/core/db/`
  - `app_database.dart` + `app_database.g.dart` — Drift schema v1 (16 tables, 4 DAOs, `PRAGMA foreign_keys = ON`).
  - `fts_schema.dart` — `fts_search` FTS5 virtual table, insert/update/delete triggers (with `is_private` cascade & encrypted payload guard), rebuild SQL.
  - `connection/` — Conditional export (`connection.dart`, `connection_native.dart`, `connection_web.dart`, `connection_unsupported.dart`).
  - `tables/` — `atlas_tables.dart`, `journal_tables.dart`, `log_node_tables.dart`, `task_tables.dart`, `system_tables.dart`.
  - `daos/` — `atlas_dao.dart` (completed task drift touch uses `completed_at_utc`), `search_dao.dart`, `change_log_dao.dart`, `preferences_dao.dart` (with `*.g.dart`).
- `lib/features/atlas/`
  - `domain/` — `atlas_models.dart`, `goal_progress_engine.dart`, `atlas_icons.dart` (includes `sports_esports` Gaming icon).
  - `application/` — `atlas_repository.dart`, `atlas_providers.dart` (deterministic goal sorting, persisted drift toggle).
  - `presentation/` — `atlas_tab.dart` (archive-safe region reorder & era links, separate `PageStorageKey`s per sub-view), `goal_detail_page.dart`, `widgets/atlas_progress_bar.dart`, `sheets/` (`region_editor_sheet.dart`, `goal_editor_sheet.dart` with reactive metric schema dropdown, `milestone_editor_sheet.dart`, `era_editor_sheet.dart`).
- `lib/features/` (other tabs & settings) — `journal/presentation/today_tab.dart` (shows profile name & calculated age using `atlasClockProvider`), `plan/presentation/plan_tab.dart`, `data_centre/presentation/data_tab.dart`, `settings/` (`application/app_update_controller.dart`, `application/premade_profile_controller.dart`, `presentation/settings_sheet.dart` with ThemeMode, rollover hour, Atlas drift toggle, Basic Profile Fill/Clear, and updater card).
- `android/app/src/main/` — `MainActivity.kt` (`app_updater` channel), `AndroidManifest.xml`, `res/xml/file_paths.xml`.
- `test/` — `core/time/`, `core/sync/`, `core/updates/`, `core/demo/premade_profile_seeder_test.dart`, `core/db/app_database_test.dart`, `core/theme/lifeos_tokens_test.dart`, `app/lifeos_shell_test.dart`, `features/atlas/`, `features/settings/basic_profile_fill_ui_test.dart` (73 tests passing).

## Upcoming Phases
- **Phase 1.3–1.6**: Log Node engine & Quick-Add/Widget, Sparse Journal + `@mentions`, Plan (Calendar/Tasks/Alarms/Photos), Settings & Export/Import.
- **Phase 2**: `features/data_centre/` (tables, charts, heatmaps, Saved Views), `features/timeline/` (120fps Birth-to-Future canvas).
- **Phase 3**: `apps/server/` (Hono sync + `/mcp`), `packages/mcp_core/`, `apps/mcp_local/`, `features/mcp_inbox/`, Private Vault AES-256-GCM, Desktop/Web/iOS.
