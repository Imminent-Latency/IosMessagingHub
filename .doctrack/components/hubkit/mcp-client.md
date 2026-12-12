---
feature: hubkit
type: component
files:
  - Packages/HubKit/Sources/HubKit/MCPClient.swift
  - Packages/HubKit/Sources/HubKit/HTTPTransport.swift
last_updated: 2026-12-12
status: active
tags:
  - doctrack/type/component
  - doctrack/status/active
  - doctrack/audience/agent
---

# MCP Client

## Responsibility
Minimal MCP client for the Streamable HTTP transport: `initialize`,
`tools/list` and `tools/call`, accepting plain JSON or SSE responses.

## Internal Logic

```mermaid
stateDiagram-v2
    [*] --> Uninitialized
    Uninitialized --> Initialized : initialize + notifications/initialized
    Initialized --> Initialized : tools/list, tools/call
    Initialized --> Uninitialized : HTTP 404 with a session id (reset)
```

- `MCPClient` is an `actor`, so one instance serialises its requests and owns
  `sessionID`, `negotiatedVersion`, `isInitialized` and the JSON-RPC `nextID`.
- `withSession` initialises lazily, runs the operation, and on
  `MCPError.http(status: 404)` while a session id is held it calls `reset`,
  re-initialises, and retries exactly once.
- `makeRequest` sets `Content-Type: application/json`,
  `Accept: application/json, text/event-stream`, the optional
  `Authorization: Bearer` token, `Mcp-Session-Id` and `MCP-Protocol-Version`.
- `request` picks up `Mcp-Session-Id` from responses, splits SSE bodies with
  `sseDataPayloads`, and returns the first reply whose `id` matches (skipping
  interleaved notifications).
- `checkStatus` maps 401/403 to `MCPError.unauthorized` and other non-2xx to
  `MCPError.http`.
- `callTool` joins `text` content blocks, keeps `structuredContent`, and throws
  `MCPError.tool` when the result has `isError: true`.
- No server-to-client GET stream is opened; server notifications are ignored.

## Key Symbols
- `MCPClient` — `listTools`, `callTool`, `withSession`, `initializeIfNeeded`, `request`, `notify`, `makeRequest`, `checkStatus`, `sseDataPayloads`; `protocolVersion` is `2025-06-18`.
- `MCPToolResult` — `text`, `structuredContent`, `isError`.
- `MCPError` — `unauthorized`, `http`, `rpc`, `tool`, `malformedResponse`.
- `HTTPTransport` — protocol with `send(_:)`; the seam used by tests.
- `URLSessionTransport` — ephemeral `URLSession` with a 20-second default timeout; imports `FoundationNetworking` on Linux.

## Relationships
- **Parent feature**: [[features/hubkit|HubKit]]
- **Used by**: [[components/hubkit/hub-client|Hub Client]]
- **Concept**: [[concepts/mcp-session-lifecycle|MCP Session Lifecycle]]
- **Decision**: [[decisions/hand-rolled-mcp-client|Hand-rolled MCP client]]
