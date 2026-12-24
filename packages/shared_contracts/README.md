# LifeOS Shared Contracts

Canonical, language-agnostic JSON Schemas (Draft 2020-12) and starter Log Node definitions shared across:

- **Flutter Client** (`apps/flutter_app`, Phases 1–2)
- **Personal Sync & Remote MCP Backend** (`apps/server`, Phase 3)
- **Shared MCP Core & Local Stdio CLI** (`packages/mcp_core`, `apps/mcp_local`, Phase 3)

## Contents

- `schemas/log_schema_definition.schema.json` — Defines versioned `log_schema_versions.definition_json` structures (typed scalar fields, `repeatable_group` sub-rows, charting hints, and summary templates).
- `schemas/sync_protocol.schema.json` — Defines HLC change-log entries, `journal_append` delta blocks, `/sync/push` requests/responses, and `/sync/pull` responses.
- `schemas/metric_rule.schema.json` — Defines `atlas_goals.metric_rule_json` for automatic `log_metric` progress rollups.
- `starter_log_schemas/` — Default editable/deletable Log Node schema seeds:
  - `sleep.json`
  - `workout.json`
  - `appointment.json`
  - `life_event.json`

## Field-Key Immutability Rule

Editing a Log Node schema **must create a new immutable `log_schema_versions` row (`version + 1`)**.

- Every field carries a stable internal `key` (lowercase `snake_case`, matching `^[a-z][a-z0-9_]*$`).
- Renaming a field's display `label` **never** changes its `key`, keeping historical `log_nodes.payload_json` records, cross-version tables, and time-series charts consistent.
- Removing a field marks `deprecated: true` in the new version instead of reusing its `key` with a different type.
- Historical `log_nodes` always remain bound to the `schema_version` under which they were created.
