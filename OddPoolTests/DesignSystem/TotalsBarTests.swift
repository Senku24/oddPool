import OddPoolCore
import SwiftUI
import Testing

@testable import OddPool

/// No total may be clipped (plan.md §11).
@MainActor
@Suite("Totals bar")
struct TotalsBarTests {
    @Test("A difference with decimals shows in full, on narrow and wide phones", arguments: [320, 343, 373, 385, 408])
    func differenceIsNotClipped(width: Int) throws {
        let actual = try Distance.whole(1_325, .yards)
        let planned = try Distance.whole(1_200, .metres)
        let delta = Distance(ticks: actual.ticks - planned.ticks)
        let text = ConvertFixtures.english
        let bar = TotalsBar(
            planned: planned, actual: actual, delta: delta, totalLengths: 53, finishWall: .far,
            plannedUnit: .metres, poolUnit: .yards, text: text)
        let badge = Badge(text: text.short(delta, in: .metres, signed: true))
        let shown = try markerWidth(of: bar.frame(width: CGFloat(width)))
        let whole = try markerWidth(of: badge.fixedSize())
        #expect(shown >= whole)
    }

    /// The widest run from the first to the last pixel in the "changed" colour, in points.
    private func markerWidth(of view: some View) throws -> Int {
        let image = try #require(ImageRenderer(content: view.environment(\.colorScheme, .light)).cgImage)
        let context = try #require(
            CGContext(
                data: nil, width: image.width, height: image.height, bitsPerComponent: 8,
                bytesPerRow: image.width * 4, space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        // Copied, because the context may be freed once it is no longer used.
        let pixels = [UInt8](Data(bytes: try #require(context.data), count: context.bytesPerRow * context.height))
        let widths = (0..<image.height).map { row -> Int in
            let columns = (0..<image.width).filter { column in
                let start = (row * image.width + column) * 4
                return pixels[start] > 230 && (90...150).contains(pixels[start + 1]) && pixels[start + 2] < 130
            }
            guard let first = columns.first, let last = columns.last else { return 0 }
            return last - first + 1
        }
        let widest = widths.max() ?? 0
        try #require(widest > 0, "No badge drawn")
        return widest
    }
}
