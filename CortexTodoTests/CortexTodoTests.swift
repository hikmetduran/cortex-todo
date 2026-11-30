import Foundation
import Testing
@testable import CortexTodo

struct ArchiveRuleTests {
    @Test func archivesExactlyThreeDaysAfterCompletion() {
        let doneAt = Date(timeIntervalSince1970: 1_000_000)
        let todo = Todo(text: "x", doneAt: doneAt)
        #expect(!todo.isArchived(at: doneAt.addingTimeInterval(Todo.archiveDelay - 1)))
        #expect(todo.isArchived(at: doneAt.addingTimeInterval(Todo.archiveDelay)))
        #expect(!Todo(text: "open").isArchived(at: .distantFuture))
    }
}

struct ChipPackerTests {
    // Each chip is 50 + 32 = 82 wide; two fit per 200pt row; 53pt tall fits two rows.
    let size = CGSize(width: 200, height: 53)

    @Test func fitsEverythingWhenThereIsRoom() {
        let r = ChipPacker.pack(textWidths: [50, 50, 50], moreWidth: { _ in 40 }, in: CGSize(width: 300, height: 300))
        #expect(r == .init(rows: [[0, 1, 2]], hidden: 0))
    }

    @Test func keepsOrderAndMakesRoomForMoreLabel() {
        let r = ChipPacker.pack(textWidths: Array(repeating: 50, count: 10), moreWidth: { _ in 40 }, in: size)
        // Rows [[0,1],[2,3]] leave 6 hidden; "+6 more" doesn't fit after chip 3, so chip 3 is hidden too.
        #expect(r == .init(rows: [[0, 1], [2]], hidden: 7))
    }

    @Test func truncatesLongTitles() {
        #expect(ChipPacker.chipWidth(text: 1000, container: 300) == ChipPacker.maxTextWidth + ChipPacker.chrome)
        #expect(ChipPacker.chipWidth(text: 1000, container: 100) == 100)
    }

    @Test func showsNothingWhenTooShortForARow() {
        let r = ChipPacker.pack(textWidths: [50], moreWidth: { _ in 40 }, in: CGSize(width: 200, height: 10))
        #expect(r == .init(rows: [], hidden: 1))
    }
}
