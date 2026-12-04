#if DEBUG
import Foundation

/// Store screenshot data, loaded by the -demo and -full launch arguments.
extension [Todo] {
    /// Enough todos to fill the large widget and still show "+N more".
    static let showcase: [Todo] = samples + [
        "Vet appointment", "Sign lease renewal", "Buy batteries", "Call grandma", "Return Amazon parcel",
        "Pay parking ticket", "Update resume", "Defrost freezer", "Buy birthday card", "Clean gutters",
    ].map { Todo(text: $0) }

    /// Open todos, two finished yesterday, and an archive from last week.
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
