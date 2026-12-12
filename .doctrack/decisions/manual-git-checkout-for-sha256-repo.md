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

# Decision: Manual git checkout for a SHA-256 repo

## Status
**Accepted**

## Context
The GitHub repository was created with SHA-256 object ids. `actions/checkout`
runs `git init` (SHA-1) and then fetches the 64-character commit id, which
fails with "couldn't find remote ref". The first CI run failed this way.

## Decision
Both workflows check out with plain git: `git init --object-format` chosen from
the length of `GITHUB_SHA`, fetch that commit at depth 1 using the job token,
and check it out detached.

## Alternatives considered

| Alternative | Pros | Cons | Why rejected |
|-------------|------|------|-------------|
| `actions/checkout` | Standard | Does not support SHA-256 repositories | Fails on every run |
| Recreate the repository as SHA-1 | Standard tooling works | Loses the owner's chosen format | Not our call; the workaround is small |

## Consequences
Clones need Git 2.42 or later, and local repositories must be SHA-256 to push.
Revisit if `actions/checkout` adds SHA-256 support. See
[[components/build-and-release/ci-workflow|CI Workflow]].
