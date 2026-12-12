---
type: concept
related_features:
  - build-and-release
  - app-shell
last_updated: 2026-12-12
status: active
tags:
  - doctrack/type/concept
  - doctrack/status/active
  - doctrack/audience/agent
---

# Secrets Stay Out of the Repo

## What it is
No credential is committed or compiled into the app. The repository is
public. Build-time secrets live only in encrypted GitHub Actions secrets;
run-time secrets are entered on the phone.

## Where it appears

```mermaid
graph LR
    C[Secrets Stay Out of the Repo] --> F1[Build and Release]
    C --> F2[App Shell]
    class F1,F2 internal-link;
```

- [[components/build-and-release/release-workflow|Release Workflow]] — signing
  certificate, provisioning profile and App Store Connect key are decoded from
  secrets into a per-run keychain and deleted afterwards. Team id, bundle id
  and profile name are read from the profile rather than stored.
- [[features/build-and-release|Build and Release]] — `.gitignore` blocks common
  signing file types as a backstop; `Config/App.xcconfig` holds only non-secret values.
- [[components/app-shell/hub-settings|Hub Settings]] — the hub access token is
  typed in Settings and stored in the Keychain; the hub URL is a user setting,
  not a build constant.

## Key decisions
- [[decisions/xcodegen-instead-of-committed-xcodeproj|XcodeGen instead of a committed xcodeproj]] (signing settings are variables, not baked-in team ids)
- Procedure: [[guides/deployment|Deployment guide]]
