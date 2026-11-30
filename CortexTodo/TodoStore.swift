import Observation
import SwiftUI
import WidgetKit

@Observable
@MainActor
final class TodoStore {
    // Drop blank rows left behind if the app was killed mid-edit; nothing is focused at launch.
    private(set) var todos: [Todo] = TodoFile.update { $0.removeAll { $0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty } }

    var open: [Todo] { todos.filter { !$0.isDone } }
    var completed: [Todo] { done.filter { !$0.isArchived() } }
    var archived: [Todo] { done.filter { $0.isArchived() } }
    private var done: [Todo] { todos.filter(\.isDone).sorted { $0.doneAt! > $1.doneAt! } }

    func reload() { todos = TodoFile.load() }

    func todo(_ id: UUID) -> Todo? { todos.first { $0.id == id } }

    func add() -> UUID {
        let todo = Todo(text: "")
        mutate(reloadWidget: false) { $0.append(todo) }
        return todo.id
    }

    func toggle(_ id: UUID) {
        mutate { todos in
            guard let i = todos.firstIndex(where: { $0.id == id }) else { return }
            todos[i].doneAt = todos[i].isDone ? nil : .now
        }
    }

    /// Saved on every keystroke; the widget refreshes when editing ends.
    func setText(_ text: String, for id: UUID) {
        mutate(reloadWidget: false, animated: false) { todos in
            guard let i = todos.firstIndex(where: { $0.id == id }) else { return }
            todos[i].text = text
        }
    }

    /// Called when a row loses focus: empty todos are dropped, like Reminders.
    func endEditing(_ id: UUID) {
        mutate { todos in
            guard let i = todos.firstIndex(where: { $0.id == id }) else { return }
            if todos[i].text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { todos.remove(at: i) }
        }
    }

    func delete(_ id: UUID) {
        mutate { $0.removeAll { $0.id == id } }
    }

    private func mutate(reloadWidget: Bool = true, animated: Bool = true, _ change: (inout [Todo]) -> Void) {
        let updated = TodoFile.update(change)
        withAnimation(animated ? .default : nil) { todos = updated }
        if reloadWidget { WidgetCenter.shared.reloadAllTimelines() }
    }
}
