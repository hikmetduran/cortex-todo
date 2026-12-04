import SwiftUI

struct TodoListView: View {
    @Environment(TodoStore.self) private var store
    @FocusState private var focused: UUID?
    /// A new row focuses itself once it is on screen; focusing it before it exists silently fails.
    @State private var autoFocus: UUID?

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                List {
                    Section {
                        ForEach(store.open) { todo in
                            TodoRow(todo: todo, focused: $focused) { submit(todo, proxy) }
                                .task {
                                    guard autoFocus == todo.id else { return }
                                    autoFocus = nil
                                    focused = todo.id
                                }
                        }
                    }
                    if !store.completed.isEmpty {
                        Section {
                            ForEach(store.completed) { todo in
                                TodoRow(todo: todo, focused: $focused) { focused = nil }
                            }
                        } header: {
                            Text("Completed")
                        } footer: {
                            Text("Completed todos move to the archive 3 days after you check them off.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .listStyle(.plain)
                .overlay {
                    if store.open.isEmpty && store.completed.isEmpty {
                        ContentUnavailableView("No Todos", systemImage: "checklist", description: Text("Tap New Todo to add one."))
                    }
                }
                .navigationTitle("Todos")
                .toolbar {
                    if focused != nil {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Done", systemImage: "checkmark") { focused = nil }
                        }
                    } else {
                        ToolbarItem(placement: .topBarTrailing) {
                            NavigationLink {
                                ArchiveView()
                            } label: {
                                Label("Archive", systemImage: "archivebox")
                            }
                        }
                    }
                    ToolbarItem(placement: .bottomBar) {
                        Button { add(proxy) } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "plus.circle.fill")
                                Text("New Todo")
                            }
                            .fontWeight(.semibold)
                            .foregroundStyle(.tint)
                        }
                    }
                    ToolbarSpacer(.flexible, placement: .bottomBar)
                }
                .onChange(of: focused) { old, _ in
                    if let old { store.endEditing(old) }
                }
            }
        }
        .frame(maxWidth: 720) // readable column on iPad; no effect on iPhone
    }

    private func add(_ proxy: ScrollViewProxy) {
        let id = store.add()
        autoFocus = id
        Task { proxy.scrollTo(id, anchor: .bottom) } // next update, once the row is in the list
    }

    /// Return on a filled last row starts the next todo; otherwise it closes the keyboard.
    private func submit(_ todo: Todo, _ proxy: ScrollViewProxy) {
        let isLast = store.open.last?.id == todo.id
        let hasText = !(store.todo(todo.id)?.text.trimmingCharacters(in: .whitespaces).isEmpty ?? true)
        if isLast && hasText { add(proxy) } else { focused = nil }
    }
}

struct TodoRow: View {
    @Environment(TodoStore.self) private var store
    let todo: Todo
    var focused: FocusState<UUID?>.Binding
    var onReturn: () -> Void

    /// Shows the tapped state in place for a moment before the row moves sections, like Reminders.
    @State private var pending = false
    private var shownDone: Bool { todo.isDone != pending }
    /// Local copy the text field edits, so typing never round-trips through the store mid-keystroke.
    @State private var draft: String

    init(todo: Todo, focused: FocusState<UUID?>.Binding, onReturn: @escaping () -> Void) {
        self.todo = todo
        self.focused = focused
        self.onReturn = onReturn
        _draft = State(initialValue: todo.text)
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Button(action: toggle) {
                Image(systemName: shownDone ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(shownDone ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(todo.isDone ? "Mark \(todo.text) as not done" : "Complete \(todo.text)")
            .sensoryFeedback(.success, trigger: pending) { _, isPending in isPending && !todo.isDone }

            VStack(alignment: .leading, spacing: 2) {
                // Multi-line so long titles wrap; Return is caught in the binding instead of inserting a newline.
                TextField("New Todo", text: $draft, axis: .vertical)
                    .focused(focused, equals: todo.id)
                    .foregroundStyle(shownDone ? .secondary : .primary)
                    .onChange(of: draft) { _, new in
                        guard new.contains(where: \.isNewline) else { return store.setText(new, for: todo.id) }
                        draft = new.filter { !$0.isNewline }
                        store.setText(draft, for: todo.id)
                        onReturn()
                    }
                if let archiveDate = todo.archiveDate {
                    Text("Archives \(archiveDate.formatted(.relative(presentation: .named)))")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .swipeActions {
            Button("Delete", systemImage: "trash", role: .destructive) { store.delete(todo.id) }
        }
    }

    private func toggle() {
        guard !pending else { return }
        pending = true
        Task {
            try? await Task.sleep(for: .milliseconds(350))
            store.toggle(todo.id)
            pending = false
        }
    }
}

#Preview {
    TodoListView().environment(TodoStore())
}
