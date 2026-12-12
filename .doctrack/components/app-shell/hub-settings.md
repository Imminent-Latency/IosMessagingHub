---
feature: app-shell
type: component
files:
  - App/Services/HubSettings.swift
  - App/Services/KeychainStore.swift
last_updated: 2026-12-12
status: active
tags:
  - doctrack/type/component
  - doctrack/status/active
  - doctrack/audience/agent
---

# Hub Settings

## Responsibility
Stores the user's hub configuration on the device and hands out a cached
`HubClient` for it.

## Internal Logic

```mermaid
flowchart LR
    UD[UserDefaults] --> HS[HubSettings]
    KC[Keychain] --> HS
    HS --> P[HubClientProvider]
    P -->|same endpoint and token| Cached[cached HubClient]
    P -->|changed| New[new HubClient]
```

- Endpoint (`hub.endpoint`), device name (`hub.deviceName`) and APNs token
  (`hub.apnsToken`) live in `UserDefaults`; the access token lives in the
  Keychain under the `hub-token` account.
- `KeychainStore` writes with `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`
  so Shortcuts automations can read the token while the phone is locked.
- `endpointURL` accepts only `http` or `https` URLs with a host.
- `HubClientProvider` is an actor keyed on endpoint plus token, so repeated
  intent runs in one process reuse the same `HubClient` and its MCP session.
- `HubConfigurationError.notConfigured` is thrown when no valid endpoint is set.

## Key Symbols
- `HubSettings` — `endpoint`, `token`, `deviceName`, `apnsToken`, `endpointURL`.
- `HubClientProvider` — `shared`, `client`.
- `HubConfigurationError` — `notConfigured`.
- `KeychainStore` — `read`, `write`.

## Relationships
- **Parent feature**: [[features/app-shell|App Shell]]
- **Creates**: [[components/hubkit/hub-client|Hub Client]]
- **Concepts**: [[concepts/secrets-stay-out-of-the-repo|Secrets Stay Out of the Repo]], [[concepts/mcp-session-lifecycle|MCP Session Lifecycle]]
