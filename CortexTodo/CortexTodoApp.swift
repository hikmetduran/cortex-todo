import SwiftUI
import WidgetKit

@main
struct CortexTodoApp: App {
    @State private var store: TodoStore
    @Environment(\.scenePhase) private var scenePhase

    init() {
        #if DEBUG
        // Store screenshots: launch with -demo YES or -full YES to replace the todo list with sample data.
        if UserDefaults.standard.bool(forKey: "demo") { TodoFile.update { $0 = .demo } }
        if UserDefaults.standard.bool(forKey: "full") { TodoFile.update { $0 = .showcase } } // enough to fill the large widget
        #endif
        _store = State(initialValue: TodoStore())
    }

    var body: some Scene {
        WindowGroup {
            TodoListView().environment(store)
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .active: store.reload() // pick up todos checked off in the widget
            case .background: WidgetCenter.shared.reloadAllTimelines() // push any unfinished edit to the widget
            default: break
            }
        }
    }
}
