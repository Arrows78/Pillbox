import XCTest
@testable import Pillbox

/// The colour of a gauge: its own until 80 %, orange from 80 %, red from 90 %.
final class LoadToneTests: XCTestCase {
    func testBelowTheWarningKeepsTheBaseColour() {
        XCTAssertEqual(Load.tone(0, base: Status.positive), Status.positive)
        XCTAssertEqual(Load.tone(0.79, base: Status.positive), Status.positive)
    }

    func testTheThresholdsAreInclusive() {
        XCTAssertEqual(Load.tone(0.8, base: Status.positive), Status.caution)
        XCTAssertEqual(Load.tone(0.89, base: Status.positive), Status.caution)
        XCTAssertEqual(Load.tone(0.9, base: Status.positive), Status.alert)
        XCTAssertEqual(Load.tone(1, base: Status.positive), Status.alert)
    }

    func testAScreenReaderHearsWhenItIsHigh() {
        XCTAssertEqual(Load.spoken(0.5), "")
        XCTAssertFalse(Load.spoken(0.85).isEmpty)
        XCTAssertNotEqual(Load.spoken(0.85), Load.spoken(0.95))
    }
}
