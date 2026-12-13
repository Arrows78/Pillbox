import Foundation
import Testing
@testable import Pillbox

/// The notes still to do, and the finished ones.
@MainActor
@Suite struct NotesGroupingTests {
    private func note(_ text: String, done: Bool = false) -> Note { Note(text: text, done: done) }

    @Test func theOpenAndTheDoneNotesAreSeparatedInOrder() {
        let all = [note("a"), note("b", done: true), note("c"), note("d", done: true)]
        #expect(NotesGrouping.open(all).map(\.text) == ["a", "c"])
        #expect(NotesGrouping.done(all).map(\.text) == ["b", "d"])
    }

    @Test func everyNoteIsInExactlyOneGroup() {
        let all = [note("a"), note("b", done: true), note("c")]
        #expect(NotesGrouping.open(all).count + NotesGrouping.done(all).count == all.count)
    }

    @Test func noNoteMeansNoGroup() {
        #expect(NotesGrouping.open([]).isEmpty)
        #expect(NotesGrouping.done([]).isEmpty)
    }
}
