import SwiftUI
import WidgetKit

@main
struct CortexTodoApp: App {
    @State private var store: TodoStore
    @Environment(\.scenePhase) private var scenePhase

    init() {
        #if DEBUG
        // App Store screenshots: scripts/screenshots.sh launches with -demo YES, which replaces the todo list.
        if UserDefaults.standard.bool(forKey: "demo") { TodoFile.update { $0 = .demo } }
        #endif
        _store = State(initialValue: TodoStore())
    }

    var body: some Scene {
        WindowGroup {
            #if DEBUG
            if UserDefaults.standard.bool(forKey: "showcase") { WidgetShowcase() } else { list }
            #else
            list
            #endif
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .active: store.reload() // pick up todos checked off in the widget
            case .background: WidgetCenter.shared.reloadAllTimelines() // push any unfinished edit to the widget
            default: break
            }
        }
    }

    private var list: some View { TodoListView().environment(store) }
}
