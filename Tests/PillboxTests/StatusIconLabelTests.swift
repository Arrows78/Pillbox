import Foundation
import Testing
@testable import Pillbox

/// What a screen reader says about the menu bar icon.
@MainActor
@Suite struct StatusIconLabelTests {
    private func look(recording: Bool = false, timer: String? = nil, muted: Bool = false, awake: Bool = false) -> StatusIconLook {
        StatusIconLook.resolve(recording: recording, timer: timer, micMuted: muted, awake: awake)
    }

    @Test func anIdleIconIsJustTheApp() {
        #expect(look().label == "Pillbox")
    }

    @Test func everyStateSaysItselfAndNamesTheApp() {
        let labels = [look(recording: true), look(timer: "24:30"), look(muted: true), look(awake: true)].map(\.label)
        for l in labels { #expect(l.hasPrefix("Pillbox, "), Comment(rawValue: l)) }
        #expect(Set(labels).count == 4, "each state has its own label")
    }

    @Test func theTimerLabelCarriesTheCountdown() {
        #expect(look(timer: "24:30").label.contains("24:30"))
    }
}
