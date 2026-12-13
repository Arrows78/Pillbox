import Foundation
import Testing
@testable import Pillbox

/// The colour of a gauge: its own until 80 %, orange from 80 %, red from 90 %.
@MainActor
@Suite struct LoadToneTests {
    @Test func belowTheWarningKeepsTheBaseColour() {
        #expect(Load.tone(0, base: Status.positive) == Status.positive)
        #expect(Load.tone(0.79, base: Status.positive) == Status.positive)
    }

    @Test func theThresholdsAreInclusive() {
        #expect(Load.tone(0.8, base: Status.positive) == Status.caution)
        #expect(Load.tone(0.89, base: Status.positive) == Status.caution)
        #expect(Load.tone(0.9, base: Status.positive) == Status.alert)
        #expect(Load.tone(1, base: Status.positive) == Status.alert)
    }

    @Test func aScreenReaderHearsWhenItIsHigh() {
        #expect(Load.spoken(0.5) == "")
        #expect(!Load.spoken(0.85).isEmpty)
        #expect(Load.spoken(0.85) != Load.spoken(0.95))
    }
}
