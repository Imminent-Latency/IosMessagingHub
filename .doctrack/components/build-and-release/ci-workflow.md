---
feature: build-and-release
type: component
files:
  - .github/workflows/ci.yml
last_updated: 2026-12-12
status: active
tags:
  - doctrack/type/component
  - doctrack/status/active
  - doctrack/audience/agent
---

# CI Workflow

## Responsibility
On every push (and on manual dispatch), test HubKit and compile the app for
the iOS Simulator without signing.

## Internal Logic

```mermaid
flowchart TD
    A[Check out with plain git] --> B[Select Xcode]
    B --> C[swift test HubKit]
    C --> D[Install XcodeGen if missing and generate project]
    D --> E[xcodebuild build for iOS Simulator, CODE_SIGNING_ALLOWED=NO]
```

- Runs on `macos-26` with a 30-minute timeout; concurrent runs on the same ref
  are cancelled.
- Checkout is done by hand because `actions/checkout` cannot fetch from this
  SHA-256 repository (see the decision linked below).
- **Select Xcode** uses the runner default unless the repository variable
  `XCODE_VERSION` names an installed Xcode.
- Needs no secrets. First green run: Xcode 26.6, 8 HubKit tests passing.

## Relationships
- **Parent feature**: [[features/build-and-release|Build and Release]]
- **Decision**: [[decisions/manual-git-checkout-for-sha256-repo|Manual git checkout for a SHA-256 repo]]
- **Guide**: [[guides/testing|Testing]]
