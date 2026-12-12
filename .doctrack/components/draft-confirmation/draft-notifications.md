---
feature: draft-confirmation
type: component
files:
  - App/Services/DraftNotifications.swift
last_updated: 2026-12-12
status: active
tags:
  - doctrack/type/component
  - doctrack/status/active
  - doctrack/audience/agent
---

# Draft Notifications

## Responsibility
Defines the `DRAFT_CONFIRM` notification category and posts local draft
notifications without repeating ones already shown.

## Internal Logic

```mermaid
flowchart TD
    A[announce drafts] --> B[load announced ids from UserDefaults]
    B --> C[drop ids no longer pending]
    C --> D{draft already announced?}
    D -->|no| E[post notification with draft_id]
    D -->|yes| F[skip]
    E --> G[save announced ids]
    F --> G
```

- `registerCategories` creates the **Send** action (`DRAFT_SEND`, requires
  device unlock) and the destructive **Discard** action (`DRAFT_DISCARD`).
- `announce` titles the notification "Send to {recipient}?", uses the channel
  as subtitle and the draft body as text, sets `draft_id` in `userInfo`, and
  uses `draft-{id}` as the request identifier.
- Announced ids are kept under the `hub.announcedDrafts` defaults key and
  pruned to the drafts still pending.
- `clear(draftID:)` removes the delivered notification after a draft is resolved.

## Key Symbols
- `DraftNotifications` — `category`, `confirmAction`, `discardAction`, `draftIDKey`, `registerCategories`, `requestAuthorization`, `identifier`, `announce`, `clear`.

## Relationships
- **Parent feature**: [[features/draft-confirmation|Draft Confirmation]]
- **Contract**: [[interfaces/draft-notification-payload|Draft Notification Payload]]
- **Called by**: [[features/shortcuts-intents|Shortcuts Intents]] (`CheckDraftsIntent`), [[components/draft-confirmation/app-model|App Model]]
