# LifeOS — Codebase Map

> Keep this map short (~60 lines) and up to date after every milestone so new chats can jump directly to the right files with minimal token overhead.

## Current Status
- **Stage**: Ready to start **Phase 1.1** (Monorepo scaffold, Drift SQLite + FTS5, `LogicalDate`/HLC utilities, `LifeOsTokens` warm paper Light/Dark shell).
- **Full Spec**: [`docs/architecture_plan.md`](architecture_plan.md)

## Existing Files
- `README.md` — Project overview and 4-phase roadmap summary.
- `docs/architecture_plan.md` — Complete settled architecture, database schema, sync/conflict design, MCP spec, UX blueprint, and verification strategy.
- `docs/CODEBASE_MAP.md` — This file.

## Planned Monorepo Layout

### Phase 1–2 (Android-Complete Flutter App + Shared Contracts)
- `packages/shared_contracts/` — Canonical JSON Schemas, sync protocol types, starter Log Node schemas (`sleep`, `workout`, `appointment`, `life_event`).
- `apps/flutter_app/lib/core/`
  - `theme/` — Decoupled `LifeOsTokens` (`ThemeExtension`) warm paper Light/Dark palettes & typography.
  - `db/` — Drift SQLite schema (`atlas_*`, `journal_days`, `log_schemas`, `log_nodes`, `tasks`, `entity_links`, `change_log`, `notification_state`, `saved_views`, `fts_search`), DAOs, migrations.
  - `time/` — `LogicalDate`, configurable day rollover, birth-to-date age math.
  - `sync/` — UUIDv7, Hybrid Logical Clock (HLC), local change-log writer (cloud worker added Phase 3).
  - `notifications/` — Android exact-alarm scheduler, `Complete`/`Snooze` background actions, boot rescheduler.
  - `photos/` — `PhotoLinkProvider` (Google Photos date search deep link + read-only Android `MediaStore` date viewer; zero binary storage).
  - `security/` — Biometric/PIN lock, `is_private` tier (client-side Vault AES-256-GCM added Phase 3).
- `apps/flutter_app/lib/features/`
  - `journal/` — Sparse-on-demand days from birth, Markdown + `@goal`/`#milestone` mentions, attached Log Nodes, "On This Day".
  - `atlas/` — Regions, Goals (manual / milestone / `log_metric` rollups), Milestones, Life Eras, reverse activity feeds.
  - `log_nodes/` — Versioned dynamic form renderer (scalars + repeatable sub-rows + Repeat Last), Schema Studio, Quick-Add FAB & Android Home Widget.
  - `plan/` — Native Calendar (Month/Week/Agenda) + To-Do (Inbox, Scheduled, Due, Recurrence, Checklists, Auto-Rollover).
  - `data_centre/` *(Phase 2)* — Per-schema tables with inline/bulk edits, charts/heatmaps/correlations, Saved Views, Export/Import.
  - `timeline/` *(Phase 2)* — 120fps pinch-to-zoom Birth-to-Future canvas synced with chronological paper ledger.
  - `settings/` — Profile/Birthdate, Day Rollover, Theme, Schema Studio, Notifications, Photo Provider, Security, Export/Import.

### Phase 3 (Cloud Sync, Dual MCP & Cross-Device)
- `apps/server/` — Single-container TypeScript (`Hono`) HLC change-log sync (`/sync/push`, `/sync/pull`, SSE) + Streamable HTTP MCP (`/mcp`).
- `packages/mcp_core/` — Shared schema-aware MCP tools (`batch_capture`, CRUD, queries), resources, tiered trust & `is_private` exclusion.
- `apps/mcp_local/` — Desktop stdio MCP CLI wrapping `@lifeos/mcp-core`.
- `apps/flutter_app/lib/features/mcp_inbox/` — MCP Audit Log, 1-tap batch Undo, staged Atlas/historical review queue.
