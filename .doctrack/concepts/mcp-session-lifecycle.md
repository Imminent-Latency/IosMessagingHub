---
type: concept
related_features:
  - hubkit
  - app-shell
  - shortcuts-intents
last_updated: 2026-12-12
status: active
tags:
  - doctrack/type/concept
  - doctrack/status/active
  - doctrack/audience/agent
---

# MCP Session Lifecycle

## What it is
Every call to the hub happens inside an MCP session: an `initialize` request,
a `notifications/initialized` notification, then tool calls carrying the
server's `Mcp-Session-Id`. The handshake costs two round trips over Tailscale,
so the app keeps one session alive per configuration and recovers when the
server forgets it.

## Where it appears

```mermaid
graph LR
    C[MCP Session Lifecycle] --> F1[HubKit]
    C --> F2[App Shell]
    C --> F3[Shortcuts Intents]
    class F1,F2,F3 internal-link;
```

- [[components/hubkit/mcp-client|MCP Client]] — lazy initialisation, session
  header, and a single retry after `reset` when a request with a session id
  gets HTTP 404.
- [[components/app-shell/hub-settings|Hub Settings]] — `HubClientProvider`
  caches one `HubClient` per endpoint and token, so the session survives across
  intent runs and screens in the same process; changing either value starts a
  new client and session.
- [[features/shortcuts-intents|Shortcuts Intents]] — each automation run may
  land in a fresh process (new session) or a warm one (reused session); both
  work.

## Key decisions
- [[decisions/hand-rolled-mcp-client|Hand-rolled MCP client]]
