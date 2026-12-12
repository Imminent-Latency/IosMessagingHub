---
type: interface
implementors:
  - hub-mcp-server
consumers:
  - hubkit
  - shortcuts-intents
  - draft-confirmation
last_updated: 2026-12-12
status: active
tags:
  - doctrack/type/interface
  - doctrack/status/active
  - doctrack/audience/agent
---

# Interface: Hub MCP Tools

The boundary between this app and the hub's MCP server (a separate project on
the Proxmox host). The app's side is `HubToolNames` and `HubClient`; the names
and shapes below are **assumed** and must match the server. Settings → **Save
and Test Connection** lists any tool the server lacks.

## Contract

```mermaid
classDiagram
    class HubMCPServer {
        +ingest_message(source, body, received_at, sender?, conversation?, device?)
        +list_pending_drafts() drafts
        +resolve_draft(draft_id, decision)
        +register_device(apns_token, environment, name?)
    }
```

| Tool | Arguments | Result the app reads |
|------|-----------|----------------------|
| `ingest_message` | `source` (messages, notification, mail, other), `body`, `received_at` (ISO 8601), optional `sender`, `conversation`, `device` | ignored |
| `list_pending_drafts` | none | `{"drafts":[{"id","channel","recipient","body","created_at"}]}` as `structuredContent`, or the same JSON (or a bare array) as text |
| `resolve_draft` | `draft_id`, `decision` (`approve` or `reject`) | ignored |
| `register_device` | `apns_token` (hex), `environment` (`development` or `production`), optional `name` | ignored |

Transport: MCP Streamable HTTP at the user-configured URL, optional
`Authorization: Bearer` token, JSON or SSE responses, protocol version
`2025-06-18`.

## Implementors
- The hub MCP server (outside this repository).

## Consumers
- [[components/hubkit/hub-client|Hub Client]] (all four tools)
- [[features/shortcuts-intents|Shortcuts Intents]] (`ingest_message`, `list_pending_drafts`)
- [[features/draft-confirmation|Draft Confirmation]] (`resolve_draft`, `register_device`)

## Validation rules
- A tool result with `isError: true` surfaces as an error in the app, with the
  text content as the message.
- `Draft.id` may be a string or an integer; `body` is required.
- HTTP 401/403 means a wrong token; HTTP 404 on a call with a session id makes
  the client start a new session and retry once.
