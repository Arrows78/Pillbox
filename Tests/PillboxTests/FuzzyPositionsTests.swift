import XCTest
@testable import Pillbox

/// The letters of a title that a search found, which the palette puts in bold.
final class FuzzyPositionsTests: XCTestCase {
    func testTheLettersAreFoundInOrder() {
        XCTAssertEqual(FuzzyMatch.positions("ab", in: "a big one"), [0, 2])
    }

    func testCaseAndAccentsDoNotMatter() {
        XCTAssertEqual(FuzzyMatch.positions("ecl", in: "Éclair"), [0, 1, 2])
        XCTAssertEqual(FuzzyMatch.positions("ÉCL", in: "eclair"), [0, 1, 2])
    }

    func testNoMatchIsNil() {
        XCTAssertNil(FuzzyMatch.positions("xyz", in: "Dictate"))
        XCTAssertNil(FuzzyMatch.positions("ba", in: "ab"))
    }

    func testAnEmptyQueryHighlightsNothing() {
        XCTAssertEqual(FuzzyMatch.positions("  ", in: "Dictate"), [])
    }

    func testPositionsAgreeWithTheScore() {
        for (q, title) in [("dic", "Dictate"), ("tgl", "Toggle microphone"), ("zz", "Dictate")] {
            XCTAssertEqual(FuzzyMatch.positions(q, in: title) != nil, FuzzyMatch.score(q, in: title) != nil, "\(q) in \(title)")
        }
    }

    func testTheHighlightMarksOnlyTheFoundLetters() {
        let marked = FuzzyMatch.highlight("Dictate", query: "dt")
        let bold = marked.runs.filter { $0.inlinePresentationIntent == .stronglyEmphasized }.map { String(marked[$0.range].characters) }
        XCTAssertEqual(bold.joined(), "Dt")
    }
}
