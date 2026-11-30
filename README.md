# Cortex Todo

A minimal native iPhone todo app built around a dense home-screen widget.

- Widget (small, medium, large) shows open todos as compact chips; tap a circle to finish one.
- App: add, edit, complete, swipe to delete.
- Completed todos auto-archive 3 days after they are checked off.

## Build

Open `CortexTodo.xcodeproj` in Xcode 27 and run the `CortexTodo` scheme (iOS 26+). Signing uses the personal "Hikmet Duran" team; the app and widget share data through the App Group `group.com.hikmetduran.CortexTodo`.

- `CortexTodo/` app (SwiftUI)
- `CortexTodoWidget/` home-screen widget (WidgetKit, interactive)
- `Shared/` model, JSON store and widget intent, compiled into both
- `CortexTodoTests/` unit tests (`xcodebuild test -scheme CortexTodo -destination 'platform=iOS Simulator,name=iPhone 17 Pro'`)

## Design

`design/prototype.html` is a clickable HTML prototype of the widget and app. Open it in a browser.
