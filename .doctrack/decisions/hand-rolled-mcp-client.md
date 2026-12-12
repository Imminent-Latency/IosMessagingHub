---
type: decision
status: accepted
date: 2026-12-12
related_features:
  - hubkit
last_updated: 2026-12-12
tags:
  - doctrack/type/decision
  - doctrack/status/accepted
  - doctrack/audience/agent
---

# Decision: Hand-rolled MCP client

## Status
**Accepted**

## Context
The app needs only three MCP requests (`initialize`, `tools/list`,
`tools/call`) over Streamable HTTP, has to run inside short-lived App Intent
executions, and should be testable on Linux.

## Decision
Implement a small client in HubKit (`MCPClient`) on top of a `HTTPTransport`
protocol, with no third-party dependencies.

## Alternatives considered

| Alternative | Pros | Cons | Why rejected |
|-------------|------|------|-------------|
| Official MCP Swift SDK | Full protocol coverage, maintained upstream | Extra dependency and API churn for three calls; harder to stub | More than the app needs at this stage |
| Plain REST endpoints on the hub | Simplest client | Duplicates the hub's MCP surface | The hub is already an MCP server |

## Consequences
Server-initiated messages and the GET stream are unsupported. If the app ever
needs them, revisit the SDK. See [[components/hubkit/mcp-client|MCP Client]]
and [[concepts/mcp-session-lifecycle|MCP Session Lifecycle]].
