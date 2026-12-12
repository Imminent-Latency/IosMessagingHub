---
feature: draft-confirmation
type: feature
doctrack_version: "4.0.0"
files:
  - App/Services/DraftNotifications.swift
  - App/AppDelegate.swift
  - App/AppModel.swift
  - App/Views/DraftsView.swift
last_updated: 2026-12-12
status: active
tags:
  - doctrack/type/feature
  - doctrack/status/active
  - doctrack/audience/agent
---

# Draft Confirmation

## Purpose
The outbound path. The hub drafts a reply but sends nothing until it is
confirmed on the phone, either from notification buttons (**Send** /
**Discard**) or from the Drafts tab.

## Architecture

```mermaid
flowchart TD
    Push[APNs push from hub] --> N[Draft notification]
    Pull[Check Hub for Drafts] --> N
    N -->|Send| AD[AppDelegate]
    N -->|Discard| AD
    N -->|tap| DV[Drafts tab]
    AD --> AM[App Model]
    DV --> AM
    AM -->|resolve_draft| Hub[Hub]
    class AM internal-link;
```

- [[components/draft-confirmation/draft-notifications|Draft Notifications]] —
  category, actions, local announcements and de-duplication.
- [[components/draft-confirmation/app-model|App Model]] — shared state; resolves
  drafts on the hub and registers the APNs token.
- `AppDelegate` sets itself as the notification centre delegate, registers
  categories, asks for permission, registers for remote notifications, and
  routes notification responses: Send → approve, Discard → reject, plain tap →
  switch to the Drafts tab and refresh.
- `DraftsView` lists pending drafts with Send and Discard buttons, and shows
  empty or not-configured states.

## Key Files
- `App/Services/DraftNotifications.swift`
- `App/AppDelegate.swift`
- `App/AppModel.swift`
- `App/Views/DraftsView.swift` — `DraftsView`, `DraftRow`

## Dependencies
- **Internal**: [[features/hubkit|HubKit]], [[features/app-shell|App Shell]]
- **Fed by**: [[features/shortcuts-intents|Shortcuts Intents]]
- **Concepts**: [[concepts/push-and-pull-draft-delivery|Push and Pull Draft Delivery]]
- **Interfaces**: [[interfaces/draft-notification-payload|Draft Notification Payload]], [[interfaces/hub-mcp-tools|Hub MCP Tools]]
- **Decisions**: [[decisions/confirm-before-send|Confirm before send]]
