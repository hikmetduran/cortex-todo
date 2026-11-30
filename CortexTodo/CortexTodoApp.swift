import SwiftUI
import WidgetKit

@main
struct CortexTodoApp: App {
    @State private var store = TodoStore()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            TodoListView()
                .environment(store)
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
