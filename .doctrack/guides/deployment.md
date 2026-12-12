---
type: guide
last_updated: 2026-12-12
status: active
tags:
  - doctrack/type/guide
  - doctrack/status/active
  - doctrack/audience/human
---

# Deployment (signed builds and TestFlight)

Requires the paid Apple Developer Program. Signing material goes only into
encrypted GitHub Actions secrets; see
[[concepts/secrets-stay-out-of-the-repo|Secrets Stay Out of the Repo]]. The
README has the full commands.

1. Register an explicit App ID with the Push Notifications capability.
2. Create an Apple Distribution certificate (possible without a Mac using
   `openssl`; export the `.p12` with `-legacy`).
3. Create an App Store Connect provisioning profile for the App ID and certificate.
4. Create the app record in App Store Connect and an API key with the App
   Manager role.
5. Set the repository secrets `BUILD_CERTIFICATE_BASE64`, `P12_PASSWORD`,
   `BUILD_PROVISION_PROFILE_BASE64`, `ASC_KEY_ID`, `ASC_ISSUER_ID` and
   `ASC_PRIVATE_KEY_BASE64` (for example with `gh secret set`), then remove the
   local key files.
6. Run **Actions → Release → Run workflow**. The IPA is attached to the run;
   with an App Store profile and API key it is also uploaded to TestFlight.

For push delivery, the hub also needs APNs credentials and must send
`production` pushes to TestFlight builds; see
[[interfaces/draft-notification-payload|Draft Notification Payload]].

Related: [[components/build-and-release/release-workflow|Release Workflow]].
