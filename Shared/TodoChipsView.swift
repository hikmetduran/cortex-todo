import SwiftUI
import UIKit
import WidgetKit

/// The Home Screen widget's chip layout. In Shared so the app's screenshot showcase renders the real thing.
struct TodoChipsView: View {
    let todos: [Todo]

    var body: some View {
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

extension [Todo] {
    static let samples: [Todo] = [
        "Call dentist", "Buy oat milk", "Pay electricity bill", "Return library books", "Email Ayşe about Friday",
        "Renew passport", "Pick up dry cleaning", "Book flights for February", "Fix bike tire", "Water plants",
        "Send invoice #214", "Car service on Thursday", "Order printer ink", "Back up laptop", "Plan mom's birthday",
        "Cancel unused subscription", "Gym 7am",
    ].map { Todo(text: $0) }
}
