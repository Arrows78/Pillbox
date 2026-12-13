import Foundation
import Testing
@testable import Pillbox

/// The summary under the clock on Home.
@MainActor
@Suite struct TodayGlanceTests {
    private let cal = Calendar(identifier: .gregorian)
    private func date(_ day: Int, _ hour: Int) -> Date { cal.date(from: DateComponents(year: 2026, month: 11, day: day, hour: hour))! }
    private func item(_ id: String, _ due: Date?) -> ReminderItem { ReminderItem(id: id, title: id, due: due) }
    private let now = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2026, month: 11, day: 14, hour: 12))!

    @Test func nothingToSayMeansNoChip() {
        #expect(TodayGlance.chips(reminders: [], notifications: 0, usage: nil, now: now, calendar: cal).isEmpty)
    }

    @Test func anOverdueReminderComesBeforeTodaysAndHidesThem() {
        let chips = TodayGlance.chips(reminders: [item("late", date(14, 9)), item("soon", date(14, 18))], notifications: 0, usage: nil, now: now, calendar: cal)
        #expect(chips.map(\.tab) == [.reminders])
        #expect(chips[0].tone == Status.alert)
    }

    @Test func todaysRemindersShowWhenNothingIsLate() {
        let chips = TodayGlance.chips(reminders: [item("soon", date(14, 18)), item("later", date(16, 9))], notifications: 0, usage: nil, now: now, calendar: cal)
        #expect(chips.map(\.tab) == [.reminders])
        #expect(chips[0].tone != Status.alert)
    }

    @Test func notificationsAreCounted() {
        let chips = TodayGlance.chips(reminders: [], notifications: 5, usage: nil, now: now, calendar: cal)
        #expect(chips.map(\.tab) == [.notifications])
        #expect(chips[0].value == "5")
    }

    @Test func theUsageTakesTheColourOfHowFullItIs() {
        #expect(TodayGlance.chips(reminders: [], notifications: 0, usage: 95, now: now, calendar: cal)[0].tone != TodayGlance.chips(reminders: [], notifications: 0, usage: 20, now: now, calendar: cal)[0].tone)
        #expect(TodayGlance.chips(reminders: [], notifications: 0, usage: 95, now: now, calendar: cal)[0].tone == Status.alert)
        #expect(TodayGlance.chips(reminders: [], notifications: 0, usage: 72.4, now: now, calendar: cal)[0].value == "72 %")
    }

    @Test func theOrderIsRemindersNotificationsUsage() {
        let chips = TodayGlance.chips(reminders: [item("late", date(14, 9))], notifications: 2, usage: 50, now: now, calendar: cal)
        #expect(chips.map(\.tab) == [.reminders, .notifications, .ai])
    }
}
