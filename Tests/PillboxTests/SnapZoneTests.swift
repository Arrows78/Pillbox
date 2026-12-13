import CoreGraphics
import Foundation
import Testing
@testable import Pillbox

@MainActor
@Suite struct SnapZoneTests {
    private let visible = CGRect(x: 0, y: 0, width: 1200, height: 800)

    @Test func leftHalfTakesTheLeftHalf() {
        #expect(SnapZone.left.frame(in: visible) == CGRect(x: 0, y: 0, width: 600, height: 800))
    }

    @Test func rightThirdTakesTheRightThird() {
        #expect(SnapZone.rightThird.frame(in: visible) == CGRect(x: 800, y: 0, width: 400, height: 800))
    }

    @Test func everyZoneStaysInsideTheVisibleFrame() {
        for zone in SnapZone.allCases {
            #expect(visible.contains(zone.frame(in: visible)), "\(zone) leaves the visible frame")
        }
    }
}
