# Hub Companion (iOS)

The iPhone side of the unified messaging hub.

- **Inbound:** a Shortcuts automation ("when a message / notification is
  received") runs the app's **Forward Message to Hub** action, which sends the
  message to the hub's MCP server over Tailscale without opening the app.
- **Outbound:** when the hub drafts a reply it reaches the phone as a
  notification with **Send** and **Discard** buttons. Nothing is sent until you
  confirm.

There is no Xcode project in the repo. `project.yml` describes it and
[XcodeGen](https://github.com/yonaskolb/XcodeGen) generates it on the GitHub
Actions macOS runner, so everything can be edited from any machine.

## Layout

| Path | What it is |
| --- | --- |
| `Packages/HubKit` | Platform-neutral Swift package: MCP client (Streamable HTTP), hub operations, models, unit tests |
| `App/Intents` | App Intents exposed to Shortcuts |
| `App/Services` | Settings + Keychain, notification handling, activity log |
| `App/Views` | SwiftUI screens: Drafts, Activity, Settings |
| `Config/` | Info.plist, entitlements, non-secret build settings |
| `.github/workflows/ci.yml` | Every push: HubKit tests + unsigned simulator build |
| `.github/workflows/release.yml` | Manual: signed IPA, optional TestFlight upload |
| `.doctrack/` | Knowledge graph: features, components, decisions, interfaces, guides |
| `AGENTS.md`, `CLAUDE.md`, `.agents/skills/` | Instructions and skills for coding agents |

## Project knowledge base

Architecture, design decisions and contracts are documented in `.doctrack/`,
an [Obsidian](https://obsidian.md) vault maintained with
[doctrack](https://github.com/liamstar97/doctrack). Start at
`.doctrack/_project.md`, or open the folder as a vault in Obsidian to browse
the graph. Coding agents get their instructions from `AGENTS.md`
(`CLAUDE.md` points to it) and the doctrack skill in `.agents/skills/doctrack/`.

## Hub contract (assumed, adjust to match the server)

The app speaks MCP over HTTP to the URL entered in Settings, with an optional
`Authorization: Bearer <token>`. It calls four tools. The names live in
`HubToolNames` (`Packages/HubKit/Sources/HubKit/HubClient.swift`); Settings →
**Save and Test Connection** reports any the server doesn't offer.

| Tool | Arguments | Expected result |
| --- | --- | --- |
| `ingest_message` | `source`, `body`, `received_at`, optional `sender`, `conversation`, `device` | anything |
| `list_pending_drafts` | none | `{"drafts":[{"id","channel","recipient","body","created_at"}]}` as `structuredContent` or as JSON text |
| `resolve_draft` | `draft_id`, `decision` (`approve` or `reject`) | anything |
| `register_device` | `apns_token`, `environment` (`development` or `production`), optional `name` | anything |

Draft notifications can arrive two ways:

1. **Push (APNs):** the hub sends a push with category `DRAFT_CONFIRM` and the
   draft ID at the top level of the payload:
   ```json
   {"aps": {"alert": {"title": "Send to Alex?", "body": "On my way"},
            "category": "DRAFT_CONFIRM", "sound": "default"},
    "draft_id": "d1"}
   ```
2. **Pull:** the **Check Hub for Drafts** shortcut action fetches pending
   drafts and posts a local notification for each new one. Works without any
   APNs setup on the server; run it from an automation.

## Shortcuts setup on the phone

1. Open the app, go to **Settings**, enter the hub's MCP URL (for example
   `http://<machine>.<tailnet>.ts.net:8000/mcp`) and token, then tap
   **Save and Test Connection**.
2. In Shortcuts → Automation, create an automation for the message or
   notification trigger, set it to run immediately, and add the
   **Forward Message to Hub** action. Fill *Message* and *Sender* from the
   trigger's variables and pick the *Source*.
3. Optionally add an automation that runs **Check Hub for Drafts**.

The **Activity** tab lists each forward and confirmation, with errors, which
is the quickest way to see whether an automation is firing.

## Building

CI needs nothing configured. Both workflows run on `macos-26` with its default
Xcode; to build with another installed version, set the repository variable
`XCODE_VERSION` (for example `27.0`). The deployment target is iOS 18 so the
app builds with current stable Xcode and runs on the iOS 27 beta; raise it in
`project.yml` when an iOS 27-only API is needed.

On a Mac: `brew install xcodegen && xcodegen generate && open HubCompanion.xcodeproj`.

## Signing and release

Certificates, profiles and API keys are stored only as encrypted GitHub
Actions secrets. The release workflow decodes them into a temporary keychain
on the runner and deletes it afterwards. `.gitignore` blocks the usual
signing file types as a backstop.

| Secret | Contents |
| --- | --- |
| `BUILD_CERTIFICATE_BASE64` | Apple Distribution certificate + private key as a `.p12`, base64-encoded |
| `P12_PASSWORD` | Password of that `.p12` |
| `BUILD_PROVISION_PROFILE_BASE64` | Provisioning profile for the app's bundle ID, base64-encoded |
| `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_PRIVATE_KEY_BASE64` | Optional. App Store Connect API key, for the TestFlight upload |

Team ID, bundle ID and profile name are read from the profile, so they are not
configured anywhere else. An App Store profile produces a TestFlight build; an
ad hoc profile produces an installable IPA artifact only.

One-time setup (requires the paid Apple Developer Program):

1. Register an explicit App ID (bundle ID) at developer.apple.com with the
   **Push Notifications** capability enabled.
2. Create the distribution certificate. Without a Mac:
   ```sh
   openssl genrsa -out dist.key 2048
   openssl req -new -key dist.key -out dist.csr -subj "/CN=Hub Companion CI"
   # Upload dist.csr under Certificates → Apple Distribution, download the .cer
   openssl x509 -inform DER -in distribution.cer -out dist.pem
   openssl pkcs12 -export -legacy -inkey dist.key -in dist.pem -out dist.p12
   ```
   (`-legacy` keeps the file readable by the macOS keychain when using OpenSSL 3.)
3. Create an **App Store Connect** provisioning profile for that App ID and
   certificate, and download it.
4. Create the app record in App Store Connect, and an API key with the
   App Manager role (Users and Access → Integrations).
5. Store the secrets, for example with the GitHub CLI:
   ```sh
   base64 < dist.p12 | gh secret set BUILD_CERTIFICATE_BASE64
   gh secret set P12_PASSWORD
   base64 < profile.mobileprovision | gh secret set BUILD_PROVISION_PROFILE_BASE64
   gh secret set ASC_KEY_ID
   gh secret set ASC_ISSUER_ID
   base64 < AuthKey_XXXXXXXXXX.p8 | gh secret set ASC_PRIVATE_KEY_BASE64
   ```
   Then delete the local key, `.p12` and `.p8` files or move them to a
   password manager.
6. Run **Actions → Release → Run workflow**. The build number is the
   workflow run number.

## Notes

- The repository uses SHA-256 object ids. `actions/checkout` doesn't support
  that, so both workflows check out with plain `git` instead. Clone with
  Git 2.42 or later.

- `Config/Info.plist` allows plain-HTTP loads because the hub is reached
  inside the Tailscale tunnel. Remove `NSAppTransportSecurity` if the hub is
  served over HTTPS (for example with `tailscale serve`).
- The app icon is a placeholder.
