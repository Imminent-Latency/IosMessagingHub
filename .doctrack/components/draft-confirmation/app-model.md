---
feature: draft-confirmation
type: component
files:
  - App/AppModel.swift
last_updated: 2026-12-12
status: active
tags:
  - doctrack/type/component
  - doctrack/status/active
  - doctrack/audience/agent
---

# App Model

## Responsibility
Main-actor shared state for the UI: selected tab, pending drafts, loading and
error state; performs draft resolution and device registration.

## Internal Logic

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Loading : refresh()
    Loading --> Idle : drafts loaded or errorMessage set
    Idle --> Resolving : resolve(draftID, decision)
    Resolving --> Idle : draft removed, notification cleared, activity logged
```

- `refresh` loads `pendingDrafts` through `HubClientProvider` when an endpoint
  is configured; it runs when the app becomes active and on pull-to-refresh.
- `resolve` calls `resolve_draft`, removes the draft locally, clears its
  notification, and records success or failure in the activity log.
- `registerDeviceIfPossible` sends the stored APNs token with environment
  `development` in Debug builds and `production` in Release builds.

## Key Symbols
- `AppModel` — `shared`, `Tab`, `selectedTab`, `drafts`, `isLoading`, `errorMessage`, `isConfigured`, `refresh`, `resolve`, `registerDeviceIfPossible`.

## Relationships
- **Parent feature**: [[features/draft-confirmation|Draft Confirmation]]
- **Uses**: [[components/app-shell/hub-settings|Hub Settings]], [[components/app-shell/activity-log|Activity Log]], [[components/draft-confirmation/draft-notifications|Draft Notifications]]
- **Calls**: [[interfaces/hub-mcp-tools|Hub MCP Tools]] (`resolve_draft`, `register_device`, `list_pending_drafts`)
