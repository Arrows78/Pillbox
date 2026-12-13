import Foundation
import Testing
@testable import Pillbox

/// Notifications grouped by app, and hidden locally.
@MainActor
@Suite struct NotificationGroupingTests {
    private func note(_ id: Int64, _ app: String) -> NotificationItem {
        NotificationItem(id: id, app: app, title: "t", body: "b", date: Date())
    }

    @Test func groupsKeepTheOrderOfTheMostRecentAppFirst() {
        let groups = NotificationsTab.groups([note(1, "slack"), note(2, "mail"), note(3, "slack")])
        #expect(groups.map(\.app) == ["slack", "mail"])
        #expect(groups[0].items.map(\.id) == [1, 3])
    }

    @Test func noNotificationMakesNoGroup() {
        #expect(NotificationsTab.groups([]).isEmpty)
    }
}
