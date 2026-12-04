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
        .background(LinearGradient(colors: [.indigo, .purple, .orange], startPoint: .top, endPoint: .bottom))
        .ignoresSafeArea()
    }

    // Medium and large widget sizes on a 6.9" iPhone.
    private func widget(height: CGFloat) -> some View {
        TodoChipsView(todos: .samples)
            .padding(16)
            .frame(width: 364, height: height)
            .background(.background, in: .rect(cornerRadius: 26))
    }
}

extension [Todo] {
    /// Screenshot data for the app's list: open todos plus two finished yesterday.
    static var demo: [Todo] {
        let open = samples.prefix(7).map { Todo(text: $0.text) }
        let done = ["Renew gym membership", "Reply to landlord"].map { Todo(text: $0, doneAt: .now.addingTimeInterval(-86_400)) }
        return open + done
    }
}
#endif
