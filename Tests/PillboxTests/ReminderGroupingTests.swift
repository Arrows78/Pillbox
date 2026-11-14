import XCTest
@testable import Pillbox

/// The sections of the reminders list.
final class ReminderGroupingTests: XCTestCase {
    private let cal = Calendar(identifier: .gregorian)
    private func date(_ day: Int, _ hour: Int) -> Date { cal.date(from: DateComponents(year: 2026, month: 11, day: day, hour: hour))! }
    private func item(_ id: String, _ due: Date?) -> ReminderItem { ReminderItem(id: id, title: id, due: due) }

    func testEachReminderLandsInItsSection() {
        let now = date(14, 12)
        let sections = ReminderGrouping.sections([
            item("late", date(14, 9)), item("soon", date(14, 18)), item("next", date(16, 9)), item("none", nil),
        ], now: now, calendar: cal)
        XCTAssertEqual(sections.map(\.section), [.overdue, .today, .later, .undated])
        XCTAssertEqual(sections.map { $0.items.map(\.id) }, [["late"], ["soon"], ["next"], ["none"]])
    }

    func testEmptySectionsAreLeftOut() {
        let sections = ReminderGrouping.sections([item("only", date(15, 9))], now: date(14, 12), calendar: cal)
        XCTAssertEqual(sections.map(\.section), [.later])
        XCTAssertTrue(ReminderGrouping.sections([], now: date(14, 12), calendar: cal).isEmpty)
    }

    func testDatedRemindersAreSortedAndUndatedKeepTheirOrder() {
        let sections = ReminderGrouping.sections([
            item("b", date(17, 9)), item("a", date(16, 9)), item("y", nil), item("x", nil),
        ], now: date(14, 12), calendar: cal)
        XCTAssertEqual(sections[0].items.map(\.id), ["a", "b"])
        XCTAssertEqual(sections[1].items.map(\.id), ["y", "x"])
    }

    func testAReminderDueEarlierTodayIsOverdueNotToday() {
        let sections = ReminderGrouping.sections([item("morning", date(14, 8))], now: date(14, 12), calendar: cal)
        XCTAssertEqual(sections.map(\.section), [.overdue])
    }
}
