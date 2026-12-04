#if DEBUG
import SwiftUI

/// App Store screenshot of the widgets on a Home Screen-like wallpaper. Screenshots can't place a real widget on the Home Screen.
/// Shown when the app is launched with -showcase YES (scripts/screenshots.sh).
struct WidgetShowcase: View {
    var body: some View {
        VStack(spacing: 28) {
            widget(height: 170)
            widget(height: 382)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // Brand ink wallpaper (design/brand/GUIDELINES.md), so the widgets read clearly inside the marigold store frame.
        .background(LinearGradient(colors: [Color(red: 0.24, green: 0.22, blue: 0.19), Color(red: 0.11, green: 0.106, blue: 0.086)], startPoint: .top, endPoint: .bottom))
        .ignoresSafeArea()
    }

    // Medium and large widget sizes on a 6.9" iPhone.
    private func widget(height: CGFloat) -> some View {
        TodoChipsView(todos: .showcase)
            .padding(16)
            .frame(width: 364, height: height)
            .background(.background, in: .rect(cornerRadius: 26))
    }
}

extension [Todo] {
    /// Enough todos to fill the large widget and still show "+N more".
    static let showcase: [Todo] = samples + [
        "Vet appointment", "Sign lease renewal", "Buy batteries", "Call grandma", "Return Amazon parcel",
        "Pay parking ticket", "Update resume", "Defrost freezer", "Buy birthday card", "Clean gutters",
    ].map { Todo(text: $0) }

    /// Screenshot data: open todos, two finished yesterday, and an archive from last week.
    static var demo: [Todo] {
        let day: TimeInterval = 86_400
        let open = samples.prefix(7).map { Todo(text: $0.text) }
        let done = ["Renew gym membership", "Reply to landlord"].map { Todo(text: $0, doneAt: .now.addingTimeInterval(-day)) }
        let archived = ["Book car service", "Buy running shoes", "Send tax documents", "Cancel trial", "Pick up prescription", "Mail birthday card"]
            .enumerated().map { Todo(text: $1, doneAt: .now.addingTimeInterval(-day * Double(4 + $0))) }
        return open + done + archived
    }
}
#endif
