import Foundation
import Testing
import AppKit
import SwiftUI
@testable import Pillbox

/// The monogram that stands for an icon that does not exist.
@MainActor
@Suite struct MonogramIconTests {
    @Test func theLetterIsTheFirstOneInCapitals() {
        #expect(MonogramIcon.letter("morning routine") == "M")
        #expect(MonogramIcon.letter("  éclair") == "É")
    }

    @Test func aNameWithoutALetterGivesAQuestionMark() {
        #expect(MonogramIcon.letter("") == "?")
        #expect(MonogramIcon.letter("   ") == "?")
    }

    @Test func theSameNameKeepsTheSameColour() {
        #expect(MonogramIcon.index("Resize image") == MonogramIcon.index("Resize image"))
        #expect((0..<MonogramIcon.palette.count).contains(MonogramIcon.index("Resize image")))
    }

    @Test func theNamesDoNotAllShareOneColour() {
        let used = Set(["Morning routine", "Resize image", "Send to Antoine", "Turn on focus", "Quick note", "Backup", "Print"].map(MonogramIcon.index))
        #expect(used.count > 2)
    }

    /// WCAG relative luminance of an sRGB colour, to check the white letter on each colour.
    private func luminance(_ color: Color) -> Double {
        let c = NSColor(color).usingColorSpace(.sRGB)!
        func lin(_ v: CGFloat) -> Double { let x = Double(v); return x <= 0.03928 ? x / 12.92 : pow((x + 0.055) / 1.055, 2.4) }
        return 0.2126 * lin(c.redComponent) + 0.7152 * lin(c.greenComponent) + 0.0722 * lin(c.blueComponent)
    }

    @Test func aWhiteLetterReachesThreeToOneOnEveryColour() {
        for color in MonogramIcon.palette {
            #expect(1.05 / (luminance(color) + 0.05) >= 3, "white on \(color) is below 3:1")
        }
    }
}
