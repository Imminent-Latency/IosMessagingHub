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

# Decision: iOS 18 deployment target

## Status
**Accepted**

## Context
The phone runs the iOS 27 developer beta, but GitHub's macOS runners ship
stable Xcode by default (Xcode 26.6 at the first green build).

## Decision
Target iOS 18 so the app builds with the runner's default Xcode and runs on the
beta. The `XCODE_VERSION` repository variable can select a newer installed Xcode.

## Alternatives considered

| Alternative | Pros | Cons | Why rejected |
|-------------|------|------|-------------|
| Target iOS 27 now | Access to new APIs | Requires a beta Xcode on the runner | No iOS 27-only API needed yet |

## Consequences
Raise the target in `project.yml` when an iOS 27-only API is needed. See
[[features/build-and-release|Build and Release]].
