---
type: reference
original_path: README.md
files:
  - README.md
last_updated: 2026-12-12
status: active
tags:
  - doctrack/type/reference
  - doctrack/status/active
  - doctrack/audience/agent
---

# README (imported)

Summary of the repository `README.md` as it stood at init. The README stays the
human-facing source of truth; this note links its topics into the graph.

## What the app is
The iPhone side of a unified messaging hub. Shortcuts automations forward
incoming messages to the hub's MCP server over Tailscale
([[features/shortcuts-intents|Shortcuts Intents]]); drafted replies come back as
notifications that must be confirmed before anything is sent
([[features/draft-confirmation|Draft Confirmation]]).

## Topics covered in the README
- Repository layout — mirrored by [[_project|the project index]].
- Hub contract (tool names, arguments, draft JSON, APNs payload) — see
  [[interfaces/hub-mcp-tools|Hub MCP Tools]] and
  [[interfaces/draft-notification-payload|Draft Notification Payload]].
- Shortcuts setup on the phone — see [[guides/development|Development guide]].
- Building with XcodeGen and the `XCODE_VERSION` repository variable — see
  [[features/build-and-release|Build and Release]].
- Signing secrets and one-time Apple setup — see
  [[guides/deployment|Deployment guide]] and
  [[concepts/secrets-stay-out-of-the-repo|Secrets Stay Out of the Repo]].
- SHA-256 repository note — see
  [[decisions/manual-git-checkout-for-sha256-repo|Manual git checkout for a SHA-256 repo]].
