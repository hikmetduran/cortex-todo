import SwiftUI

struct ArchiveView: View {
    @Environment(TodoStore.self) private var store

    var body: some View {
        List {
            Section {
                ForEach(store.archived) { todo in
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Button {
                            store.toggle(todo.id)
                        } label: {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title2)
                                .foregroundStyle(.tint)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Restore \(todo.text)")

                        VStack(alignment: .leading, spacing: 2) {
                            Text(todo.text)
                                .foregroundStyle(.secondary)
                            if let doneAt = todo.doneAt {
                                Text("Done \(doneAt.formatted(date: .abbreviated, time: .omitted))")
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .swipeActions {
                        Button("Delete", systemImage: "trash", role: .destructive) { store.delete(todo.id) }
                    }
                }
            } footer: {
                if !store.archived.isEmpty {
                    Text("Tap a circle to bring a todo back. Swipe left to delete it for good.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .listStyle(.plain)
        .overlay {
            if store.archived.isEmpty {
                ContentUnavailableView("Nothing Archived", systemImage: "archivebox", description: Text("Completed todos land here 3 days after you check them off."))
            }
        }
        .navigationTitle("Archive")
    }
}
