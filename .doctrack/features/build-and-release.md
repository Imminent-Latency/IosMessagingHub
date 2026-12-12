---
feature: build-and-release
type: feature
doctrack_version: "4.0.0"
files:
  - project.yml
  - Config/App.xcconfig
  - Config/Info.plist
  - Config/HubCompanion.entitlements
  - .github/workflows/ci.yml
  - .github/workflows/release.yml
  - .gitignore
last_updated: 2026-12-12
status: active
tags:
  - doctrack/type/feature
  - doctrack/status/active
  - doctrack/audience/agent
---

# Build and Release

## Purpose
Builds the app without a local Mac: the Xcode project is generated from a spec
on GitHub Actions macOS runners, CI builds every push, and a manual workflow
produces a signed IPA and optionally uploads it to TestFlight.

## Architecture

```mermaid
flowchart LR
    Spec[project.yml] --> Gen[xcodegen generate]
    Gen --> CI[CI Workflow]
    Gen --> Rel[Release Workflow]
    Secrets[GitHub secrets] --> Rel
    Rel --> IPA[IPA artifact]
    Rel --> TF[TestFlight]
    class CI,Rel internal-link;
```

- `project.yml` (XcodeGen) defines the `HubCompanion` iOS app target (iOS 18
  deployment target, iPhone only), the local `HubKit` package dependency, and
  the scheme. Debug uses automatic signing; Release uses manual signing with
  `Apple Distribution` and `PROVISIONING_PROFILE_SPECIFIER` from `HUB_PROFILE_NAME`.
- `Config/App.xcconfig` holds non-secret defaults (`HUB_BUNDLE_ID`,
  `HUB_TEAM_ID`, `HUB_PROFILE_NAME`, `MARKETING_VERSION`,
  `CURRENT_PROJECT_VERSION`); CI overrides them on the command line.
- `Config/Info.plist` sets the display name "Hub", portrait only, and allows
  arbitrary loads for plain HTTP over Tailscale.
- `Config/HubCompanion.entitlements` declares `aps-environment` for push.
- `.gitignore` ignores the generated `.xcodeproj`, build output, and signing
  file types (`.p12`, `.p8`, `.cer`, `.mobileprovision`, `.key`).
- [[components/build-and-release/ci-workflow|CI Workflow]] and
  [[components/build-and-release/release-workflow|Release Workflow]].

## Dependencies
- **Builds**: [[features/hubkit|HubKit]], [[features/app-shell|App Shell]], [[features/shortcuts-intents|Shortcuts Intents]], [[features/draft-confirmation|Draft Confirmation]]
- **Concepts**: [[concepts/secrets-stay-out-of-the-repo|Secrets Stay Out of the Repo]]
- **Decisions**: [[decisions/xcodegen-instead-of-committed-xcodeproj|XcodeGen instead of a committed xcodeproj]], [[decisions/manual-git-checkout-for-sha256-repo|Manual git checkout for a SHA-256 repo]], [[decisions/ios-18-deployment-target|iOS 18 deployment target]], [[decisions/plain-http-over-tailscale|Plain HTTP over Tailscale]]
- **Guides**: [[guides/development|Development]], [[guides/deployment|Deployment]]
