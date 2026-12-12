---
type: decision
status: accepted
date: 2026-12-12
related_features:
  - draft-confirmation
last_updated: 2026-12-12
tags:
  - doctrack/type/decision
  - doctrack/status/accepted
  - doctrack/audience/agent
---

# Decision: Confirm before send

## Status
**Accepted**

## Context
The hub drafts replies automatically. Sending on the user's behalf without a
check risks wrong or embarrassing messages.

## Decision
Every outgoing message is a draft until approved on the phone via
`resolve_draft` with `approve`; **Send** requires the device to be unlocked
(`authenticationRequired`). **Discard** sends `reject`.

## Alternatives considered

| Alternative | Pros | Cons | Why rejected |
|-------------|------|------|-------------|
| Auto-send with an undo window | Faster | Messages can go out before being read | User wanted explicit confirmation |
| Confirm only inside the app | Simpler | Slower; needs opening the app | Notification actions are quicker |

## Consequences
The hub must hold drafts and expose `list_pending_drafts` and
`resolve_draft`. See [[features/draft-confirmation|Draft Confirmation]] and
[[concepts/push-and-pull-draft-delivery|Push and Pull Draft Delivery]].
