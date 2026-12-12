---
type: interface
implementors:
  - hub-mcp-server
  - shortcuts-intents
consumers:
  - draft-confirmation
last_updated: 2026-12-12
status: active
tags:
  - doctrack/type/interface
  - doctrack/status/active
  - doctrack/audience/agent
---

# Interface: Draft Notification Payload

The shape a draft notification must have for the Send and Discard buttons to
work, whether it is pushed by the hub or posted locally.

## Contract

```mermaid
classDiagram
    class DraftNotification {
        +aps.category = DRAFT_CONFIRM
        +aps.alert.title
        +aps.alert.body
        +draft_id
    }
```

```json
{"aps": {"alert": {"title": "Send to Alex?", "body": "On my way"},
         "category": "DRAFT_CONFIRM", "sound": "default"},
 "draft_id": "d1"}
```

- `draft_id` sits at the top level of the payload (it becomes `userInfo`).
- Action identifiers: `DRAFT_SEND` (approve) and `DRAFT_DISCARD` (reject);
  any other response opens the Drafts tab.
- Local notifications use request identifier `draft-{id}`.

## Implementors
- The hub, via APNs, to the token sent with `register_device`.
- [[features/shortcuts-intents|Shortcuts Intents]] via
  [[components/draft-confirmation/draft-notifications|Draft Notifications]].

## Consumers
- [[features/draft-confirmation|Draft Confirmation]] (`AppDelegate`)

## Validation rules
- Without `category` the buttons do not appear; without `draft_id` the buttons
  do nothing.
- APNs `environment` must match the app build: Debug is `development`,
  Release (TestFlight) is `production`.
