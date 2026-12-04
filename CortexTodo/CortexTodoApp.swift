import SwiftUI
import WidgetKit

@main
struct CortexTodoApp: App {
    @State private var store: TodoStore
    @Environment(\.scenePhase) private var scenePhase
    #if DEBUG
    @State private var showcase = UserDefaults.standard.bool(forKey: "showcase")
    #endif

    init() {
        #if DEBUG
        // App Store screenshots: scripts/screenshots.sh launches with -demo YES, which replaces the todo list.
        // goldie can't pass launch arguments, so its flows tap the invisible buttons below instead.
        if UserDefaults.standard.bool(forKey: "demo") { TodoFile.update { $0 = .demo } }
        #endif
        _store = State(initialValue: TodoStore())
    }

    var body: some Scene {
        WindowGroup {
            #if DEBUG
            if showcase {
                WidgetShowcase()
            } else {
                list.overlay(alignment: .topLeading) {
                    // Invisible, but tappable and in the accessibility tree, for goldie's flows (.argent/flows/store-*).
                    HStack {
                        Button("Load demo todos") { TodoFile.update { $0 = .demo }; store.reload() }
                        Button("Show widget showcase") { TodoFile.update { $0 = .demo }; showcase = true }
                    }
                    .foregroundStyle(.clear)
                }
            }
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
