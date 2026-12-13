import Foundation
import Testing
@testable import Pillbox

/// How a secret shows on its card, and when it goes.
@MainActor
@Suite struct ClipboardSecretDisplayTests {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private func secret(minutesAgo: Double, pinned: Bool = false) -> ClipItem {
        ClipItem(text: "sk-x", date: now.addingTimeInterval(-minutesAgo * 60), pinned: pinned, secret: true)
    }

    @Test func aKeyShowsItsPrefixAndAFixedRunOfDots() {
        #expect(ClipboardSecrets.masked("sk-proj-xxxxxxxxxxxxxxxx") == "sk-" + String(repeating: "•", count: 10))
    }

    @Test func theMaskDoesNotGiveTheLengthAway() {
        #expect(ClipboardSecrets.masked("sk-a1b2c3d4e5f6g7h8").count == ClipboardSecrets.masked("sk-" + String(repeating: "z", count: 80)).count)
    }

    @Test func aCardNumberKeepsItsLastFourDigits() {
        #expect(ClipboardSecrets.masked("4242 4242 4242 4242") == "•••• 4242")
    }

    @Test func theCountdownRunsDownFromTheDelay() {
        #expect(abs((ClipboardSecrets.remaining(secret(minutesAgo: 2), minutes: 5, now: now) ?? -1) - 180) <= 0.001)
    }

    @Test func theCountdownStopsAtZero() {
        #expect(ClipboardSecrets.remaining(secret(minutesAgo: 9), minutes: 5, now: now) == 0)
    }

    @Test func nothingExpiresForAPinnedItemAnOrdinaryOneOrAZeroDelay() {
        #expect(ClipboardSecrets.remaining(secret(minutesAgo: 1, pinned: true), minutes: 5, now: now) == nil)
        #expect(ClipboardSecrets.remaining(ClipItem(text: "hello", date: now), minutes: 5, now: now) == nil)
        #expect(ClipboardSecrets.remaining(secret(minutesAgo: 1), minutes: 0, now: now) == nil)
    }
}
