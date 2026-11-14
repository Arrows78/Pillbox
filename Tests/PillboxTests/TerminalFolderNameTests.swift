import XCTest
@testable import Pillbox

/// The folder a terminal tab shows.
final class TerminalFolderNameTests: XCTestCase {
    func testTheLastComponentNamesTheFolder() {
        XCTAssertEqual(TerminalSessions.folderName("/Users/me/Labs/Pillbox", home: "/Users/me"), "Pillbox")
    }

    func testTheHomeFolderIsATilde() {
        XCTAssertEqual(TerminalSessions.folderName("/Users/me", home: "/Users/me"), "~")
    }

    func testTheRootIsASlash() {
        XCTAssertEqual(TerminalSessions.folderName("/", home: "/Users/me"), "/")
    }

    func testAFolderNamedLikeTheHomeButElsewhereKeepsItsName() {
        XCTAssertEqual(TerminalSessions.folderName("/tmp/me", home: "/Users/me"), "me")
    }
}
