# LifeOS — Codebase Map

> Keep this map short (~60 lines) and up to date after every milestone so new chats can jump directly to the right files with minimal token overhead.

## Current Status
- **Stage**: **Phase 1.1 complete** (monorepo scaffold, shared contracts, Drift SQLite + FTS5 schema, `LogicalDate`/`AgeCalculator`/`UuidV7`/`HLC` utilities, `LifeOsTokens` warm paper Light/Dark 4-tab shell).
- **Next**: **Phase 1.2** — Atlas Module (Regions, Goals with manual/milestone/`log_metric` rollups, Milestones, Life Eras, reverse activity feeds).
- **Full Spec**: [`docs/architecture_plan.md`](architecture_plan.md) | **Design Spec Placeholder**: [`docs/visual_design_spec.md`](visual_design_spec.md)

## Implemented Files

### Docs, CI & Shared Contracts
- `README.md` — Project overview and 4-phase roadmap summary.
- `.github/workflows/android-apk.yml` — Automated Android APK build, test, artifact upload, and GitHub Release workflow (optional keystore secrets).
- `.github/workflows/web-staging.yml` — Builds and deploys the Flutter Web staging PWA to GitHub Pages (`staging` / `main`).
- `docs/architecture_plan.md` — Settled architecture, DB schema, sync/conflict design, MCP spec, UX blueprint, verification plan.
- `docs/visual_design_spec.md` — Placeholder for Phase 4.1 Visual Graphic Design Specification (`LifeOsTokens` integration point).
- `packages/shared_contracts/README.md` — Schema overview and versioned `field_key` immutability rule.
- `packages/shared_contracts/schemas/` — `log_schema_definition.schema.json`, `sync_protocol.schema.json`, `metric_rule.schema.json` (JSON Schema Draft 2020-12).
- `packages/shared_contracts/starter_log_schemas/` — `sleep.json`, `workout.json`, `appointment.json`, `life_event.json`.

### Flutter App (`apps/flutter_app/`)
- `web/` — Standalone warm-paper PWA (`manifest.json`, `index.html`, icons) + Drift 2.36.0 `sqlite3.wasm` & `drift_worker.js`.
- `lib/main.dart` — Entry point wrapping `LifeOsApp` in `ProviderScope`.
- `lib/app/` — `app.dart`, `providers.dart` (Riverpod 3.5 DB/sync/tab/theme/rollover/updater providers), `lifeos_shell.dart` (4-tab bottom bar with centered standout Quick-Add button / `NavigationRail` on wide screens), `widgets/` (`paper_card.dart`, `quick_add_sheet.dart`, `search_sheet.dart`).
- `lib/core/theme/` — `lifeos_tokens.dart` (`LifeOsTokens` `ThemeExtension`, warm paper Light/Dark palettes), `lifeos_theme.dart` (M3 theme wiring).
- `lib/core/time/` — `logical_date.dart` (DST-safe `YYYY-MM-DD`, rollover hour, UTC-offset travel math), `age_calculator.dart` (`LifeAge`, exact birth-to-date math).
- `lib/core/sync/` — `uuid_v7.dart` (monotonic RFC 9562), `hlc.dart` (`HlcTimestamp`, Kulkarni `HlcClock` with drift guard), `change_log_writer.dart`.
- `lib/core/updates/` — `app_updater.dart` (pure-Dart interface), `updater_factory*.dart` (IO vs web stub), `app_version.dart`, `release_info.dart`, `android_apk_installer.dart`, `github_release_updater.dart`.
- `lib/core/db/`
  - `app_database.dart` + `app_database.g.dart` — Drift schema v1 (16 tables, 3 DAOs, `PRAGMA foreign_keys = ON`).
  - `fts_schema.dart` — `fts_search` FTS5 virtual table, insert/update/delete triggers (with `is_private` cascade & encrypted payload guard), rebuild SQL.
  - `connection/` — Conditional export (`connection.dart`, `connection_native.dart` WAL+FK, `connection_web.dart` `WasmDatabase`, `connection_unsupported.dart`).
  - `tables/` — `atlas_tables.dart`, `journal_tables.dart`, `log_node_tables.dart`, `task_tables.dart`, `system_tables.dart`.
  - `daos/` — `search_dao.dart`, `change_log_dao.dart`, `preferences_dao.dart` (with generated `*.g.dart`).
- `lib/features/` — Phase 1.1 shell tabs: `journal/presentation/today_tab.dart`, `atlas/presentation/atlas_tab.dart`, `plan/presentation/plan_tab.dart`, `data_centre/presentation/data_tab.dart`, `settings/` (`application/app_update_controller.dart`, `presentation/settings_sheet.dart` with persisted ThemeMode, rollover hour, and Android/Web update cards).
- `android/app/src/main/` — `MainActivity.kt` (`app_updater` channel), `AndroidManifest.xml` (`REQUEST_INSTALL_PACKAGES` + `FileProvider`), `res/xml/file_paths.xml`.
- `test/` — `core/time/` (`logical_date_test.dart`, `age_calculator_test.dart`), `core/sync/` (`uuid_v7_test.dart`, `hlc_test.dart`), `core/updates/` (`app_version_test.dart`, `github_release_updater_test.dart`), `core/db/app_database_test.dart`, `core/theme/lifeos_tokens_test.dart`, `app/lifeos_shell_test.dart`.

## Upcoming Phases
- **Phase 1.2–1.6**: Atlas module, Log Node engine & Quick-Add/Widget, Sparse Journal + `@mentions`, Plan (Calendar/Tasks/Alarms/Photos), Settings & Export/Import.
- **Phase 2**: `features/data_centre/` (tables, charts, heatmaps, Saved Views), `features/timeline/` (120fps Birth-to-Future canvas).
- **Phase 3**: `apps/server/` (Hono sync + `/mcp`), `packages/mcp_core/`, `apps/mcp_local/`, `features/mcp_inbox/`, Private Vault AES-256-GCM, Desktop/Web/iOS.
