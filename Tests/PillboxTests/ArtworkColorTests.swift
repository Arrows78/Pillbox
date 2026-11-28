import XCTest
import AppKit
import SwiftUI
@testable import Pillbox

/// The colour a cover has on average. The pictures are built from sRGB pixels, so the test does not depend on how AppKit rasterises a drawn image.
final class ArtworkColorTests: XCTestCase {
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

    func testASolidPictureGivesItsColour() throws {
        let c = try XCTUnwrap(components(ArtworkColor.average(picture(left: (255, 0, 0), right: (255, 0, 0)))))
        XCTAssertEqual(c.r, 1, accuracy: 0.02)
        XCTAssertEqual(c.g, 0, accuracy: 0.02)
        XCTAssertEqual(c.b, 0, accuracy: 0.02)
    }

    func testBlackAndWhiteAverageToGrey() throws {
        let c = try XCTUnwrap(components(ArtworkColor.average(picture(left: (0, 0, 0), right: (255, 255, 255)))))
        XCTAssertEqual(c.r, 0.5, accuracy: 0.1)
        XCTAssertEqual(c.g, c.r, accuracy: 0.02)
        XCTAssertEqual(c.b, c.r, accuracy: 0.02)
    }

    func testAnImageWithoutPixelsHasNoColour() {
        XCTAssertNil(ArtworkColor.average(NSImage()))
    }
}
