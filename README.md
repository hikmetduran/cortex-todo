# Cortex Todo

A tiny, fully native iPhone todo app built around one idea: keep your todos on the home screen, and fit as many as possible.

<p>
  <img src="docs/widget.png" alt="Home Screen widget packing todos as chips" width="480">
  <img src="docs/app.png" alt="The app's todo list" width="200">
</p>

## Features

- **Dense widget.** Small, medium and large Home Screen widgets pack todos side by side as chips. Long titles truncate, and anything that doesn't fit shows as "+N more".
- **Tap to complete.** Tap a circle in the widget to finish a todo without opening the app.
- **Lock Screen widgets.** Rectangular, inline and circular sizes.
- **Native app.** SwiftUI with iOS 26 Liquid Glass. Add, edit inline, complete, swipe to delete.
- **Auto-archive.** Completed todos move to the archive 3 days after you check them off. Restore or delete them from there.
- **Private.** Everything stays on your device. No account, no network.

## Requirements

- Xcode 27 or later
- iOS 26 or later (iPhone, or the iOS Simulator)

## Getting started

1. Clone the repo and open `CortexTodo.xcodeproj`.
2. Set up signing with your own Apple team:
   ```bash
   cp Config/Local.xcconfig.example Config/Local.xcconfig
   ```
   Then edit `Config/Local.xcconfig`: set `DEVELOPMENT_TEAM` to your team ID and `BUNDLE_ID_PREFIX` to something you own, like `com.yourname`. This file is git-ignored. Bundle IDs and the App Group ID are derived from it, so you don't need to touch the project file. Don't set Team or Bundle Identifier in Xcode's Signing & Capabilities tab: that writes them into `project.pbxproj`.
3. Pick the `CortexTodo` scheme and run it on a simulator or your iPhone.
4. Add the widget: long-press the app icon on the Home Screen and pick a widget size.

App Groups need a paid Apple Developer account when running on a real device. In the simulator, any team works.

## Running the tests

```bash
xcodebuild test -project CortexTodo.xcodeproj -scheme CortexTodo -destination 'platform=iOS Simulator,name=iPhone 17'
```

Any iPhone simulator on iOS 26 or later works. List yours with `xcrun simctl list devices available`.

## Project structure

| Folder | What's in it |
| --- | --- |
| `CortexTodo/` | The SwiftUI app: list, archive, store |
| `CortexTodoWidget/` | The WidgetKit extension: Home Screen and Lock Screen widgets |
| `Shared/` | Code compiled into both: the `Todo` model, the JSON file store, the widget's complete intent, and the chip packing logic |
| `CortexTodoTests/` | Unit tests (Swift Testing) |
| `Config/` | Signing settings, entitlements and Info.plists |
| `design/` | The original clickable HTML prototype, and the brand mark, icon sources and guidelines (`design/brand/`) |
| `metadata/` | App Store listing, categories, age rating and privacy labels, in `asc` format |
| `goldie/`, `.argent/flows/` | App Store screenshot and preview video pipeline |

## How it works

- The app and the widget share one JSON file in an App Group container. Reads and writes go through `NSFileCoordinator`, so the two processes never overwrite each other.
- The widget measures each title and packs chips row by row (`Shared/ChipPacker.swift`), so it knows exactly how many fit and can show an accurate "+N more".
- Archiving isn't a background job: a todo counts as archived once 3 days have passed since it was completed.

## Releasing to the App Store

Everything runs from the terminal with [asc](https://github.com/rorkai/App-Store-Connect-CLI) and [goldie](https://www.npmjs.com/package/goldie). One-time setup: `brew install asc`, then `asc auth login` with an App Store Connect API key.

1. **Store assets.** Build Debug for the simulator into `.build`, then render the framed screenshots and preview video. The Debug build has hidden buttons the flows tap to load demo todos; Release has none of it.
   ```bash
   xcodebuild build -project CortexTodo.xcodeproj -scheme CortexTodo -configuration Debug -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max' -derivedDataPath .build
   export GOLDIE_CONFIG=$PWD/goldie/goldie.config.ts
   npx -y goldie@0 capture && npx -y goldie@0 frame && npx -y goldie@0 preview && npx -y goldie@0 verify
   ```
2. **Listing.** Edit `metadata/`, then push it with `asc metadata apply` and upload the assets with `asc screenshots upload` / `asc video-previews upload`.
3. **Build.** Bump `CURRENT_PROJECT_VERSION`, then archive and upload:
   ```bash
   asc xcode archive --project CortexTodo.xcodeproj --scheme CortexTodo --configuration Release --destination 'generic/platform=iOS' --archive-path .asc/artifacts/CortexTodo.xcarchive --overwrite --xcodebuild-flag=-allowProvisioningUpdates
   asc xcode export --archive-path .asc/artifacts/CortexTodo.xcarchive --export-options Config/UploadExportOptions.plist --xcodebuild-flag=-allowProvisioningUpdates --wait
   ```
   `Config/UploadExportOptions.plist` sets `method` app-store-connect and `destination` upload.
4. **Submit.** `asc validate --app APP_ID --version-id VERSION_ID`, fix what it lists, then `asc review submit --app APP_ID --version 1.0 --build-id BUILD_ID --confirm`.
   Apple can still refuse with "unfulfilled compliance requirement", which `asc validate` can't see. Check: every age rating question answered (newer ones such as `datingAndRelationships` and `sharedLocation` can stay unset), the medical device declaration (`asc web apps medical-device set --declared false`), and App Information → App Compliance on the website (China mainland asks for a security assessment and an AI content declaration).

## Contributing

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE)
