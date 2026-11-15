import XCTest
import SwiftUI
@testable import Pillbox

/// The dots a day shows in the calendar's week strip.
final class AgendaDotsTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private func event(_ id: String, _ calendar: String, _ color: Color) -> AgendaEvent {
        AgendaEvent(id: id, title: id, start: now, end: now.addingTimeInterval(3600), allDay: false, calendar: calendar, color: color, join: nil)
    }
    private func day(_ events: [AgendaEvent]) -> AgendaDay { AgendaDay(offset: 0, start: now, events: events) }

    func testADayWithNothingHasNoDot() {
        XCTAssertTrue(AgendaGrouping.dotColors(day([])).isEmpty)
    }

    func testOneCalendarIsOneDotHoweverManyEvents() {
        XCTAssertEqual(AgendaGrouping.dotColors(day([event("a", "Work", .blue), event("b", "Work", .blue), event("c", "Work", .blue)])), [.blue])
    }

    func testEachCalendarGivesItsColourInOrder() {
        XCTAssertEqual(AgendaGrouping.dotColors(day([event("a", "Work", .blue), event("b", "Home", .green)])), [.blue, .green])
    }

    func testThereAreAtMostThreeDots() {
        let events = [event("a", "A", .blue), event("b", "B", .green), event("c", "C", .red), event("d", "D", .orange)]
        XCTAssertEqual(AgendaGrouping.dotColors(day(events)).count, 3)
        XCTAssertEqual(AgendaGrouping.dotColors(day(events), limit: 2).count, 2)
    }
}
