# IosMessagingHub

iPhone companion app for a unified messaging hub: Shortcuts automations
forward incoming messages to the hub's MCP server over Tailscale, and drafted
replies come back as notifications that are sent only after confirmation.

## Development

- **Layout**: SwiftUI app in `App/`, networking and MCP logic in the local
  Swift package `Packages/HubKit`, build settings in `Config/`, Xcode project
  described by `project.yml` (XcodeGen; the `.xcodeproj` is generated, never committed).
- **Test HubKit** (macOS or Linux): `swift test --package-path Packages/HubKit`
- **Build the app**: push and let CI build it on a GitHub Actions macOS runner,
  or on a Mac run `xcodegen generate` and open `HubCompanion.xcodeproj`.
- **Git**: the repository uses SHA-256 object ids. Use Git 2.42 or later, and
  don't replace the custom checkout step in the workflows with `actions/checkout`.
- **Secrets**: never commit signing certificates, profiles, API keys, team ids
  you consider private, or the hub token. Signing material lives only in GitHub
  Actions secrets (see `README.md`).
- **Hub contract**: tool names and argument shapes are in `HubToolNames`
  (`Packages/HubKit/Sources/HubKit/HubClient.swift`) and must match the hub server.
- **Doctrack notes for this repo**: the Claude Code `SessionStart` hook runs
  `.doctrack/hooks/session-start.sh`, which installs the `doctrack` CLI when it
  is missing (set `DOCTRACK_SKIP_INSTALL=1` to opt out); without it, work from
  the vault files directly. doctrack's symbol index does not parse Swift, so
  rely on `files:` frontmatter and the `_project.md` File Registry, and register
  new source files there.

<!-- doctrack:start -->
## Doctrack

This project maintains a codebase knowledge graph in `.doctrack/` (Obsidian vault).

### Before writing code
1. Read `.doctrack/_project.md` for project layout and feature/component map.
2. Run `doctrack docs <file>` or `doctrack search <query>` to load relevant feature/component notes.
3. Check `.doctrack/concepts/` and `.doctrack/decisions/` for cross-cutting patterns and rejected alternatives.

### After modifying code
1. Run `doctrack impact <file>` to identify affected vault notes.
2. Update impacted feature/component notes, interfaces, or decision records and refresh `last_updated`.
3. Rename notes safely with `doctrack mv <old> <new>` and verify with `doctrack validate --all`.

### CLI
- `doctrack coverage` — vault stats and undocumented files
- `doctrack refresh` — prioritized stale-doc plan
- `doctrack validate --all` — check file refs, wikilinks, tags, and Mermaid
<!-- doctrack:end -->
