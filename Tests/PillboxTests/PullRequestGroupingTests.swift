import Foundation
import Testing
@testable import Pillbox

/// Pull requests grouped by repository, in the order each repository first appears.
@MainActor
@Suite struct PullRequestGroupingTests {
    private func pr(_ repo: String, _ n: Int) -> PullRequest {
        PullRequest(title: "t\(n)", repo: repo, number: n, url: "https://example.com/\(n)", draft: false)
    }

    @Test func groupsKeepTheOrderOfFirstAppearance() {
        let groups = PullRequestsTab.byRepo([pr("b/x", 1), pr("a/y", 2), pr("b/x", 3)])
        #expect(groups.map(\.repo) == ["b/x", "a/y"])
        #expect(groups[0].items.map(\.number) == [1, 3])
    }

    @Test func anEmptyListHasNoGroup() {
        #expect(PullRequestsTab.byRepo([]).isEmpty)
    }
}
