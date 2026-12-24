# LifeOS

A strictly personal, single-user, local-first life operating system built with **Flutter** (SQLite via Drift) and a lightweight **TypeScript (Hono)** personal sync + dual **MCP** backend. Designed for a warm, paper-like, low-contrast feel with zero media bloat and 100% open data portability.

## Documentation
- **Full Architecture & Implementation Plan**: [`docs/architecture_plan.md`](docs/architecture_plan.md)
- **Codebase Map (Quick Index)**: [`docs/CODEBASE_MAP.md`](docs/CODEBASE_MAP.md)

## Roadmap
1. **Phase 1 — Android Core MVP**: Local-first Flutter Android app (`LifeOsTokens` warm paper Light/Dark shell, Drift SQLite + FTS5, Atlas, sparse Birth-to-Future Journal with `@mentions`, versioned schema-driven Log Nodes + Quick-Add FAB & Home Widget, Tasks + Native Calendar + exact Android notifications, Google Photos & Android `MediaStore` date deep-links, Settings & JSON/CSV/Markdown export).
2. **Phase 2 — Android Data Centre & Birth-to-Future Life Timeline**: Filterable/editable per-schema tables, Saved Views, charts/heatmaps/correlations, and a 120fps pinch-to-zoom Birth-to-Future Life Timeline synced with a chronological paper ledger.
3. **Phase 3 — Personal Cloud Sync, Dual MCP, Privacy Vault & Cross-Device**: Single-container TypeScript (`Hono`) HLC change-log sync + SSE, cross-device notification dismissal, Remote Streamable HTTP + Local stdio MCP (`batch_capture`, Audit Log, 1-tap Undo, tiered review inbox), Private/Vault tier, and Desktop/Web/iOS Flutter clients.
4. **Phase 4 — Formal Visual Graphic Design Spec & External Calendar Overlay**: Drop-in visual specification pass on `LifeOsTokens` and optional read-only ICS/CalDAV/Google Calendar overlay.
