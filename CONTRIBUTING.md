# Contributing

Thanks for helping out. Cortex Todo is meant to stay small, fast and fully native, so a few guidelines:

## Before you start

- For anything bigger than a bug fix, open an issue first so we can agree on the approach.
- Keep it native: SwiftUI, WidgetKit and Apple frameworks only. Please don't add third-party dependencies.
- Prefer the smallest change that solves the problem. New settings and options need a good reason.

## Setup

1. Fork and clone the repo.
2. Copy `Config/Local.xcconfig.example` to `Config/Local.xcconfig` and set your own `DEVELOPMENT_TEAM` and `BUNDLE_ID_PREFIX`. Never commit that file. It's git-ignored. Don't set Team or Bundle Identifier in Xcode's Signing & Capabilities tab: that writes them into `project.pbxproj`.
3. Open `CortexTodo.xcodeproj` and run the `CortexTodo` scheme.

## Pull requests

- The project builds with zero warnings. Keep it that way.
- Run the tests before opening a PR:
  ```bash
  xcodebuild test -project CortexTodo.xcodeproj -scheme CortexTodo -destination 'platform=iOS Simulator,name=iPhone 17'
  ```
- `project.pbxproj` has no `DEVELOPMENT_TEAM` or bundle ID changes.
- Add or update a test when you change logic in `Shared/` (the packing or archive rules).
- For UI changes, include a screenshot in light and dark mode.
- Check that the widget still works in the small, medium and large sizes.
- Keep PRs focused: one change per PR.

## Reporting bugs

Open an issue with your iOS version, iPhone model, what you did, what you expected and what happened. A screenshot helps a lot.
