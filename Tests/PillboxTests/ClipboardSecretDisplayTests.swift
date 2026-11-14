import XCTest
@testable import Pillbox

/// How a secret shows on its card, and when it goes.
final class ClipboardSecretDisplayTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private func secret(minutesAgo: Double, pinned: Bool = false) -> ClipItem {
        ClipItem(text: "sk-x", date: now.addingTimeInterval(-minutesAgo * 60), pinned: pinned, secret: true)
    }

    func testAKeyShowsItsPrefixAndAFixedRunOfDots() {
        XCTAssertEqual(ClipboardSecrets.masked("sk-proj-xxxxxxxxxxxxxxxx"), "sk-" + String(repeating: "•", count: 10))
    }

    func testTheMaskDoesNotGiveTheLengthAway() {
        XCTAssertEqual(ClipboardSecrets.masked("sk-a1b2c3d4e5f6g7h8").count, ClipboardSecrets.masked("sk-" + String(repeating: "z", count: 80)).count)
    }

    func testACardNumberKeepsItsLastFourDigits() {
        XCTAssertEqual(ClipboardSecrets.masked("4242 4242 4242 4242"), "•••• 4242")
    }

    func testTheCountdownRunsDownFromTheDelay() {
        XCTAssertEqual(ClipboardSecrets.remaining(secret(minutesAgo: 2), minutes: 5, now: now) ?? -1, 180, accuracy: 0.001)
    }

    func testTheCountdownStopsAtZero() {
        XCTAssertEqual(ClipboardSecrets.remaining(secret(minutesAgo: 9), minutes: 5, now: now), 0)
    }

    func testNothingExpiresForAPinnedItemAnOrdinaryOneOrAZeroDelay() {
        XCTAssertNil(ClipboardSecrets.remaining(secret(minutesAgo: 1, pinned: true), minutes: 5, now: now))
        XCTAssertNil(ClipboardSecrets.remaining(ClipItem(text: "hello", date: now), minutes: 5, now: now))
        XCTAssertNil(ClipboardSecrets.remaining(secret(minutesAgo: 1), minutes: 0, now: now))
    }
}
