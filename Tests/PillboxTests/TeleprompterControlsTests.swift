import XCTest
@testable import Pillbox

/// When the teleprompter's controls show.
final class TeleprompterControlsTests: XCTestCase {
    func testTheyStepAsideWhileTheScriptRunsAndThePointerIsAway() {
        XCTAssertFalse(Teleprompter.controlsVisible(running: true, hovering: false, editing: false))
    }

    func testThePointerBringsThemBack() {
        XCTAssertTrue(Teleprompter.controlsVisible(running: true, hovering: true, editing: false))
    }

    func testTheyShowWhenPaused() {
        XCTAssertTrue(Teleprompter.controlsVisible(running: false, hovering: false, editing: false))
    }

    func testTheyAlwaysShowWhileEditing() {
        XCTAssertTrue(Teleprompter.controlsVisible(running: true, hovering: false, editing: true))
    }
}
