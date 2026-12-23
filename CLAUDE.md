# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

NnSwiftUIKit is a Swift Package offering reusable SwiftUI components, view modifiers, and utilities for iOS (17+), macOS (27+), and watchOS (10+). The package focuses on error handling, async operations, custom alerts, and UI utilities.

On macOS, `onCloseButton(perform:)` handles the window close button and ⌘W. App quit confirmation lives in `Sources/NnSwiftUIKit/Quit/`. The app delegate returns `QuitController.terminateReply()` from `applicationShouldTerminate(_:)`. Use `QuitController.quitFromCloseButton()` as the close action when closing the window should quit the app.

## Testing

For pull requests targeting `main`, `.github/workflows/ci.yml` runs `swift test` on macOS and builds the `NnSwiftUIKit` scheme separately for the iOS and watchOS simulators.

When running those simulator builds locally, pass `-derivedDataPath "$(mktemp -d)"`. Don't copy CI's
`-derivedDataPath DerivedData`: it puts build output inside the package, where Xcode shows it.

`Tests/NnSwiftUIKitTests/NnErrorHandlingContextTests.swift` runs on `@MainActor`. Because `performAction` starts a `Task` and returns immediately, the tests use `waitUntil` to observe state changes and `AsyncStream` to hold actions open while checking the loading indicator. The overlap tests use separate streams to release each action independently.

`Tests/NnSwiftUIKitTests/DefaultFontSizeProviderTests.swift` compiles only on macOS. It checks that `DefaultFontSizeProvider` uses fixed point sizes per text style regardless of screen size or `useLegacyScaling`, and that custom fonts use those sizes.

## Conventions

### View Modifier Naming Convention

All public view modifiers follow a consistent pattern:
- **Internal struct**: `[Feature]ViewModifier` (e.g., `FieldAlertViewModifier`)
- **Public extension method**: Descriptive name without "nn" prefix by default
  - Example: `.singleFieldAlert(...)`, `.withNnErrorHandling(...)`
- The README mentions users can wrap these in their own extensions with "nn" prefix if desired

### File Headers
Swift source files omit file header comments.

### Access Control
- Public API uses `public` explicitly
- Internal types default to `internal` (no keyword)
- Extensions organizing private helpers use `private extension`

### Async Error Handling
When creating async action modifiers:
- Accept `hideLoadingIndicator: Bool = false` parameter
- Use `@Environment(NnErrorHandlingContext.self)` to access `NnErrorHandlingContext` when applicable
- Let context handle error presentation via `performAction`

The loading indicator stays visible until all running actions with `hideLoadingIndicator: false` finish.

## The NnSwiftUIKit Skill

The published API reference skill lives in this repo, at `Skills/nn-swift-ui-kit/`. It used to live in
`~/NobadiScripts/NnSkills/` — that path is dead, do not look for it there.

It sits here so that **the API and its documentation change in the same PR.** When they lived in
separate repos they drifted apart for months at a time: the skill went on describing an API that had
since been renamed, and nothing anywhere reported it.

### The rule

**A PR that changes the public API must also touch `Skills/`.** There is no CI workflow
enforcing this rule. If a PR changes what a documented modifier *does*, update `Skills/`
as well, including behavior changes inside a public function body.

### `plugin.json` deliberately has no `version`

`Skills/nn-swift-ui-kit/.claude-plugin/plugin.json` intentionally carries **no `version` field.** The
marketplace installs this skill from a git source and keys its cache by commit sha, so a
hand-typed version number is a second thing to remember and the exact stale-number problem this
arrangement exists to remove. Do not reintroduce it. The pinned `ref` in the marketplace manifest is
the real version marker and must be updated in the marketplace manifest for each release.

## Releasing

The skill is published through the **`nn-skills-marketplace`** marketplace
(`nikolainobadi/nn-skills-marketplace`), whose entry uses a `git-subdir` source pinned to a **release
tag** of this repo.

Because it is pinned, **doc changes ship on release, not on merge.** Merging a correction to
`Skills/` changes nothing for anyone reading the skill until the next tag. That surprises people —
it is the intended trade (docs always match a shipped version), not a bug.

Updating the entry's `ref` in the marketplace manifest is a manual cross-repo release step.
There is no tag-triggered bump workflow in this repo. Until the marketplace ref is updated,
consumers continue to receive the previously pinned release's documentation.

Release preparation is configured in `.nnex/nnex.json`: the `NnSwiftUIKit` library target
uses the repository root (`.`) and includes `Skills/nn-swift-ui-kit` as its reference skill.
