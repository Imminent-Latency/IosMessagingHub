---
feature: app-shell
type: feature
doctrack_version: "4.0.0"
files:
  - App/HubCompanionApp.swift
  - App/Views/RootView.swift
  - App/Views/SettingsView.swift
  - App/Views/ActivityView.swift
  - App/Services/HubSettings.swift
  - App/Services/KeychainStore.swift
  - App/Services/ActivityLog.swift
  - App/Assets.xcassets/AppIcon.appiconset/Contents.json
last_updated: 2026-12-12
status: active
tags:
  - doctrack/type/feature
  - doctrack/status/active
  - doctrack/audience/agent
---

# App Shell

## Purpose
The SwiftUI app around the two message paths: entry point, tab layout,
on-device configuration, and an activity log for debugging automations.

## Architecture

```mermaid
flowchart TD
    App[HubCompanionApp] --> Root[RootView tabs]
    Root --> Drafts[Drafts tab]
    Root --> Activity[Activity tab]
    Root --> Settings[Settings tab]
    Settings --> HS[Hub Settings]
    Activity --> AL[Activity Log]
    class HS,AL internal-link;
```

- `HubCompanionApp` wires `AppDelegate` through `UIApplicationDelegateAdaptor`,
  injects `AppModel` and `ActivityLog` as environment objects, and refreshes
  drafts whenever the scene becomes active.
- `RootView` is a `TabView` (Drafts with a badge for the pending count,
  Activity, Settings) bound to `AppModel.selectedTab`.
- `SettingsView` edits the endpoint, token and device name; **Save and Test
  Connection** stores them, calls `HubClient.status`, reports missing tools,
  re-registers for push and refreshes drafts; it also shows the push token
  prefix and app version.
- `ActivityView` lists log entries with success or warning icons and a Clear button.
- [[components/app-shell/hub-settings|Hub Settings]] — configuration storage and the shared client provider.
- [[components/app-shell/activity-log|Activity Log]] — persisted on-device history.
- The app icon (`AppIcon.png`) is a generated placeholder.

## Dependencies
- **Internal**: [[features/hubkit|HubKit]]
- **Hosts**: [[features/draft-confirmation|Draft Confirmation]], [[features/shortcuts-intents|Shortcuts Intents]]
- **Concepts**: [[concepts/secrets-stay-out-of-the-repo|Secrets Stay Out of the Repo]], [[concepts/mcp-session-lifecycle|MCP Session Lifecycle]]
- **Decisions**: [[decisions/plain-http-over-tailscale|Plain HTTP over Tailscale]]
