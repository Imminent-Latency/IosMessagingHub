---
project: iosmessaginghub
type: index
doctrack_version: "4.0.0"
monorepo: false
initialized: 2026-12-12
last_updated: 2026-12-12
tags:
  - doctrack/type/index
  - doctrack/status/active
  - doctrack/audience/agent
---

# IosMessagingHub (Hub Companion for iOS)

iPhone companion for a unified messaging hub. Shortcuts automations forward
incoming messages to the hub's MCP server over Tailscale; drafted replies come
back as notifications that are sent only after confirmation. SwiftUI app plus a
local Swift package (HubKit), built on GitHub Actions macOS runners.

Layout note: the repo has one local package (`Packages/HubKit`) next to the app
target, so a flat vault is used instead of `packages/{name}/` nesting.

## Init Progress

Current phase: **complete**

| Module | Status | Components |
|--------|--------|------------|
| hubkit | done | 3 |
| shortcuts-intents | done | 0 |
| draft-confirmation | done | 2 |
| app-shell | done | 2 |
| build-and-release | done | 2 |

## Architecture

```mermaid
flowchart LR
    SC[Shortcuts automation] --> SI[Shortcuts Intents]
    SI --> HK[HubKit]
    AS[App Shell] --> HK
    DC[Draft Confirmation] --> HK
    HK -->|MCP over Tailscale| Hub[Hub MCP server]
    Hub -->|APNs push| DC
    SI -->|local notification| DC
    BR[Build and Release] -.builds.-> AS
    class SI,HK,AS,DC,BR internal-link;
```

## Features

| Feature | Note | Description | Status |
|---------|------|-------------|--------|
| HubKit | [[features/hubkit|HubKit]] | MCP client and hub operations (Swift package) | active |
| Shortcuts Intents | [[features/shortcuts-intents|Shortcuts Intents]] | Forward Message and Check Drafts actions | active |
| Draft Confirmation | [[features/draft-confirmation|Draft Confirmation]] | Notifications and Drafts tab to approve sends | active |
| App Shell | [[features/app-shell|App Shell]] | App entry, tabs, settings, activity log | active |
| Build and Release | [[features/build-and-release|Build and Release]] | XcodeGen spec, CI and signed release workflows | active |

## Cross-cutting
- Concepts: [[concepts/mcp-session-lifecycle|MCP Session Lifecycle]],
  [[concepts/push-and-pull-draft-delivery|Push and Pull Draft Delivery]],
  [[concepts/secrets-stay-out-of-the-repo|Secrets Stay Out of the Repo]]
- Interfaces: [[interfaces/hub-mcp-tools|Hub MCP Tools]],
  [[interfaces/draft-notification-payload|Draft Notification Payload]]
- Decisions: [[decisions/hand-rolled-mcp-client|Hand-rolled MCP client]],
  [[decisions/app-intents-for-message-ingest|App Intents for message ingest]],
  [[decisions/confirm-before-send|Confirm before send]],
  [[decisions/xcodegen-instead-of-committed-xcodeproj|XcodeGen instead of a committed xcodeproj]],
  [[decisions/manual-git-checkout-for-sha256-repo|Manual git checkout for a SHA-256 repo]],
  [[decisions/ios-18-deployment-target|iOS 18 deployment target]],
  [[decisions/plain-http-over-tailscale|Plain HTTP over Tailscale]]
- Guides: [[guides/development|Development]], [[guides/testing|Testing]],
  [[guides/deployment|Deployment]]
- References: [[references/readme|README (imported)]]

## File Registry

| Source File | Feature | Component |
|------------|---------|-----------|
| Packages/HubKit/Package.swift | hubkit | [[features/hubkit|HubKit]] |
| Packages/HubKit/Sources/HubKit/MCPClient.swift | hubkit | [[components/hubkit/mcp-client|MCP Client]] |
| Packages/HubKit/Sources/HubKit/HTTPTransport.swift | hubkit | [[components/hubkit/mcp-client|MCP Client]] |
| Packages/HubKit/Sources/HubKit/HubClient.swift | hubkit | [[components/hubkit/hub-client|Hub Client]] |
| Packages/HubKit/Sources/HubKit/Models.swift | hubkit | [[components/hubkit/hub-client|Hub Client]] |
| Packages/HubKit/Sources/HubKit/JSONValue.swift | hubkit | [[components/hubkit/json-value|JSON Value]] |
| Packages/HubKit/Tests/HubKitTests/HubKitTests.swift | hubkit | [[features/hubkit|HubKit]] |
| App/Intents/ForwardMessageIntent.swift | shortcuts-intents | [[features/shortcuts-intents|Shortcuts Intents]] |
| App/Intents/CheckDraftsIntent.swift | shortcuts-intents | [[features/shortcuts-intents|Shortcuts Intents]] |
| App/Services/DraftNotifications.swift | draft-confirmation | [[components/draft-confirmation/draft-notifications|Draft Notifications]] |
| App/AppModel.swift | draft-confirmation | [[components/draft-confirmation/app-model|App Model]] |
| App/AppDelegate.swift | draft-confirmation | [[features/draft-confirmation|Draft Confirmation]] |
| App/Views/DraftsView.swift | draft-confirmation | [[features/draft-confirmation|Draft Confirmation]] |
| App/HubCompanionApp.swift | app-shell | [[features/app-shell|App Shell]] |
| App/Views/RootView.swift | app-shell | [[features/app-shell|App Shell]] |
| App/Views/SettingsView.swift | app-shell | [[features/app-shell|App Shell]] |
| App/Views/ActivityView.swift | app-shell | [[features/app-shell|App Shell]] |
| App/Services/HubSettings.swift | app-shell | [[components/app-shell/hub-settings|Hub Settings]] |
| App/Services/KeychainStore.swift | app-shell | [[components/app-shell/hub-settings|Hub Settings]] |
| App/Services/ActivityLog.swift | app-shell | [[components/app-shell/activity-log|Activity Log]] |
| App/Assets.xcassets/AppIcon.appiconset/Contents.json | app-shell | [[features/app-shell|App Shell]] |
| project.yml | build-and-release | [[features/build-and-release|Build and Release]] |
| Config/App.xcconfig | build-and-release | [[features/build-and-release|Build and Release]] |
| Config/Info.plist | build-and-release | [[features/build-and-release|Build and Release]] |
| Config/HubCompanion.entitlements | build-and-release | [[features/build-and-release|Build and Release]] |
| .github/workflows/ci.yml | build-and-release | [[components/build-and-release/ci-workflow|CI Workflow]] |
| .github/workflows/release.yml | build-and-release | [[components/build-and-release/release-workflow|Release Workflow]] |
| .gitignore | build-and-release | [[features/build-and-release|Build and Release]] |
