---
type: decision
status: accepted
date: 2026-12-12
related_features:
  - build-and-release
last_updated: 2026-12-12
tags:
  - doctrack/type/decision
  - doctrack/status/accepted
  - doctrack/audience/agent
---

# Decision: XcodeGen instead of a committed xcodeproj

## Status
**Accepted**

## Context
Development happens largely without a local Mac (cloud sessions and GitHub
Actions macOS runners). Hand-editing `project.pbxproj` is error-prone and
merge-hostile.

## Decision
Describe the project in `project.yml` and run `xcodegen generate` in CI; the
`.xcodeproj` is gitignored.

## Alternatives considered

| Alternative | Pros | Cons | Why rejected |
|-------------|------|------|-------------|
| Committed `.xcodeproj` | Opens directly in Xcode | Needs Xcode to edit safely; noisy diffs | Cannot be maintained reliably off-Mac |
| Pure Swift Package app | No project file | Weak support for app targets, entitlements and signing | Not suitable for an iOS app with push and intents |
| Tuist | Powerful | Heavier toolchain | More than needed |

## Consequences
New source files under `App/` are picked up automatically. Locally, run
`xcodegen generate` before opening Xcode. See
[[features/build-and-release|Build and Release]].
