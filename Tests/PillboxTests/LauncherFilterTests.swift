import Foundation
import Testing
@testable import Pillbox

/// The launcher search: case-insensitive substring of the name.
@MainActor
@Suite struct LauncherFilterTests {
    @Test func blankQueryKeepsEverything() {
        #expect(LauncherFilter.filter(["Safari", "Notes"], query: "") { $0 } == ["Safari", "Notes"])
        #expect(LauncherFilter.filter(["Safari", "Notes"], query: "  ") { $0 } == ["Safari", "Notes"])
    }

    @Test func matchesAnywhereInTheNameIgnoringCase() {
        #expect(LauncherFilter.filter(["Safari", "Notes", "Sky"], query: "AF") { $0 } == ["Safari"])
        #expect(LauncherFilter.filter(["Safari", "Notes", "Sky"], query: "s") { $0 } == ["Safari", "Notes", "Sky"])
    }

    @Test func noMatchGivesNothing() {
        #expect(LauncherFilter.filter(["Safari"], query: "zzz") { $0 }.isEmpty)
    }
}
