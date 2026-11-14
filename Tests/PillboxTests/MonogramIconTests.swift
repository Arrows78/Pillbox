import XCTest
import AppKit
import SwiftUI
@testable import Pillbox

/// The monogram that stands for an icon that does not exist.
final class MonogramIconTests: XCTestCase {
    func testTheLetterIsTheFirstOneInCapitals() {
        XCTAssertEqual(MonogramIcon.letter("morning routine"), "M")
        XCTAssertEqual(MonogramIcon.letter("  éclair"), "É")
    }

    func testANameWithoutALetterGivesAQuestionMark() {
        XCTAssertEqual(MonogramIcon.letter(""), "?")
        XCTAssertEqual(MonogramIcon.letter("   "), "?")
    }

    func testTheSameNameKeepsTheSameColour() {
        XCTAssertEqual(MonogramIcon.index("Resize image"), MonogramIcon.index("Resize image"))
        XCTAssertTrue((0..<MonogramIcon.palette.count).contains(MonogramIcon.index("Resize image")))
    }

    func testTheNamesDoNotAllShareOneColour() {
        let used = Set(["Morning routine", "Resize image", "Send to Antoine", "Turn on focus", "Quick note", "Backup", "Print"].map(MonogramIcon.index))
        XCTAssertGreaterThan(used.count, 2)
    }

    /// WCAG relative luminance of an sRGB colour, to check the white letter on each colour.
    private func luminance(_ color: Color) -> Double {
        let c = NSColor(color).usingColorSpace(.sRGB)!
        func lin(_ v: CGFloat) -> Double { let x = Double(v); return x <= 0.03928 ? x / 12.92 : pow((x + 0.055) / 1.055, 2.4) }
        return 0.2126 * lin(c.redComponent) + 0.7152 * lin(c.greenComponent) + 0.0722 * lin(c.blueComponent)
    }

    func testAWhiteLetterReachesThreeToOneOnEveryColour() {
        for color in MonogramIcon.palette {
            XCTAssertGreaterThanOrEqual(1.05 / (luminance(color) + 0.05), 3, "white on \(color) is below 3:1")
        }
    }
}
