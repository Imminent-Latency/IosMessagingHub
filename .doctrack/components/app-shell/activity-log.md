---
feature: app-shell
type: component
files:
  - App/Services/ActivityLog.swift
last_updated: 2026-12-12
status: active
tags:
  - doctrack/type/component
  - doctrack/status/active
  - doctrack/audience/agent
---

# Activity Log

## Responsibility
A short on-device history of forwards, draft checks, confirmations and errors,
so it is easy to see whether an automation is firing.

## Internal Logic

```mermaid
flowchart LR
    R[record] --> I[insert newest first]
    I --> T[trim to 100 entries]
    T --> S[save JSON to UserDefaults]
```

Main-actor `ObservableObject` singleton. Entries are persisted as JSON under
the `hub.activity` defaults key and loaded on first use; `clear` removes them.

## Key Symbols
- `ActivityLog` — `shared`, `Entry`, `entries`, `record`, `clear`.

## Relationships
- **Parent feature**: [[features/app-shell|App Shell]]
- **Written by**: [[features/shortcuts-intents|Shortcuts Intents]], [[components/draft-confirmation/app-model|App Model]]
