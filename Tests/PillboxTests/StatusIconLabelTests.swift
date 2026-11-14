import XCTest
@testable import Pillbox

/// What a screen reader says about the menu bar icon.
final class StatusIconLabelTests: XCTestCase {
    private func look(recording: Bool = false, timer: String? = nil, muted: Bool = false, awake: Bool = false) -> StatusIconLook {
        StatusIconLook.resolve(recording: recording, timer: timer, micMuted: muted, awake: awake)
    }

    func testAnIdleIconIsJustTheApp() {
        XCTAssertEqual(look().label, "Pillbox")
    }

    func testEveryStateSaysItselfAndNamesTheApp() {
        let labels = [look(recording: true), look(timer: "24:30"), look(muted: true), look(awake: true)].map(\.label)
        for l in labels { XCTAssertTrue(l.hasPrefix("Pillbox, "), l) }
        XCTAssertEqual(Set(labels).count, 4, "each state has its own label")
    }

    func testTheTimerLabelCarriesTheCountdown() {
        XCTAssertTrue(look(timer: "24:30").label.contains("24:30"))
    }
}
