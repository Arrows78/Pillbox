import Foundation
import Testing
@testable import Pillbox

/// When the teleprompter's controls show.
@MainActor
@Suite struct TeleprompterControlsTests {
    @Test func theyStepAsideWhileTheScriptRunsAndThePointerIsAway() {
        #expect(!Teleprompter.controlsVisible(running: true, hovering: false, editing: false))
    }

    @Test func thePointerBringsThemBack() {
        #expect(Teleprompter.controlsVisible(running: true, hovering: true, editing: false))
    }

    @Test func theyShowWhenPaused() {
        #expect(Teleprompter.controlsVisible(running: false, hovering: false, editing: false))
    }

    @Test func theyAlwaysShowWhileEditing() {
        #expect(Teleprompter.controlsVisible(running: true, hovering: false, editing: true))
    }
}
