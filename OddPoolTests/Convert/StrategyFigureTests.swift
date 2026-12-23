import OddPoolCore
import SwiftUI
import Testing

@testable import OddPool

/// The number of sets and their distance are what the swimmer acts on, so neither may become "…".
@MainActor
@Suite("Strategy figure")
struct StrategyFigureTests {
    /// The room inside one of the two panels: Display Zoom, iPhone SE, 393 pt and 440 pt phones.
    @Test("A different count draws a different picture, so the number is not cut", arguments: [114, 141, 150, 174])
    func countIsNotCut(width: Int) throws {
        #expect(try picture(swims: 8, width: width) != picture(swims: 9, width: width), "10 and 11 look the same")
        #expect(try picture(swims: 100, width: width) != picture(swims: 104, width: width), "125 and 130 look the same")
    }

    @Test("The figure stays inside its panel", arguments: [114, 141, 150, 174])
    func figureFits(width: Int) throws {
        for swims in [8, 100] {
            let renderer = ImageRenderer(content: try figure(swims: swims))
            renderer.proposedSize = ProposedViewSize(width: CGFloat(width), height: nil)
            #expect(try #require(renderer.uiImage).size.width <= CGFloat(width) + 1)
        }
    }

    /// Keep distance for sets of 50 m in a 20 m pool: 8 becomes 10, 9 becomes 11, 100 becomes 125, 104 becomes 130.
    private func figure(swims: Int) throws -> StrategyFigure {
        let pool = try ConvertFixtures.pool(20)
        let converted = try ConversionEngine.convert(
            ConvertFixtures.set(reps: swims, metres: 50), in: pool,
            options: ConversionOptions(strategy: .matchDistance, returnAfterEachRep: false))
        try #require(converted.reps == [8: 10, 9: 11, 100: 125, 104: 130][swims])
        let copy = StrategyCopy(converted: converted, pool: pool, text: ConvertFixtures.english)
        return StrategyFigure(copy: copy, style: .cardFigure)
    }

    private func picture(swims: Int, width: Int) throws -> Data {
        let renderer = ImageRenderer(content: try figure(swims: swims).frame(width: CGFloat(width)))
        return try #require(renderer.uiImage?.pngData())
    }
}
