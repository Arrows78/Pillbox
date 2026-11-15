import XCTest
@testable import Pillbox

/// The notes still to do, and the finished ones.
final class NotesGroupingTests: XCTestCase {
    private func note(_ text: String, done: Bool = false) -> Note { Note(text: text, done: done) }

    func testTheOpenAndTheDoneNotesAreSeparatedInOrder() {
        let all = [note("a"), note("b", done: true), note("c"), note("d", done: true)]
        XCTAssertEqual(NotesGrouping.open(all).map(\.text), ["a", "c"])
        XCTAssertEqual(NotesGrouping.done(all).map(\.text), ["b", "d"])
    }

    func testEveryNoteIsInExactlyOneGroup() {
        let all = [note("a"), note("b", done: true), note("c")]
        XCTAssertEqual(NotesGrouping.open(all).count + NotesGrouping.done(all).count, all.count)
    }

    func testNoNoteMeansNoGroup() {
        XCTAssertTrue(NotesGrouping.open([]).isEmpty)
        XCTAssertTrue(NotesGrouping.done([]).isEmpty)
    }
}
