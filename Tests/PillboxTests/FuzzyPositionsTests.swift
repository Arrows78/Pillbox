import Foundation
import Testing
@testable import Pillbox

/// The letters of a title that a search found, which the palette puts in bold.
@MainActor
@Suite struct FuzzyPositionsTests {
    @Test func theLettersAreFoundInOrder() {
        #expect(FuzzyMatch.positions("ab", in: "a big one") == [0, 2])
    }

    @Test func caseAndAccentsDoNotMatter() {
        #expect(FuzzyMatch.positions("ecl", in: "Éclair") == [0, 1, 2])
        #expect(FuzzyMatch.positions("ÉCL", in: "eclair") == [0, 1, 2])
    }

    @Test func noMatchIsNil() {
        #expect(FuzzyMatch.positions("xyz", in: "Dictate") == nil)
        #expect(FuzzyMatch.positions("ba", in: "ab") == nil)
    }

    @Test func anEmptyQueryHighlightsNothing() {
        #expect(FuzzyMatch.positions("  ", in: "Dictate") == [])
    }

    @Test func positionsAgreeWithTheScore() {
        for (q, title) in [("dic", "Dictate"), ("tgl", "Toggle microphone"), ("zz", "Dictate")] {
            #expect((FuzzyMatch.positions(q, in: title) != nil) == (FuzzyMatch.score(q, in: title) != nil), "\(q) in \(title)")
        }
    }

    @Test func theHighlightMarksOnlyTheFoundLetters() {
        let marked = FuzzyMatch.highlight("Dictate", query: "dt")
        let bold = marked.runs.filter { $0.inlinePresentationIntent == .stronglyEmphasized }.map { String(marked[$0.range].characters) }
        #expect(bold.joined() == "Dt")
    }
}
