---
feature: hubkit
type: component
files:
  - Packages/HubKit/Sources/HubKit/HubClient.swift
  - Packages/HubKit/Sources/HubKit/Models.swift
last_updated: 2026-12-12
status: active
tags:
  - doctrack/type/component
  - doctrack/status/active
  - doctrack/audience/agent
---

# Hub Client

## Responsibility
Maps the app's operations onto the hub's MCP tools and decodes their results
into Swift models.

## Internal Logic

```mermaid
flowchart LR
    F[forward] --> I[ingest_message]
    P[pendingDrafts] --> L[list_pending_drafts]
    R[resolve] --> D[resolve_draft]
    G[registerDevice] --> RD[register_device]
    S[status] --> TL[tools/list]
```

- `HubToolNames` holds the four tool names in one place; `HubStatus` reports
  which of them `tools/list` lacks (`missingTools`), shown on the Settings screen.
- `IncomingMessage.toolArguments` always sends `source`, `body` and an
  ISO 8601 `received_at`; `sender`, `conversation` and `device` only when non-empty.
- `decodeDrafts` accepts `structuredContent` or JSON in the text content, as a
  bare array or an object with a `drafts` array; empty text means no drafts.
- `Draft` decodes numeric or string `id`, and `created_at` with or without
  fractional seconds (`parseDate`).

## Key Symbols
- `HubClient` — `status`, `forward`, `pendingDrafts`, `resolve`, `registerDevice`, `decodeDrafts`.
- `HubToolNames` — `ingestMessage`, `listPendingDrafts`, `resolveDraft`, `registerDevice`, `all`.
- `HubStatus` — `availableTools`, `missingTools`.
- `IncomingMessage` — `source`, `sender`, `conversation`, `body`, `receivedAt`, `device`, `toolArguments`.
- `Draft` — `id`, `channel`, `recipient`, `body`, `createdAt`, `parseDate`.
- `DraftDecision` — `approve`, `reject`.

## Relationships
- **Parent feature**: [[features/hubkit|HubKit]]
- **Implements (client side)**: [[interfaces/hub-mcp-tools|Hub MCP Tools]]
- **Built on**: [[components/hubkit/mcp-client|MCP Client]], [[components/hubkit/json-value|JSON Value]]
- **Created by**: [[components/app-shell/hub-settings|Hub Settings]] (`HubClientProvider`)
