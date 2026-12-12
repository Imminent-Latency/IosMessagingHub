---
type: guide
last_updated: 2026-12-12
status: active
tags:
  - doctrack/type/guide
  - doctrack/status/active
  - doctrack/audience/human
---

# Testing

## HubKit unit tests
```sh
swift test --package-path Packages/HubKit
```
Runs on macOS or Linux (Swift 5.9+). On a Linux machine with Docker:
```sh
docker run --rm -v "$PWD/Packages/HubKit":/pkg -w /pkg swift:6.1-noble swift test
```
Add tests to `Packages/HubKit/Tests/HubKitTests/HubKitTests.swift`, scripting
the server with `StubTransport` (`toolResults`, `useSSE`,
`failNextToolCallWith`, `unauthorized`).

## App build
There are no app-target tests yet. CI compiles the app for the iOS Simulator
on every push; see [[components/build-and-release/ci-workflow|CI Workflow]].

## Against a real hub
Use Settings → **Save and Test Connection**. It reports connection errors and
any tools in [[interfaces/hub-mcp-tools|Hub MCP Tools]] that the server lacks.

Related: [[features/hubkit|HubKit]].
