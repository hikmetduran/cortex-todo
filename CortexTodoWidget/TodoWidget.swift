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
            chips.containerBackground(.background, for: .widget)
        }
    }

    @ViewBuilder private var chips: some View {
        if todos.isEmpty {
            Text("Nothing to do")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            GeometryReader { geo in
                let widths = todos.map { ChipMetrics.textWidth($0.text) }
                let packed = ChipPacker.pack(textWidths: widths, moreWidth: ChipMetrics.moreWidth, in: geo.size)
                VStack(alignment: .leading, spacing: ChipPacker.spacing) {
                    ForEach(packed.rows.indices, id: \.self) { row in
                        HStack(spacing: ChipPacker.spacing) {
                            ForEach(packed.rows[row], id: \.self) { i in
                                TodoChip(todo: todos[i], width: ChipPacker.chipWidth(text: widths[i], container: geo.size.width))
                            }
                            if row == packed.rows.count - 1, packed.hidden > 0 {
                                Text("+\(packed.hidden) more")
                                    .font(.system(size: ChipMetrics.moreFontSize))
                                    .foregroundStyle(.secondary)
                                    .fixedSize()
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
        }
    }
}

struct TodoChip: View {
    let todo: Todo
    let width: CGFloat

    var body: some View {
        HStack(spacing: 3) {
            Button(intent: CompleteTodoIntent(id: todo.id)) {
                Image(systemName: "circle")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .widgetAccentable()
                    .frame(width: 20, height: ChipPacker.height)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Complete \(todo.text)")

            Text(todo.text)
                .font(.system(size: ChipMetrics.fontSize))
                .lineLimit(1)
        }
        .padding(.trailing, 9)
        .frame(width: width, height: ChipPacker.height, alignment: .leading)
        .background(.fill.tertiary, in: .capsule)
    }
}

/// Text measurement for packing; must use the same fonts the chips render with.
enum ChipMetrics {
    static let fontSize: CGFloat = 13
    static let moreFontSize: CGFloat = 12

    static func textWidth(_ text: String) -> CGFloat {
        measure(text, size: fontSize) + 1 // 1pt slack so a title that fits never truncates
    }

    static func moreWidth(_ hidden: Int) -> CGFloat {
        measure("+\(hidden) more", size: moreFontSize) + 2
    }

    private static func measure(_ text: String, size: CGFloat) -> CGFloat {
        (text as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size)]).width.rounded(.up)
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

extension [Todo] {
    static let samples: [Todo] = [
        "Call dentist", "Buy oat milk", "Pay electricity bill", "Return library books", "Email Ayşe about Friday",
        "Renew passport", "Pick up dry cleaning", "Book flights for February", "Fix bike tire", "Water plants",
        "Send invoice #214", "Car service on Thursday", "Order printer ink", "Back up laptop", "Plan mom's birthday",
        "Cancel unused subscription", "Gym 7am",
    ].map { Todo(text: $0) }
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
