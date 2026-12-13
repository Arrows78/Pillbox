import Foundation
import Testing
@testable import Pillbox

/// The folder a terminal tab shows.
@MainActor
@Suite struct TerminalFolderNameTests {
    @Test func theLastComponentNamesTheFolder() {
        #expect(TerminalSessions.folderName("/Users/me/Labs/Pillbox", home: "/Users/me") == "Pillbox")
    }

    @Test func theHomeFolderIsATilde() {
        #expect(TerminalSessions.folderName("/Users/me", home: "/Users/me") == "~")
    }

    @Test func theRootIsASlash() {
        #expect(TerminalSessions.folderName("/", home: "/Users/me") == "/")
    }

    @Test func aFolderNamedLikeTheHomeButElsewhereKeepsItsName() {
        #expect(TerminalSessions.folderName("/tmp/me", home: "/Users/me") == "me")
    }
}
