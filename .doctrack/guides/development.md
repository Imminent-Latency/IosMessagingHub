---
type: guide
last_updated: 2026-12-12
status: active
tags:
  - doctrack/type/guide
  - doctrack/status/active
  - doctrack/audience/human
---

# Development

## Without a Mac
1. Edit Swift sources, `project.yml` or `Config/` and push. A new file under
   `App/` is included automatically by XcodeGen.
2. Watch the CI run (`gh run watch` or the Actions tab). It runs the HubKit
   tests and compiles the app for the simulator.
3. HubKit can also be tested on Linux; see [[guides/testing|Testing]].

## With a Mac
```sh
brew install xcodegen
xcodegen generate
open HubCompanion.xcodeproj
```
Set `HUB_BUNDLE_ID` and `HUB_TEAM_ID` in `Config/App.xcconfig` (or in Xcode)
to run on a device with automatic signing. Don't commit a team id you consider
private.

## Git
The repository uses SHA-256 object ids: use Git 2.42 or later. See
[[decisions/manual-git-checkout-for-sha256-repo|Manual git checkout for a SHA-256 repo]].

## Phone setup
1. In the app's Settings tab, enter the hub MCP URL (for example
   `http://<machine>.<tailnet>.ts.net:8000/mcp`) and token, then tap
   **Save and Test Connection**.
2. In Shortcuts → Automation, add a message or notification automation, set it
   to run immediately, and add **Forward Message to Hub** with Message and
   Sender from the trigger.
3. Optionally add an automation that runs **Check Hub for Drafts**.
4. Check the Activity tab to confirm automations are firing.

Related: [[features/build-and-release|Build and Release]],
[[features/shortcuts-intents|Shortcuts Intents]], [[_project|Project index]].
