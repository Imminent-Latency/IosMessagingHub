---
feature: shortcuts-intents
type: feature
doctrack_version: "4.0.0"
files:
  - App/Intents/ForwardMessageIntent.swift
  - App/Intents/CheckDraftsIntent.swift
last_updated: 2026-12-12
status: active
tags:
  - doctrack/type/feature
  - doctrack/status/active
  - doctrack/audience/agent
---

# Shortcuts Intents

## Purpose
App Intents that iOS Shortcuts automations run in the background. This is the
inbound path of the hub: a "when a message / notification is received"
automation runs **Forward Message to Hub**, and an optional automation runs
**Check Hub for Drafts** to pull drafts awaiting confirmation.

## Architecture

```mermaid
sequenceDiagram
    participant S as Shortcuts automation
    participant I as Forward Message to Hub
    participant P as HubClientProvider
    participant H as Hub MCP server
    S->>I: text, sender, source, conversation
    I->>P: client()
    P-->>I: HubClient
    I->>H: tools/call ingest_message
    H-->>I: result
    I-->>S: success or HubIntentError
```

- `ForwardMessageIntent` builds an `IncomingMessage` (with the device name from
  settings), calls `HubClient.forward`, logs to the activity log, and finishes
  with `openAppWhenRun = false`.
- `CheckDraftsIntent` calls `pendingDrafts`, posts a local notification for each
  new draft through `DraftNotifications.announce`, and returns the pending count.
- `HubShortcuts` exposes Check Drafts as an App Shortcut with a Siri phrase.
- `HubIntentError.wrap` turns `HubConfigurationError` into "set the server
  address first" and any other error into a readable failure for Shortcuts.

## Key Files
- `App/Intents/ForwardMessageIntent.swift` — `MessageSource`, `HubIntentError`, `ForwardMessageIntent`.
- `App/Intents/CheckDraftsIntent.swift` — `CheckDraftsIntent`, `HubShortcuts`.

## Dependencies
- **Internal**: [[features/hubkit|HubKit]], [[features/app-shell|App Shell]] (settings, `HubClientProvider`, activity log)
- **Feeds**: [[features/draft-confirmation|Draft Confirmation]] (Check Drafts posts the notifications)
- **Concepts**: [[concepts/push-and-pull-draft-delivery|Push and Pull Draft Delivery]], [[concepts/mcp-session-lifecycle|MCP Session Lifecycle]]
- **Interfaces**: [[interfaces/hub-mcp-tools|Hub MCP Tools]]
- **Decisions**: [[decisions/app-intents-for-message-ingest|App Intents for message ingest]]

## API Surface
Shortcuts actions: "Forward Message to Hub" (parameters Message, Sender,
Source, App or Conversation) and "Check Hub for Drafts" (returns an integer).
