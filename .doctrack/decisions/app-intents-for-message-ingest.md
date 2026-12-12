---
type: decision
status: accepted
date: 2026-12-12
related_features:
  - shortcuts-intents
last_updated: 2026-12-12
tags:
  - doctrack/type/decision
  - doctrack/status/accepted
  - doctrack/audience/agent
---

# Decision: App Intents for message ingest

## Status
**Accepted**

## Context
iOS gives third-party apps no access to other apps' messages or
notifications. Shortcuts personal automations (on the iOS 27 developer beta)
can trigger when a message or notification is received and pass its content
to an action.

## Decision
Expose `ForwardMessageIntent` as a Shortcuts action that runs in the
background (`openAppWhenRun = false`) and forwards to the hub.

## Alternatives considered

| Alternative | Pros | Cons | Why rejected |
|-------------|------|------|-------------|
| Shortcuts "Get Contents of URL" calling the hub directly | No app needed | Must hand-build MCP JSON-RPC and session headers in Shortcuts; token stored in the shortcut | Fragile and leaks the token into shortcut definitions |
| Notification Service Extension | Runs automatically | Only sees the app's own notifications | Cannot read other apps' messages |

## Consequences
Forwarding depends on the user's automations and on the beta trigger
behaviour. See [[features/shortcuts-intents|Shortcuts Intents]].
