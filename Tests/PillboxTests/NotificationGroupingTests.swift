import XCTest
@testable import Pillbox

/// Notifications grouped by app, and hidden locally.
final class NotificationGroupingTests: XCTestCase {
    private func note(_ id: Int64, _ app: String) -> NotificationItem {
        NotificationItem(id: id, app: app, title: "t", body: "b", date: Date())
    }

    func testGroupsKeepTheOrderOfTheMostRecentAppFirst() {
        let groups = NotificationsTab.groups([note(1, "slack"), note(2, "mail"), note(3, "slack")])
        XCTAssertEqual(groups.map(\.app), ["slack", "mail"])
        XCTAssertEqual(groups[0].items.map(\.id), [1, 3])
    }

    func testNoNotificationMakesNoGroup() {
        XCTAssertTrue(NotificationsTab.groups([]).isEmpty)
    }
}
