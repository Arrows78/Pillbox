import XCTest
import SwiftUI
@testable import Pillbox

/// The event going on, and where the "now" line goes in a day's list.
final class AgendaNowTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private func event(_ id: String, from start: Double, to end: Double, allDay: Bool = false) -> AgendaEvent {
        AgendaEvent(id: id, title: id, start: now.addingTimeInterval(start * 60), end: now.addingTimeInterval(end * 60), allDay: allDay, calendar: "c", color: .blue, join: nil)
    }

    func testAnEventIsCurrentBetweenItsStartAndItsEnd() {
        XCTAssertTrue(AgendaGrouping.isCurrent(event("a", from: -10, to: 20), now: now))
        XCTAssertTrue(AgendaGrouping.isCurrent(event("start", from: 0, to: 30), now: now))
        XCTAssertFalse(AgendaGrouping.isCurrent(event("end", from: -30, to: 0), now: now))
        XCTAssertFalse(AgendaGrouping.isCurrent(event("later", from: 5, to: 30), now: now))
    }

    func testAnAllDayEventIsNeverCurrent() {
        XCTAssertFalse(AgendaGrouping.isCurrent(event("day", from: -600, to: 600, allDay: true), now: now))
    }

    func testTheLineGoesBeforeTheFirstEventThatHasNotEnded() {
        let events = [event("all", from: -600, to: 600, allDay: true), event("past", from: -90, to: -60), event("now", from: -10, to: 20), event("next", from: 40, to: 70)]
        XCTAssertEqual(AgendaGrouping.nowLineIndex(in: events, now: now), 2)
    }

    func testTheLineGoesAtTheEndWhenEverythingIsOver() {
        let events = [event("a", from: -120, to: -90), event("b", from: -60, to: -30)]
        XCTAssertEqual(AgendaGrouping.nowLineIndex(in: events, now: now), 2)
    }

    func testTheLineGoesFirstWhenNothingHasStarted() {
        XCTAssertEqual(AgendaGrouping.nowLineIndex(in: [event("a", from: 30, to: 60)], now: now), 0)
    }

    func testNoTimedEventMeansNoLine() {
        XCTAssertNil(AgendaGrouping.nowLineIndex(in: [event("day", from: -600, to: 600, allDay: true)], now: now))
        XCTAssertNil(AgendaGrouping.nowLineIndex(in: [], now: now))
    }
}
