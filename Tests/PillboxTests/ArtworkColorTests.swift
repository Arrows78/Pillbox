import Foundation
import Testing
import AppKit
import SwiftUI
@testable import Pillbox

/// The colour a cover has on average. The pictures are built from sRGB pixels, so the test does not depend on how AppKit rasterises a drawn image.
@MainActor
@Suite struct ArtworkColorTests {
    /// A 16 x 16 picture whose left half is `left` and right half `right`, as sRGB bytes.
    private func picture(left: (UInt8, UInt8, UInt8), right: (UInt8, UInt8, UInt8)) -> NSImage {
        var bytes = [UInt8]()
        for _ in 0..<16 { for x in 0..<16 { let c = x < 8 ? left : right; bytes += [c.0, c.1, c.2, 255] } }
        let provider = CGDataProvider(data: Data(bytes) as CFData)!
        let cg = CGImage(width: 16, height: 16, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 64, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                         bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue), provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
        return NSImage(cgImage: cg, size: NSSize(width: 16, height: 16))
    }

    private func components(_ color: Color?) -> (r: Double, g: Double, b: Double)? {
        guard let c = color.map(NSColor.init)?.usingColorSpace(.sRGB) else { return nil }
        return (Double(c.redComponent), Double(c.greenComponent), Double(c.blueComponent))
    }

    @Test func aSolidPictureGivesItsColour() throws {
        let c = try #require(components(ArtworkColor.average(picture(left: (255, 0, 0), right: (255, 0, 0)))))
        #expect(abs(c.r - 1) <= 0.02)
        #expect(abs(c.g - 0) <= 0.02)
        #expect(abs(c.b - 0) <= 0.02)
    }

    @Test func blackAndWhiteAverageToGrey() throws {
        let c = try #require(components(ArtworkColor.average(picture(left: (0, 0, 0), right: (255, 255, 255)))))
        #expect(abs(c.r - 0.5) <= 0.1)
        #expect(abs(c.g - c.r) <= 0.02)
        #expect(abs(c.b - c.r) <= 0.02)
    }

    @Test func anImageWithoutPixelsHasNoColour() {
        #expect(ArtworkColor.average(NSImage()) == nil)
    }
}
