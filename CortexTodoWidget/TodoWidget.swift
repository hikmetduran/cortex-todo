import SwiftUI
import UIKit
import WidgetKit

struct TodoEntry: TimelineEntry {
    let date: Date
    let todos: [Todo]
}

struct TodoProvider: TimelineProvider {
    func placeholder(in context: Context) -> TodoEntry { TodoEntry(date: .now, todos: .samples) }

    func getSnapshot(in context: Context, completion: @escaping (TodoEntry) -> Void) {
        let todos = Self.openTodos()
        completion(TodoEntry(date: .now, todos: context.isPreview && todos.isEmpty ? .samples : todos))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TodoEntry>) -> Void) {
        // The app and the toggle intent reload the widget on every change, so no scheduled refresh is needed.
        completion(Timeline(entries: [TodoEntry(date: .now, todos: Self.openTodos())], policy: .never))
    }

    static func openTodos() -> [Todo] {
        TodoFile.load().filter { !$0.isDone && !$0.text.trimmingCharacters(in: .whitespaces).isEmpty }
    }
}

struct TodoWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let todos: [Todo]

    var body: some View {
        switch family {
        case .accessoryInline:
            // Lock Screen line above the clock.
            Label(todos.isEmpty ? "All done" : "\(todos.count) · \(todos.map(\.text).joined(separator: ", "))", systemImage: "checklist")
                .containerBackground(.clear, for: .widget)
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                VStack(spacing: 0) {
                    Image(systemName: "checklist").font(.caption)
                    Text("\(todos.count)").font(.title2.bold()).monospacedDigit()
                }
            }
            .containerBackground(.clear, for: .widget)
            .accessibilityLabel("\(todos.count) open todos")
        case .accessoryRectangular:
            // Titles flow on as one text, so short todos pack in like the chips do.
            Text(todos.isEmpty ? "All done" : todos.map(\.text).joined(separator: "  ·  "))
                .font(.system(size: 14, weight: .medium))
                .lineLimit(3)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: todos.isEmpty ? .center : .topLeading)
                .containerBackground(.clear, for: .widget)
        default:
            TodoChipsView(todos: todos).containerBackground(.background, for: .widget)
        }
    }
}

@main
struct TodoWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "TodoWidget", provider: TodoProvider()) { entry in
            TodoWidgetView(todos: entry.todos)
        }
        .configurationDisplayName("Cortex Todo")
        .description("Your open todos. On the Home Screen, tap a circle to finish one.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular, .accessoryInline, .accessoryCircular])
    }
}

#Preview(as: .systemLarge) {
    TodoWidget()
} timeline: {
    TodoEntry(date: .now, todos: .samples)
}

#Preview(as: .systemMedium) {
    TodoWidget()
} timeline: {
    TodoEntry(date: .now, todos: .samples)
}

#Preview(as: .systemSmall) {
    TodoWidget()
} timeline: {
    TodoEntry(date: .now, todos: .samples)
}

#Preview(as: .accessoryRectangular) {
    TodoWidget()
} timeline: {
    TodoEntry(date: .now, todos: .samples)
}

#Preview(as: .accessoryInline) {
    TodoWidget()
} timeline: {
    TodoEntry(date: .now, todos: .samples)
}

#Preview(as: .accessoryCircular) {
    TodoWidget()
} timeline: {
    TodoEntry(date: .now, todos: .samples)
}
