import AppIntents
import Foundation

struct Todo: Codable, Identifiable, Hashable, Sendable {
    var id = UUID()
    var text: String
    var createdAt = Date()
    var doneAt: Date?

    static let archiveDelay: TimeInterval = 3 * 24 * 60 * 60

    var isDone: Bool { doneAt != nil }
    var archiveDate: Date? { doneAt?.addingTimeInterval(Self.archiveDelay) }
    func isArchived(at now: Date = .now) -> Bool { archiveDate.map { now >= $0 } ?? false }
}

/// The todo list lives in one JSON file in the App Group container, shared by the app and the widget.
enum TodoFile {
    /// Set by APP_GROUP_ID in Config/Signing.xcconfig, through each target's Info.plist.
    static let appGroup = Bundle.main.object(forInfoDictionaryKey: "AppGroupID") as? String ?? ""

    static var url: URL {
        // shortcut: without the App Group entitlement this falls back to app-private storage and the widget sees nothing; fix signing if that happens.
        let dir = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup) ?? URL.documentsDirectory
        return dir.appending(path: "todos.json")
    }

    static func load() -> [Todo] {
        var todos: [Todo] = []
        var error: NSError?
        NSFileCoordinator().coordinate(readingItemAt: url, options: [], error: &error) { todos = read($0) }
        return todos
    }

    /// Read-modify-write under a file coordinator, so the app and the widget never overwrite each other's changes.
    @discardableResult
    static func update(_ change: (inout [Todo]) -> Void) -> [Todo] {
        var todos: [Todo] = []
        var error: NSError?
        NSFileCoordinator().coordinate(writingItemAt: url, options: .forMerging, error: &error) { url in
            todos = read(url)
            change(&todos)
            do {
                try JSONEncoder().encode(todos).write(to: url, options: .atomic)
            } catch {
                print("CortexTodo: could not save todos: \(error)")
            }
        }
        return todos
    }

    private static func read(_ url: URL) -> [Todo] {
        guard let data = try? Data(contentsOf: url) else { return [] }
        do {
            return try JSONDecoder().decode([Todo].self, from: data)
        } catch {
            // Keep the unreadable file aside so the next save can't silently wipe the list.
            let backup = url.deletingLastPathComponent().appending(path: "todos-unreadable-\(Int(Date().timeIntervalSince1970)).json")
            try? FileManager.default.moveItem(at: url, to: backup)
            return []
        }
    }
}

/// Runs when a circle is tapped in the widget. WidgetKit reloads the widget after it finishes.
/// Complete-only, so a double tap or a stale widget can never reopen a finished todo.
struct CompleteTodoIntent: AppIntent {
    static let title: LocalizedStringResource = "Complete Todo"
    static let isDiscoverable = false

    @Parameter(title: "Todo ID") var id: String

    init() {}
    init(id: UUID) { self.id = id.uuidString }

    func perform() async throws -> some IntentResult {
        TodoFile.update { todos in
            guard let i = todos.firstIndex(where: { $0.id.uuidString == id }), !todos[i].isDone else { return }
            todos[i].doneAt = .now
        }
        return .result()
    }
}
