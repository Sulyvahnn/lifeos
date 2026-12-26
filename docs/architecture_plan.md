# LifeOS — Architecture & Implementation Plan

> [!IMPORTANT]
> This blueprint captures every architectural, data-model, UX, sync, security, and MCP decision established across our 5 design rounds. No code has been written yet. Please review this plan and confirm our shared understanding (or request any adjustments) before approving Phase 1 execution.

---

## 1. Product Charter & Settled Design Decisions

**LifeOS** is a strictly personal, single-user life operating system designed to feel as fast, quiet, and durable as a paper notebook while giving you structured quantitative tracking, long-horizon life planning, reliable reminders, and frictionless AI capture via MCP.

| Area | Settled Decision |
| :--- | :--- |
| **Audience & Ownership** | Strictly personal, single-user; zero multi-tenancy overhead; 100% open data portability (JSON, CSV, Markdown). |
| **Client Stack** | **Flutter** single codebase — complete Android experience first (Phases 1–2), expanding to Windows/macOS/Linux Desktop, Web, and iOS alongside Cloud Sync (Phase 3). |
| **Storage & Sync** | **Local-first SQLite** (`Drift`) on every device syncing via deterministic **Hybrid Logical Clock (HLC) change-log sync** to a lightweight single-container **TypeScript (`Hono`) + SQLite/Postgres** personal backend. |
| **Media Policy** | **Zero binary/media storage in LifeOS.** "Go see today's photos" uses date-filtered deep links (Google Photos search URL + read-only Android `MediaStore` date viewer), keeping the lifetime database tiny (kilobytes to a few megabytes) and sync instantaneous. |
| **Core Data Model** | **Hybrid Unified Ledger**: dedicated tables for Atlas (`Regions → Goals → Milestones` + `Life Eras`), sparse-on-demand `Daily Journals` (navigable back to birth), and `Tasks`, paired with a unified **versioned schema-driven `Log Node` engine** (supporting typed fields + repeatable sub-rows) that powers both daily logs AND future-dated Appointments — all connected via a many-to-many relation/mention graph. |
| **Time & Day Semantics** | Store both exact UTC instants (`occurred_at_utc`) and pinned local calendar dates (`logical_date`, `YYYY-MM-DD`) so traveling never shifts past memories, plus a configurable **logical day rollover hour** (e.g., 3:00 AM) for late-night journaling. |
| **MCP Architecture** | **Dual transport**: authenticated **Remote Streamable HTTP** (`/mcp`) hosted in the personal backend + **Local stdio** CLI sharing the exact same schema-aware tool & resource layer. Includes `batch_capture`, strict JSON Schema validation, **tiered trust** (direct write + 1-tap Undo for everyday capture; staged approval inbox for altering Atlas goals or historical records). |
| **Privacy & Security** | TLS 1.3 in transit, encrypted storage at rest, local biometric/PIN lock, scoped revocable MCP tokens, and an explicit **`Private / No-MCP` sensitivity tier** (hard-excluded from all MCP endpoints, with optional client-side AES-256-GCM vault encryption). |
| **UI & Visual System** | Calm, read-first 4-tab layout (`Today · Plan · Atlas · Data · [+]`) with docked bottom sub-tabs (swipeable on the dock), context-aware right-aligned Quick Add, persistent global Saved Views, full-page Settings, Android edge-to-edge system bar blending, and home-screen widget. User-facing copy uses **Logs** and **Log Types**. Built on a strict **Design Token Layer** (`LifeOsTokens`) so the future **Visual Graphic Design Specification** drops in cleanly without refactoring screens. |

---

## 2. System Architecture & Repository Layout

### High-Level Architecture

```mermaid
flowchart TD
    subgraph Clients["Flutter Clients (Android v1 to Desktop / Web / iOS)"]
        UI["Paper UI + Design Token Shell"]
        QuickAdd["Persistent Quick-Add FAB & Android Home Widget"]
        LocalNotif["Local Exact-Alarm Notification Engine"]
        PhotoLinks["Photo Deep-Link Providers (Google Photos + Android MediaStore)"]
        Drift["Local SQLite via Drift + FTS5 + Optional SQLCipher"]
        SyncClient["HLC Change-Log Sync Client + SSE Listener"]
    end

    subgraph Cloud["Personal Cloud Backend (Single Docker Container)"]
        Hono["Hono TypeScript API"]
        SyncServer["/sync/push, /sync/pull & /sync/stream (SSE)"]
        RemoteMCP["Streamable HTTP MCP Server (/mcp)"]
        ServerDB["SQLite (WAL) or Postgres + Change-Log & Audit Store"]
    end

    subgraph AI["AI Harnesses (Claude, Antigravity, Cursor, Mobile AI)"]
        RemoteAI["Remote / Cloud / Mobile AI Clients"]
        LocalAI["Desktop AI Clients (stdio)"]
        LocalMCP["@lifeos/mcp-local (stdio wrapper / local DB bridge)"]
    end

    UI --> Drift
    QuickAdd --> Drift
    LocalNotif --> Drift
    UI --> PhotoLinks
    Drift <--> SyncClient
    SyncClient <-->|"HTTPS JSON Delta + SSE"| SyncServer
    SyncServer --> ServerDB
    Hono --> SyncServer
    Hono --> RemoteMCP
    RemoteMCP --> ServerDB
    RemoteAI -->|"Streamable HTTP + Bearer Token"| RemoteMCP
    LocalAI -->|"stdio"| LocalMCP
    LocalMCP <-->|"Local Synced DB or Cloud Proxy"| SyncServer
```

### Monorepo Structure

```text
lifeos/
├── apps/
│   ├── flutter_app/                # Cross-platform Flutter client (Android-first)
│   │   ├── lib/
│   │   │   ├── core/
│   │   │   │   ├── theme/          # Decoupled Design Token layer (LifeOsTokens)
│   │   │   │   ├── db/             # Drift tables, migrations, DAOs, FTS5
│   │   │   │   ├── sync/           # HLC generator, change-log tracker, sync worker
│   │   │   │   ├── time/           # LogicalDate, day-rollover, age calculator
│   │   │   │   ├── security/       # Biometric lock, optional Private Vault AES-GCM
│   │   │   │   ├── notifications/  # Exact alarms, snooze/complete actions, boot sync
│   │   │   │   └── photos/         # PhotoLinkProvider (Google Photos, MediaStore)
│   │   │   ├── features/
│   │   │   │   ├── journal/        # Sparse Birth-to-Present Journal + @mentions
│   │   │   │   ├── atlas/          # Regions, Goals, Milestones, Eras, Rollups
│   │   │   │   ├── log_nodes/      # Dynamic schema renderer, Schema Studio, Quick-Add
│   │   │   │   ├── plan/           # Native Calendar + Clean To-Do + Rollover
│   │   │   │   ├── data_centre/    # Tables, Charts, Saved Views, Export/Import
│   │   │   │   ├── timeline/       # 120fps Zoomable Birth-to-Future Life Timeline
│   │   │   │   ├── mcp_inbox/      # MCP Audit Log, 1-Tap Undo, Staged Proposals
│   │   │   │   └── settings/       # Profile, Schemas, Notifications, Sync, Backups
│   │   └── android/                # Home-screen Quick-Add widget, BootReceiver, MediaStore channel
│   ├── server/                     # Single-container TypeScript (Hono) sync + Remote MCP server
│   └── mcp_local/                  # Local stdio MCP binary sharing @lifeos/mcp-core
├── packages/
│   ├── shared_contracts/           # Canonical JSON Schemas, sync protocol types, starter Log Schemas
│   └── mcp_core/                   # Shared MCP tools, resources, validation, tiered-trust logic
└── docs/
    ├── architecture.md
    └── visual_design_spec.md       # Placeholder for future Visual Graphic Design Specification
```

---

## 3. Core Information Architecture & Database Schema

Every table uses **UUIDv7** primary keys (time-ordered, collision-free offline), **soft-delete tombstones** (`deleted_at_utc`), **HLC timestamps** (`updated_hlc`), and an audit **`source`** tag (`flutter-android`, `flutter-desktop`, `mcp-remote`, `mcp-local`).

### Entity Relationship Overview

```mermaid
erDiagram
    ATLAS_REGIONS ||--o{ ATLAS_GOALS : contains
    ATLAS_GOALS ||--o{ ATLAS_MILESTONES : breaks_into
    ATLAS_REGIONS ||--o{ ATLAS_ERAS : optional_theme
    LOG_SCHEMAS ||--o{ LOG_NODES : validates
    JOURNAL_DAYS ||--o{ JOURNAL_CONFLICTS : protects_prose
    JOURNAL_DAYS }o--o{ ENTITY_LINKS : tags_via
    LOG_NODES }o--o{ ENTITY_LINKS : links_via
    TASKS }o--o{ ENTITY_LINKS : links_via
    ATLAS_GOALS }o--o{ ENTITY_LINKS : backlinks
    ATLAS_MILESTONES }o--o{ ENTITY_LINKS : backlinks
    ATLAS_REGIONS }o--o{ ENTITY_LINKS : backlinks
    TASKS ||--o{ NOTIFICATION_STATE : schedules
    LOG_NODES ||--o{ NOTIFICATION_STATE : schedules
```

### Detailed Table Definitions (Drift SQLite & Server Mirror)

#### A. Atlas (Life Planning & Eras)
* **`atlas_regions`**: `id`, `name`, `description`, `icon_key`, `accent_token` (optional muted tint), `sort_order`, `archived_at_utc`, `updated_hlc`, `deleted_at_utc`.
* **`atlas_eras`** *(Life Chapters for the Timeline)*: `id`, `title`, `subtitle`, `start_date` (`YYYY-MM-DD`), `end_date` (nullable = ongoing), `region_id` (nullable), `notes_md`, `updated_hlc`, `deleted_at_utc`.
* **`atlas_goals`**:
  * `id`, `region_id`, `title`, `description_md`
  * `status`: `'active' | 'paused' | 'achieved' | 'abandoned'`
  * `target_date` (`YYYY-MM-DD`, nullable), `achieved_at_utc` (nullable)
  * `progress_mode`: `'manual' | 'milestones' | 'log_metric'`
  * `manual_progress_pct`: `REAL` (`0.0` to `100.0`)
  * `metric_rule_json`: JSON config for auto-aggregation (e.g., `{ "schemaId": "...", "fieldKey": "distance_km", "aggregation": "sum", "targetValue": 500, "windowStart": "2026-01-01", "onlyLinked": false }`)
  * `is_private`: `INTEGER` (`0 | 1`)
* **`atlas_milestones`**: `id`, `goal_id`, `title`, `description`, `target_date` (`YYYY-MM-DD`), `completed_at_utc` (nullable), `sort_order`, `updated_hlc`, `deleted_at_utc`.

#### B. Sparse-on-Demand Daily Journal (Birth to Future)
* **`journal_days`**:
  * `logical_date` (`TEXT PRIMARY KEY`, `YYYY-MM-DD`) — **rows are only created when you write prose, pin a reflection, or attach metadata.** Navigating to your 10th birthday or next Tuesday renders a live virtual day view showing exact age (`Age 10y 0m 0d`) and any historical milestones/logs without bloating the DB with 15,000+ empty rows.
  * `body_md` (`TEXT`, Markdown supporting inline structured links like `@[Run a Marathon](goal:<uuid>)` and `#[First 10K](milestone:<uuid>)`)
  * `is_private` (`INTEGER`), `encrypted_payload` (nullable ciphertext when client-side Vault encryption is toggled on)
  * `word_count`, `created_at_utc`, `updated_at_utc`, `updated_hlc`
* **`journal_conflicts`**: `id`, `logical_date`, `conflicting_body_md`, `source_device`, `source_hlc`, `resolved_at_utc` — guarantees offline concurrent prose edits are never silently lost.

#### C. Versioned Schema-Driven Log Node Engine (Logs + Future Appointments)
* **`log_schemas`**:
  * `id`, `slug` (unique, e.g., `sleep`, `workout`, `appointment`, `life_event`), `name`, `icon_key`
  * `node_kind`: `'log' | 'appointment'`
  * `current_version`: `INTEGER`
  * `pinned_quick_add`: `INTEGER` (`0 | 1`), `quick_add_order`: `INTEGER`
  * `prefill_last_values`: `INTEGER` (`0 | 1`, e.g., pre-fill last Workout's exercises/weights as ghost hints)
  * `archived_at_utc`
* **`log_schema_versions`**:
  * `schema_id`, `version` (`PRIMARY KEY (schema_id, version)`)
  * `definition_json`: Structured field specification supporting:
    * **Scalar fields**: `number`, `unit_number` (value + unit), `text`, `long_text`, `boolean`, `rating` (min/max scale), `select`, `multi_select`, `duration_min`, `time_of_day`, `date`
    * **Repeatable sub-rows (`repeatable_group`)**: e.g., a `Workout` schema contains a repeatable `exercises` group with sub-fields `[exercise_name (select/text with autocomplete), sets (int), reps (int), weight (unit_number), rpe (rating)]`
    * **Charting hints**: `defaultChartMetric`, `aggregation` (`sum | avg | latest | count`), `displaySummaryTemplate` (e.g., `"{{duration_hrs}}h · Quality {{quality}}/5"`)
  * *Why versioned?* Editing a schema creates `version + 1`. Historical `log_nodes` retain `schema_version`, ensuring old entries never break, remain editable, and map cleanly across charts by stable `field_key`.
* **`log_nodes`**:
  * `id`, `schema_id`, `schema_version`
  * `node_kind`: `'log' | 'appointment'`
  * `logical_date` (`YYYY-MM-DD`, indexed), `occurred_at_utc` (`INTEGER` epoch ms, indexed), `end_at_utc` (nullable, for duration/appointments), `is_all_day` (`0 | 1`), `timezone_offset_min`
  * `status`: `'logged' | 'scheduled' | 'completed' | 'canceled'`
  * `title` (optional short label, primarily for Appointments/Events)
  * `payload_json` (validated against `log_schema_versions.definition_json`)
  * `notes_md` (optional reflection/context)
  * `reminder_offsets_json` (e.g., `[-15, -60, -1440]` minutes before `occurred_at_utc` for future Appointments)
  * `is_private`, `encrypted_payload`, `source`, `created_at_utc`, `updated_hlc`, `deleted_at_utc`

> [!TIP]
> **How "Appointments as Future Logs" Works Seamlessly:**
> Creating an appointment for next Thursday inserts a `log_nodes` row with `node_kind = 'appointment'`, `status = 'scheduled'`, `logical_date = '2026-12-31'`, and `reminder_offsets_json = [-15, -60]`. It immediately renders on the Calendar and future Life Timeline, schedules exact Android notifications, and automatically appears in Thursday's Daily Journal header when Thursday arrives — where you can mark it `completed` and add post-appointment reflection notes in place.

#### D. Clean To-Do / Tasks (3 Distinct Types, Schema v2)
* **`tasks`**:
  * `id`, `title`, `notes_md`
  * `task_kind`: `'anytime' | 'dated' | 'maintenance'`
    * **`anytime`**: Non-dated tasks that can be done whenever (no overdue state, hidden from Calendar).
    * **`dated`**: Standard tasks with a single date (`scheduled_date`, optional `due_time_utc`, reminder, and RFC-5545 recurrence); become Due/Overdue once the date arrives or passes.
    * **`maintenance`**: Recurring day-timer tasks counted since `last_completed_date` (`maintenance_interval_days`, optional `maintenance_lead_days` override). Without an override, `10% × cycle` snaps geometrically to `{1, 2, 7, 30}` days (`1–14d → 1d`, `15–37d → 2d`, `38–144d → 1w`, `145+d → 1m`) to decide when the task enters **To-Do Soon**; past the cycle (`daysSince > interval`) it moves into **Maintenance Overdue**. Completing spawns a fresh active row reset to today (preserving history & supporting Undo).
  * `status`: `'inbox' | 'todo' | 'done' | 'canceled'`
  * `scheduled_date` (`YYYY-MM-DD`, nullable — primary single date for `dated` tasks; legacy `due_date` and `original_scheduled_date` retained for sync compatibility), `due_time_utc` (nullable)
  * `maintenance_interval_days` (nullable int), `maintenance_lead_days` (nullable int override), `last_completed_date` (`YYYY-MM-DD`, nullable)
  * `priority`: `0` (none) | `1` (low) | `2` (medium) | `3` (high)
  * `checklist_json`: lightweight optional subtasks `[{ "id", "text", "done" }]`
  * `recurrence_rrule`: RFC-5545 subset for `dated` tasks (e.g., `FREQ=DAILY`, `FREQ=WEEKLY;BYDAY=MO,WE,FR`, `FREQ=MONTHLY;BYMONTHDAY=1`) — completing spawns the next occurrence deterministically.
  * `auto_rollover`: `INTEGER` (retained on table for compatibility).
  * `reminder_at_utc`, `completed_at_utc`, `is_private`, `source`, `updated_hlc`, `deleted_at_utc`.

#### E. Universal Relation Graph, Sync Log, MCP Staging & Notifications
* **`entity_links`**: `id`, `source_type` (`journal_day | log_node | task`), `source_id`, `target_type` (`region | goal | milestone | era`), `target_id`, `link_kind` (`manual | inline_mention | progress_tag`), `created_at_utc`, `updated_hlc`, `deleted_at_utc`.
  * Saving `journal_days.body_md` parses inline mentions and syncs `link_kind = 'inline_mention'` rows automatically, powering every Goal/Milestone's live reverse activity feed.
* **`change_log`**: `seq` (monotonic server/local sequence), `change_id` (UUIDv7), `batch_id` (groups atomic operations, e.g., one MCP `batch_capture`), `entity_type`, `entity_id`, `op` (`upsert | delete`), `field_deltas_json`, `previous_snapshot_json` (enables 1-tap Undo), `hlc`, `device_id`, `source`, `synced_at_utc`.
* **`mcp_staged_proposals`**: `id`, `batch_id`, `action_type`, `entity_type`, `entity_id`, `proposed_payload_json`, `diff_summary`, `ai_rationale`, `status` (`pending | approved | rejected`), `created_at_utc`, `resolved_at_utc`.
* **`notification_state`**: `id`, `entity_type`, `entity_id`, `occurrence_key`, `fire_at_utc`, `status` (`scheduled | fired | snoozed | dismissed | completed`), `snoozed_until_utc`, `updated_hlc`.
* **`saved_views`**: `id`, `name`, `view_kind` (`table | chart | timeline`), `config_json`, `sort_order`, `updated_hlc`, `deleted_at_utc`.
* **`fts_search`** (SQLite `FTS5` virtual table): Indexes `journal_days.body_md`, `log_nodes.title/notes_md/payload_json`, `tasks.title/notes_md`, `atlas_goals.title/description_md`, `atlas_milestones.title` — strictly populated on-device and server-side with `is_private` filtering on MCP queries.

---

## 4. Sync Engine, Conflict Resolution & Security Model

### Offline-First HLC Change-Log Sync

```mermaid
sequenceDiagram
    participant Phone as Flutter Android
    participant Server as Hono Personal Cloud
    participant AI as Remote MCP Harness
    participant Desktop as Flutter Desktop

    Phone->>Phone: User edits Task + logs Workout offline (Drift SQLite)
    Phone->>Phone: Appends field-level deltas + HLC to local change_log
    AI->>Server: MCP batch_capture (Sleep log + Journal snippet)
    Server->>Server: Validates schema, writes server DB + change_log (seq=105)
    Server-->>Desktop: SSE event (seq=105) triggers pull & live UI update
    Note over Phone: Phone regains connectivity
    Phone->>Server: POST /sync/push (local unsynced deltas)
    Server->>Server: Applies field-level LWW (HLC) & prose append check
    Server-->>Phone: Ack + cursor (seq=107)
    Phone->>Server: GET /sync/pull?since=104
    Server-->>Phone: Deltas 105..107 (including AI Sleep log & Journal snippet)
    Phone->>Phone: Merges into Drift SQLite, UI & Notifications update
```

### Conflict Resolution Rules
1. **Structured Fields (`atlas_*`, `tasks`, `log_nodes`, `log_schemas`, `notification_state`)**: **Field-level Last-Write-Wins (LWW)** keyed by `(entity_id, field_name, hlc)`. Changing a task's title on Desktop while marking it Done on Android merges both changes cleanly without overwriting either.
2. **Journal Prose (`journal_days.body_md`)**:
   * **MCP Appends** (`journal_append`) carry a structured append block (`append_delta`) rather than full-body replacement, cleanly appending with an optional subtle separator even if you were typing offline on Android.
   * **Concurrent Full-Body Offline Edits**: If two devices modify the same day's prose independently before syncing, the higher HLC becomes current and the other version is preserved in `journal_conflicts`, displaying a subtle paper-toned banner at the top of that Journal day ("2 offline edits — Compare & Merge") so **zero words are ever silently lost**.
3. **Cross-Device Notification Dismissal**: Completing or dismissing an alert updates `notification_state` (`status = 'dismissed' | 'completed'`), pushing immediately to `/sync/push` and broadcasting via SSE (plus optional silent push wake-up on Android) so all other devices cancel that pending/active notification automatically.

### Privacy & Security Architecture
* **Transport & Storage**: HTTPS (TLS 1.3) everywhere; server database on encrypted volume; optional SQLCipher encryption for local device SQLite; local OS Biometric / PIN app lock with configurable timeout.
* **Authentication**:
  * Device sync uses long-lived device refresh tokens + short-lived JWT access tokens bound per registered device (revocable individually in Settings).
  * MCP clients authenticate via **scoped revocable Bearer tokens** (or OAuth 2.1 for hosted MCP clients), with granular scopes (`read`, `capture`, `propose_atlas`).
* **The `Private / No-MCP` Sensitivity Tier**:
  1. **Policy Enforcement (Default)**: Marking any Journal day, Log Node, or Task as `is_private = true` enforces a hard repository-level `WHERE is_private = 0` filter across *every* MCP tool, resource, and search index.
  2. **Optional Client-Side Vault Encryption**: Users can enable a Vault Passphrase (`Argon2id` → device keystore) in Settings; when enabled, `is_private = true` records encrypt `body_md` / `payload_json` with `AES-256-GCM` *before* leaving the device, so even the personal cloud server holds only ciphertext for private entries.

---

## 5. MCP Server Specification (Remote Streamable HTTP + Local Stdio)

Both transports share `@lifeos/mcp-core` so behavior, schema validation, and audit logging are 100% identical whether invoked from a cloud AI harness or local desktop CLI.

### MCP Resources (Dynamic Self-Describing Context)
| Resource URI | Purpose |
| :--- | :--- |
| `lifeos://schemas/log-nodes` | Live list of all active custom Log Node schemas with exact JSON Schema definitions, field units, allowed enum values, repeatable sub-row structures, and examples. |
| `lifeos://atlas/active` | Active Regions, active Goals (with current progress), open Milestones, and current Life Era — lets the AI resolve `@mentions` and links accurately by ID. |
| `lifeos://today/context` | Today's `logical_date`, current time & rollover setting, non-private Journal preview, today's/overdue Tasks, next 7 days of Appointments, and recent 7-day Log Node summary. |
| `lifeos://preferences/summary` | Non-sensitive formatting preferences (units, favorite schemas, active tags). |

### MCP Tools & Tiered Trust Boundaries

| Tool | Trust Tier | Behavior |
| :--- | :--- | :--- |
| **`batch_capture`** | Direct Write (Audit + 1-Tap Undo) | Atomic multi-item ingestion for natural-language dumps (e.g., *"3x8 bench 185lb, slept 6.5h, dentist Tue 2pm, add milk to todo"*). Validates every item against live schemas; returns created IDs, linked Atlas entities, and a single `batch_id` for 1-tap rollback. |
| **`log_node_create` / `log_node_update`** | Direct Write (recent < 24h) / Staged (historical) | Creates or updates a typed Log Node against its active schema; returns strict field-level validation errors if mismatched so the AI self-corrects cleanly. |
| **`appointment_create`** | Direct Write (Audit + Undo) | Ergonomic wrapper creating a future-dated `log_node` (`node_kind='appointment'`) with start/end time, reminder lead times, and Atlas links. |
| **`journal_append`** | Direct Write (Audit + Undo) | Safely appends a formatted note/reflection to a day's Journal (default: today's `logical_date`) and auto-links referenced Atlas Goals/Milestones. Never overwrites existing prose. |
| **`task_create` / `task_complete` / `task_reschedule`** | Direct Write (Audit + Undo) | Full task capture, completion (advancing recurrence rules), and rescheduling. |
| **`atlas_propose_change`** | **Staged Review Required** | Proposes creating/modifying/archiving Regions, Goals, Milestones, or Eras. Lands in the app's **MCP Inbox** for 1-tap Approve/Reject. |
| **`historical_edit_propose`** | **Staged Review Required** | Proposes modifying/deleting entries older than 24 hours or rewriting existing Journal prose. Lands in **MCP Inbox** with a clean side-by-side diff. |
| **`query_log_nodes`** | Read-Only (Excludes `is_private`) | Structured query by schema, date range, field predicates, Atlas links, and metric aggregations (`sum`, `avg`, `min`, `max`, `count`, `group_by` day/week/month). |
| **`get_journal_range` / `search_lifeos` / `get_goal_progress`** | Read-Only (Excludes `is_private`) | Retrieves date-bounded journals, FTS5 full-text search results, and computed Goal progress + linked evidence. |

---

## 6. UX Architecture, Core Flows & Decoupled Design Tokens

### Navigation & Chrome
* **Terminology**: User-facing UI consistently uses **Logs** and **Log Types** (underlying Drift tables `journal_days`, `tasks`, `log_nodes`, `log_schemas` stay separated to preserve Obsidian-compatible per-day Markdown, recurrence/rollover, and versioned schemas).
* **Unified Edge-to-Edge Bottom Dock** (`< 720px`, adapting to a slim left `NavigationRail` + docked sub-tab strip on wide screens):
  * Renders continuously behind the native Android system navigation bar (gesture pill / 3-button row) via `WindowCompat.setDecorFitsSystemWindows(window, false)`, `SystemUiMode.edgeToEdge`, and transparent adaptive system bars.
  * **Main row order**: **`Today` · `Plan` · `Atlas` · `Data` · `[+]`** (right-aligned context-aware Quick Add button).
  * **Docked sub-tab strip** directly above the main row for tabs with sub-views (omitted on `Today`). Swiping horizontally on the bottom dock steps through the ordered views while leaving body horizontal swipes free for `Today` day-stepping, `Atlas → Timeline` pan/zoom, and `Data → Logs` wide table scrolling.
* **4 Primary Spaces**:
  1. **`Today`**: Calm two-part daily page — compact `< Date >` stepper header (tap to jump, body horizontal swipe steps days when not typing, subtle Name · Age · Chapter subtitle), Markdown journal editor front-and-center, and **one unified chronological list** of only that day's appointments, dated tasks, milestones, logs, and completed anytime/maintenance tasks — plus a discreet collapsed-by-default **Maintenance** card when any timer is Overdue or Soon and optional collapsible *"On This Day"* echo.
  2. **`Plan`** (`Calendar · Tasks`): Month / Week / Agenda Calendar (appointments, milestones, dated tasks, photo links) and Tasks (`To-Do` with **Due & Overdue / Maintenance Overdue / To-Do Soon**, `Upcoming`, `Anytime` with inline capture, `Maintenance` timers with progress bars, and `By Goal`; `Show completed` tucked into top-bar `Filter`).
  3. **`Atlas`** (`Goals · Chapters · Timeline`): Long-horizon read-first space combining **Regions & Goals** (management/add controls revealed via top-bar `Edit` toggle; status & archived filter in top-bar `Filter`), **Life Chapters**, and the 120fps pinch-to-zoom Birth-to-Future **Life Timeline** (layers/search/Log Type filter in top-bar `Filter`).
  4. **`Data`** (`Logs · Charts · Types`): Unified records and insights workspace hosting **Logs** (filterable/sortable per-type tables with inline & bulk edits and `Filter` sheet w/ CSV copy), **Charts** (line, bar, 16-week heatmap, dual-series correlation), and **Types** (read-first Log Type manager with top-bar `Edit` mode for pins, reorder, versioning, archive/delete, and starter restoration).
* **Slim Per-View Top Ribbon**: Shows the current view title (no generic `"LifeOS"` header) with right-aligned actions: contextual action (`Photos` on `Today`, `Filter` with active dot badge where applicable, `Edit` toggle on `Atlas` / `Types`), persistent global **Saved Views** (`Logs`, `Charts`, `Timeline` presets + contextual *Save current*), **Search** (FTS5), and full-page categorized **Settings**. (The MCP Activity icon stays hidden until Phase 3.4 ships real MCP data.)
* **Context-Aware Quick Add (`+`)**: Anchored on the far right of the bottom dock; promotes creation actions tailored to the active view at the top (pre-filling active dates or Log Types) above pinned Logs, `Task`, and `Journal Snippet` — paired with the **Android Home-Screen Widget** (`lifeos://quick-add`).

### Photo Deep-Link Architecture (Zero Media Storage)
Defined behind a clean `PhotoLinkProvider` interface in `lib/core/photos/`:
1. **Google Photos Provider**: Opens `https://photos.google.com/search/<formatted-date>` (configurable date template in Settings, default ISO `YYYY-MM-DD`, launching seamlessly into the Google Photos Android app via App Links or web browser on Desktop).
2. **Local Android Device Gallery (`MediaStore`) Provider**: Because Android has no universal OS intent to "open default gallery filtered to date X" across Pixel/Samsung/OnePlus, a lightweight read-only Android `MethodChannel` queries `MediaStore.Images.Media` where `DATE_TAKEN` falls within that `logical_date`'s local midnight-to-midnight window and opens a transient zero-storage grid/system viewer (`ACTION_VIEW`) — **zero bytes are ever copied, cached persistently, or synced into LifeOS**.
3. **Future Providers**: Interface trivially supports adding Immich, Ente, or Apple Photos in Settings later.

### Decoupled Design Token Layer (Ready for Future Visual Graphic Design Spec)
To honor your paper-like, warm, low-contrast aesthetic right from v1 while ensuring the future **Visual Graphic Design Specification** drops in cleanly with zero screen rewrites:
* All widgets strictly consume `Theme.of(context).extension<LifeOsTokens>()!` — **zero hardcoded `Color(...)`, `TextStyle(...)`, or magic spacing literals in feature screens.**
* **Initial Placeholder Paper Palette** (following OS Light/Dark mode):
  * *Light ("Warm Rag Paper")*: Canvas `#F7F4EE`, Elevated Surface `#EFECE4`, Hairline `#E2DDD2`, Primary Ink `#2A2723`, Secondary Ink `#6E685F`, Rare Accent `#B35C3E` (muted terracotta — reserved strictly for active FAB, overdue/pending indicator, and milestone completion).
  * *Dark ("Warm Charcoal Paper")*: Canvas `#1A1816`, Elevated Surface `#23201D`, Hairline `#332F2A`, Primary Ink `#E8E3DA`, Secondary Ink `#9A9389`, Rare Accent `#CC7A5C`.
* **Performance Budget**: 60/120fps scrolling via `ListView.builder` / `SliverList`, Drift reactive streams scoped tightly to leaf widgets, custom `CustomPainter` for the Birth-to-Future Timeline and Heatmaps, and zero heavy animations or blur overlays.

---

## 7. Thoughtful Additions Included (Easy to Toggle in Settings)

Since you invited suggestions, here are 4 high-leverage, zero-bloat touches woven cleanly into the architecture:
1. **"Repeat Last" Ghost Prefill for Log Nodes**: Starting a `Workout` (or any opted-in schema) subtly pre-fills your previous session's exercises/weights as editable defaults so logging takes seconds instead of retyping exercise names.
2. **"On This Day" Memory Echo**: A quiet, collapsible footer card on Today's Journal showing highlights you wrote or logged 1, 2, 5, or 10 years ago — making the "starting from birth" archive feel deeply alive.
3. **Starter Log Node Templates (100% Editable/Deletable)**: First-run seeds 4 clean schemas (`Sleep`, `Workout`, `Appointment`, `Life Event`) so you can start logging immediately while testing the Schema Studio.
4. **Gentle Atlas Drift Indicator**: In Atlas, active Goals with zero linked journal mentions, log nodes, or completed tasks in 14+ days get a quiet low-contrast indicator ("Untouched 16d") — actionable accountability without noisy streaks or guilt.

---

## 8. Key Technical Risks & Mitigations

> [!WARNING]
> **Critical Edge Cases Addressed Upfront in the Architecture**
> 1. **Android Notification Reliability (Doze Mode & Reboots)**: Standard alarms get throttled in Android Doze. *Mitigation*: Use `flutter_local_notifications` with `AndroidScheduleMode.exactAllowWhileIdle`, request `SCHEDULE_EXACT_ALARM` with clear UX guidance, register a `BOOT_COMPLETED` / `TIMEZONE_CHANGED` rescheduler, and implement notification action buttons (`Complete`, `Snooze 15m`, `Snooze 1h`) via a headless Dart background isolate.
> 2. **Schema Evolution vs. Historical Analytics**: Changing a custom Log Node field later can break old entries or charts. *Mitigation*: Immutable `log_schema_versions` snapshots keyed by stable internal `field_key` (renaming a field's display label never changes its `field_key`), plus graceful fallback rendering for deprecated fields.
> 3. **Cross-Timezone Travel & Late-Night Journaling**: Pure UTC timestamps shift a 11:30 PM entry to the next day when you fly east. *Mitigation*: Pin `logical_date` (`YYYY-MM-DD`) at creation time using local timezone + configurable `day_rollover_hour` (e.g., 3:00 AM), while keeping `occurred_at_utc` for exact chronological ordering and notifications.
> 4. **Flutter SQLite Portability (Android → Desktop → Web)**: *Mitigation*: Drift's cross-platform executor layer uses `NativeDatabase` on Android/iOS/Windows/macOS/Linux and `WasmDatabase` (`sqlite3.wasm`) on Web with 100% shared Dart schema and query code.

---

## 9. Phased Implementation Roadmap

### Phase 1 — Vertical Local-First Flutter Android MVP
* **1.1 Workspace & Foundations**: Initialize monorepo (`apps/flutter_app`, `packages/shared_contracts`), configure Drift SQLite schema + FTS5 + migrations, HLC clock utility, `LogicalDate` + age engine, and the decoupled `LifeOsTokens` warm paper Light/Dark theme shell.
* **1.2 Atlas Module**: Regions, Goals (manual / milestone / log-metric progress engine), Milestones, Life Chapters/Eras, and Goal detail reverse activity timeline.
* **1.3 Log Node Engine & Quick-Add**: Versioned schema registry, dynamic form renderer (scalar fields + repeatable sub-rows + "Repeat Last" prefill), starter templates (`Sleep`, `Workout`, `Appointment`, `Life Event`), Schema Studio in Settings, persistent Quick-Add FAB, and Android Home-Screen Widget.
* **1.4 Sparse Journal (Birth to Future)**: Virtual day navigation back to birth with age readout, Markdown editor with `@goal`/`#milestone` inline autocomplete + automatic `entity_links` syncing, attached Log Node cards, and "On This Day" echo.
* **1.5 Plan Module (Tasks, Calendar, Notifications, Photo Deep-Links)**: Clean To-Do system (Inbox, Scheduled, Due, Recurrence, Checklists, Auto-Rollover), Native Month/Week/Agenda Calendar (Appointments + Tasks + Milestones), Android Exact-Alarm Notification Engine with shade `Complete`/`Snooze` & daily rhythm nudges, and Google Photos + Android `MediaStore` read-only date viewer.
* **1.6 Settings & Data Portability**: Profile/Birthdate, Day Rollover Hour, Theme Mode, Biometric/PIN lock, and full JSON / CSV / Markdown Archive export & JSON import.

### Phase 2 — Data Centre & Birth-to-Future Life Timeline (Complete Android Experience)
* **2.1 Data Centre Tables & Bulk Tools**: Per-schema filterable/sortable table view with inline cell edits, bulk actions, and reusable Saved Views.
* **2.2 Visual Analytics & Correlations**: Line, bar, calendar heatmap, and dual-series correlation charts built dynamically from any numeric/rating/duration Log Node fields.
* **2.3 Dual-View Birth-to-Future Life Timeline**: Custom 120fps pinch-to-zoom canvas (`Decades → Years → Months → Weeks`) showing Life Chapters, Milestone markers, future Appointments, and Log Node density synced with a filterable vertical paper-ledger feed.

### Phase 3 — Personal Cloud Sync, Dual MCP, Privacy Vault & Cross-Device Rollout
* **3.1 Unified TypeScript Backend (`apps/server`)**: Hono API + SQLite (WAL) / Postgres mirror + `/sync/push`, `/sync/pull`, `/sync/stream` (SSE) + single Dockerfile ready for Fly.io / Cloud Run / personal VPS.
* **3.2 Flutter Sync Worker & Conflict UX**: Background & reactive HLC delta sync, field-level LWW merge, non-destructive `journal_conflicts` comparison UI, and cross-device notification dismissal sync.
* **3.3 Dual MCP Server (`packages/mcp_core`, `/mcp`, `apps/mcp_local`)**: Remote Streamable HTTP MCP + Local stdio CLI, live schema & Atlas resources, `batch_capture` + CRUD/query tools, scoped revocable token management.
* **3.4 MCP Audit Log, 1-Tap Undo & Staged Inbox**: In-app `MCP Inbox` showing recent AI writes (with 1-tap batch rollback via `change_log.previous_snapshot_json`) and pending tiered-trust proposals (`atlas_propose_change`, `historical_edit_propose`).
* **3.5 Private / Vault Tier**: Hard MCP exclusion for `is_private = true` records + optional client-side `Argon2id` + `AES-256-GCM` encryption before sync.
* **3.6 Multi-Platform Clients**: Adaptive navigation rail & keyboard shortcuts / command palette (`Cmd/Ctrl+K`) for **Windows, macOS, Linux Desktop, Web (`sqlite3.wasm`), and iOS**.

### Phase 4 — Formal Visual Graphic Design Spec & External Integrations
* **4.1 Visual Graphic Design Specification**: Author dedicated typography, spacing, paper texture/surface, iconography, and micro-motion specification document and drop it straight into `LifeOsTokens` + core component primitives.
* **4.2 Optional Read-Only External Calendar Overlay**: ICS / CalDAV / Google Calendar read-only feed overlay inside the `Plan` Calendar without polluting local sync state.

---

## 10. Verification Strategy

### Automated Testing
* **Flutter / Dart (`flutter test`)**:
  * Unit tests for `LogicalDate` & day-rollover edge cases (DST transitions, cross-timezone travel, leap-year birthdates, exact age math).
  * Drift in-memory SQLite tests for schema migrations, FTS5 search, `@mention` → `entity_links` reconciliation, recurrence RRULE generation, task auto-rollover, and Goal `log_metric` rollup math.
  * Sync engine deterministic fuzz tests verifying field-level LWW convergence across arbitrary offline edit orderings and non-destructive `journal_conflicts` creation.
  * Widget tests for dynamic Log Node form rendering (including repeatable Workout sub-rows) and theme token switching (Light/Dark).
* **TypeScript Backend & MCP (`pnpm test`)**:
  * Contract tests for every MCP tool & resource against real custom Log Node schemas (including malformed input recovery and atomic `batch_capture` rollback).
  * **Security invariant test suite**: Asserts that `is_private = true` journals, logs, and tasks can *never* leak through any MCP tool, resource, aggregation, or FTS search endpoint.
  * End-to-end sync tests simulating 2 devices + 1 remote MCP harness concurrently mutating, disconnecting, reconnecting, and dismissing notifications.

### Manual Verification (Per Phase)
* **Phase 1 (Android Core MVP)**: Cold-start latency (<500ms to interactive Today page), airplane-mode logging/editing/rollover, Doze-mode exact alarm delivery & notification-shade Complete/Snooze, phone reboot alarm persistence, home-screen widget 2-tap Workout logging, Google Photos & Local MediaStore date opening, and clean JSON/Markdown export inspection.
* **Phase 2 (Android Data Centre & Timeline)**: Stress-test Birth-to-Future Timeline, charts, and Data Centre tables on Android with 10,000+ synthetic Log Nodes across 30+ simulated years to guarantee steady 60/120fps scrolling and sub-50ms filtering, validating full end-to-end phone usability before expanding to other platforms.
* **Phase 3 (Sync, AI Harness & Multi-Device)**: Connect Claude/Antigravity/Cursor to `/mcp` and `mcp-local`, speak a multi-item natural language update via `batch_capture`, verify live appearance on Android and Desktop/Web within 2s, test 1-tap Undo, test staged Atlas proposal approval, and verify cross-device notification dismissal.
