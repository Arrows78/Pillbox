import Foundation
import Testing
@testable import Pillbox

/// The colour of a price change: green up, red down, neutral when flat.
@MainActor
@Suite struct StocksToneTests {
    @Test func toneFollowsTheSign() {
        #expect(StocksTab.tone(0.02) == Status.positive)
        #expect(StocksTab.tone(-0.02) == Status.alert)
    }

    @Test func aFlatPriceIsNeutralNotGreen() {
        #expect(StocksTab.tone(0) == Ink.mid)
    }
}
