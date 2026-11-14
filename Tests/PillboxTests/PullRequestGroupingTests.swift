import XCTest
@testable import Pillbox

/// Pull requests grouped by repository, in the order each repository first appears.
@MainActor
final class PullRequestGroupingTests: XCTestCase {
    private func pr(_ repo: String, _ n: Int) -> PullRequest {
        PullRequest(title: "t\(n)", repo: repo, number: n, url: "https://example.com/\(n)", draft: false)
    }

    func testGroupsKeepTheOrderOfFirstAppearance() {
        let groups = PullRequestsTab.byRepo([pr("b/x", 1), pr("a/y", 2), pr("b/x", 3)])
        XCTAssertEqual(groups.map(\.repo), ["b/x", "a/y"])
        XCTAssertEqual(groups[0].items.map(\.number), [1, 3])
    }

    func testAnEmptyListHasNoGroup() {
        XCTAssertTrue(PullRequestsTab.byRepo([]).isEmpty)
    }
}
