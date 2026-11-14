import XCTest
@testable import Pillbox

/// The colour of a price change: green up, red down, neutral when flat.
@MainActor
final class StocksToneTests: XCTestCase {
    func testToneFollowsTheSign() {
        XCTAssertEqual(StocksTab.tone(0.02), Status.positive)
        XCTAssertEqual(StocksTab.tone(-0.02), Status.alert)
    }

    func testAFlatPriceIsNeutralNotGreen() {
        XCTAssertEqual(StocksTab.tone(0), Ink.mid)
    }
}
