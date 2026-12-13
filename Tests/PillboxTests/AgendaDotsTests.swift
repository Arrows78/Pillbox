import Foundation
import Testing
import SwiftUI
@testable import Pillbox

/// The dots a day shows in the calendar's week strip.
@MainActor
@Suite struct AgendaDotsTests {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private func event(_ id: String, _ calendar: String, _ color: Color) -> AgendaEvent {
        AgendaEvent(id: id, title: id, start: now, end: now.addingTimeInterval(3600), allDay: false, calendar: calendar, color: color, join: nil)
    }
    private func day(_ events: [AgendaEvent]) -> AgendaDay { AgendaDay(offset: 0, start: now, events: events) }

    @Test func aDayWithNothingHasNoDot() {
        #expect(AgendaGrouping.dotColors(day([])).isEmpty)
    }

    @Test func oneCalendarIsOneDotHoweverManyEvents() {
        #expect(AgendaGrouping.dotColors(day([event("a", "Work", .blue), event("b", "Work", .blue), event("c", "Work", .blue)])) == [.blue])
    }

    @Test func eachCalendarGivesItsColourInOrder() {
        #expect(AgendaGrouping.dotColors(day([event("a", "Work", .blue), event("b", "Home", .green)])) == [.blue, .green])
    }

    @Test func thereAreAtMostThreeDots() {
        let events = [event("a", "A", .blue), event("b", "B", .green), event("c", "C", .red), event("d", "D", .orange)]
        #expect(AgendaGrouping.dotColors(day(events)).count == 3)
        #expect(AgendaGrouping.dotColors(day(events), limit: 2).count == 2)
    }
}
