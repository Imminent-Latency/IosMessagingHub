---
feature: hubkit
type: component
files:
  - Packages/HubKit/Sources/HubKit/JSONValue.swift
last_updated: 2026-12-12
status: active
tags:
  - doctrack/type/component
  - doctrack/status/active
  - doctrack/audience/agent
---

# JSON Value

## Responsibility
A `Codable` enum for arbitrary JSON, used for MCP request params, tool
arguments and tool results whose shape is not fixed.

## Internal Logic

```mermaid
flowchart LR
    Raw[JSON bytes] --> Dec[decoder tries null, bool, number, string, array, object]
    Dec --> V[JSON Value]
    V --> Typed[decode as a concrete type]
```

Decoding tries each case in order (`null`, `bool`, `number`, `string`, `array`,
`object`). All numbers are `Double`, which is why the MCP client compares
reply ids as `.number(Double(id))`. `decode(_:)` round-trips through
`JSONEncoder`/`JSONDecoder` to turn a value into a concrete `Decodable`.

## Key Symbols
- `JSONValue` — cases `null`, `bool`, `number`, `string`, `array`, `object`; `subscript(key:)`, `stringValue`, `boolValue`, `arrayValue`, `decode`.

## Relationships
- **Parent feature**: [[features/hubkit|HubKit]]
- **Used by**: [[components/hubkit/mcp-client|MCP Client]], [[components/hubkit/hub-client|Hub Client]]
