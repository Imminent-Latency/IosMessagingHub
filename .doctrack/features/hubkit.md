---
feature: hubkit
type: feature
doctrack_version: "4.0.0"
files:
  - Packages/HubKit/Package.swift
  - Packages/HubKit/Sources/HubKit/HubClient.swift
  - Packages/HubKit/Sources/HubKit/MCPClient.swift
  - Packages/HubKit/Sources/HubKit/HTTPTransport.swift
  - Packages/HubKit/Sources/HubKit/JSONValue.swift
  - Packages/HubKit/Sources/HubKit/Models.swift
  - Packages/HubKit/Tests/HubKitTests/HubKitTests.swift
last_updated: 2026-12-12
status: active
tags:
  - doctrack/type/feature
  - doctrack/status/active
  - doctrack/audience/agent
---

# HubKit

## Purpose
Platform-neutral Swift package that talks to the messaging hub's MCP server.
It holds every piece of networking and protocol logic so the app target stays
thin, and so the logic can be unit-tested on Linux as well as macOS. The app
links it as a local Swift package (declared under `packages:` in `project.yml`).

## Architecture

```mermaid
flowchart TD
    App[App target] --> HC[Hub Client]
    HC --> MC[MCP Client]
    MC --> T[HTTP Transport]
    HC --> JV[JSON Value]
    MC --> JV
    class HC,MC,JV internal-link;
```

- [[components/hubkit/hub-client|Hub Client]] — the hub's operations
  (`forward`, `pendingDrafts`, `resolve`, `registerDevice`, `status`) and the
  `IncomingMessage` / `Draft` models.
- [[components/hubkit/mcp-client|MCP Client]] — JSON-RPC over MCP Streamable
  HTTP, session handling, SSE parsing, and the `HTTPTransport` seam.
- [[components/hubkit/json-value|JSON Value]] — dynamic JSON used for tool
  arguments and results.

## Key Files
- `Packages/HubKit/Package.swift` — swift-tools 5.9; platforms iOS 17 and macOS 13; one library and one test target.
- `Packages/HubKit/Tests/HubKitTests/HubKitTests.swift` — `StubTransport` scripted MCP server and 8 tests.

## Dependencies
- **Interfaces**: [[interfaces/hub-mcp-tools|Hub MCP Tools]] (the tool contract it implements on the client side)
- **Concepts**: [[concepts/mcp-session-lifecycle|MCP Session Lifecycle]]
- **Consumers**: [[features/shortcuts-intents|Shortcuts Intents]], [[features/draft-confirmation|Draft Confirmation]], [[features/app-shell|App Shell]]
- **Decisions**: [[decisions/hand-rolled-mcp-client|Hand-rolled MCP client]]

## API Surface
Public: `HubClient`, `HubToolNames`, `HubStatus`, `IncomingMessage`, `Draft`,
`DraftDecision`, `MCPClient`, `MCPToolResult`, `MCPError`, `JSONValue`,
`HTTPTransport`, `URLSessionTransport`.

## Testing
`swift test --package-path Packages/HubKit` runs on Linux and macOS (CI runs it
on macOS). Tests use `StubTransport` instead of the network and cover: the
handshake then tool call with auth, session and protocol headers; drafts from
`structuredContent` over SSE; drafts from JSON text content; resolve arguments;
tool errors; re-initialising after an HTTP 404; HTTP 401; and missing-tool
reporting. See [[guides/testing|Testing guide]].
