---
feature: build-and-release
type: component
files:
  - .github/workflows/release.yml
last_updated: 2026-12-12
status: active
tags:
  - doctrack/type/component
  - doctrack/status/active
  - doctrack/audience/agent
---

# Release Workflow

## Responsibility
Manually triggered: archive a signed Release build, export an IPA, upload it
as an artifact, and optionally send it to TestFlight.

## Internal Logic

```mermaid
flowchart TD
    A[Check out] --> B[Select Xcode]
    B --> C[Decode certificate and profile from secrets into a temporary keychain]
    C --> D[Read team, bundle id, profile name and export method from the profile]
    D --> E[Generate project and archive]
    E --> F[Export IPA and upload artifact]
    F --> G{App Store profile and API key present?}
    G -->|yes| H[Upload to TestFlight with altool]
    G -->|no| I[Skip upload]
    H --> J[Delete keychain, profile and API key]
    I --> J
```

- Secrets: `BUILD_CERTIFICATE_BASE64`, `P12_PASSWORD`,
  `BUILD_PROVISION_PROFILE_BASE64`, and optionally `ASC_KEY_ID`,
  `ASC_ISSUER_ID`, `ASC_PRIVATE_KEY_BASE64`.
- The keychain password is random per run; the cleanup step runs `always()`.
- A profile with `ProvisionedDevices` is treated as ad hoc (`release-testing`
  export, artifact only); otherwise `app-store-connect`.
- A wildcard profile keeps the bundle id from `Config/App.xcconfig`.
- The build number is the workflow run number (`CURRENT_PROJECT_VERSION`).
- Not yet exercised: it needs Apple Developer Program signing material in the
  repository secrets.

## Relationships
- **Parent feature**: [[features/build-and-release|Build and Release]]
- **Concept**: [[concepts/secrets-stay-out-of-the-repo|Secrets Stay Out of the Repo]]
- **Guide**: [[guides/deployment|Deployment]]
