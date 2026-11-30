import CoreGraphics

/// Packs todo chips into rows that fit the widget, in order, and counts what is left over as "+N more".
enum ChipPacker {
    struct Result: Equatable {
        var rows: [[Int]]
        var hidden: Int
    }

    static let height: CGFloat = 24
    static let spacing: CGFloat = 5
    /// Circle button (20) + gap (3) + trailing padding (9).
    static let chrome: CGFloat = 32
    /// Longer titles truncate with "…".
    static let maxTextWidth: CGFloat = 140

    static func chipWidth(text: CGFloat, container: CGFloat) -> CGFloat {
        min(text, maxTextWidth, max(0, container - chrome)) + chrome
    }

    static func pack(textWidths: [CGFloat], moreWidth: (Int) -> CGFloat, in size: CGSize) -> Result {
        let maxRows = max(0, Int((size.height + spacing) / (height + spacing)))
        var rows: [[Int]] = []
        var used: [CGFloat] = []
        var next = 0

        while next < textWidths.count {
            let w = chipWidth(text: textWidths[next], container: size.width)
            if let last = rows.indices.last, used[last] + spacing + w <= size.width {
                rows[last].append(next)
                used[last] += spacing + w
            } else if rows.count < maxRows {
                rows.append([next])
                used.append(w)
            } else {
                break
            }
            next += 1
        }

        var hidden = textWidths.count - next
        guard hidden > 0, let last = rows.indices.last else { return Result(rows: rows, hidden: hidden) }

        // Make room for the "+N more" label at the end of the last row.
        while used[last] + spacing + moreWidth(hidden) > size.width, let popped = rows[last].popLast() {
            hidden += 1
            used[last] = rows[last].isEmpty ? -spacing : used[last] - spacing - chipWidth(text: textWidths[popped], container: size.width)
        }
        return Result(rows: rows, hidden: hidden)
    }
}
