---
type: decision
status: accepted
date: 2026-12-12
related_features:
  - app-shell
  - build-and-release
last_updated: 2026-12-12
tags:
  - doctrack/type/decision
  - doctrack/status/accepted
  - doctrack/audience/agent
---

# Decision: Plain HTTP over Tailscale

## Status
**Accepted**

## Context
The hub runs on a home Proxmox server reachable only over the tailnet.
WireGuard already encrypts the traffic, and the hub may not have a TLS
certificate.

## Decision
Allow arbitrary loads in `Config/Info.plist` (`NSAllowsArbitraryLoads`) so an
`http://` hub URL works.

## Alternatives considered

| Alternative | Pros | Cons | Why rejected |
|-------------|------|------|-------------|
| Require HTTPS via `tailscale serve` | No ATS exception | Extra hub setup | Can be adopted later |
| Per-domain ATS exception | Narrower | Tailnet host names vary per user | Revisit once the host name is fixed |

## Consequences
Remove the exception if the hub is served over HTTPS. See
[[features/app-shell|App Shell]] and [[features/build-and-release|Build and Release]].
