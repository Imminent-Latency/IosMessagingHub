---
type: concept
related_features:
  - draft-confirmation
  - shortcuts-intents
last_updated: 2026-12-12
status: active
tags:
  - doctrack/type/concept
  - doctrack/status/active
  - doctrack/audience/agent
---

# Push and Pull Draft Delivery

## What it is
A draft reaches the phone in one of two ways, and both end in the same
notification category so the confirmation code path is shared:

1. **Push** — the hub sends an APNs notification with category
   `DRAFT_CONFIRM` and a top-level `draft_id`. Needs push signing on the app
   and APNs credentials on the hub, plus the token from `register_device`.
2. **Pull** — the **Check Hub for Drafts** shortcut calls
   `list_pending_drafts` and posts local notifications for drafts not yet
   announced. Works with no APNs setup.

## Where it appears

```mermaid
graph LR
    C[Push and Pull Draft Delivery] --> F1[Draft Confirmation]
    C --> F2[Shortcuts Intents]
    class F1,F2 internal-link;
```

- [[features/draft-confirmation|Draft Confirmation]] — handles responses for
  both kinds identically in `AppDelegate`.
- [[features/shortcuts-intents|Shortcuts Intents]] — `CheckDraftsIntent` is
  the pull path.
- [[components/draft-confirmation/draft-notifications|Draft Notifications]] —
  de-duplicates pulled drafts so repeated checks do not re-notify.

## Key decisions
- [[decisions/confirm-before-send|Confirm before send]]
- Contract: [[interfaces/draft-notification-payload|Draft Notification Payload]]
