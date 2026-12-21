import Foundation
import OddPoolCore
import SwiftUI
import Testing
import UIKit

@testable import OddPool

@Suite("Small widget layout")
@MainActor
struct PinnedPlanSmallViewTests {
    /// The smallest small widget on iOS 17 iPhones is 148 pt, with 16 pt margins (iPhone SE).
    private static let smallestContent: CGFloat = 148 - 32

    @Test(
        "Everything fits the smallest widget, at the largest text it allows",
        arguments: [1, 60, 158, 9_999, 200_000])
    func fits(lengths: Int) throws {
        let pool = try Pool(length: .whole(20, .metres), unit: .metres)
        let snapshot = WidgetSnapshot(
            planId: UUID(), totalLengths: lengths, totalDistance: try .whole(1_200, .metres), finishWall: .start,
            pool: pool, formatter: DistanceText().formatter, generatedAt: .now)
        let host = UIHostingController(
            rootView: PinnedPlanSmallView(snapshot: snapshot).dynamicTypeSize(.accessibility5))
        let size = host.sizeThatFits(in: CGSize(width: Self.smallestContent, height: 1))
        #expect(size.height <= Self.smallestContent)
        #expect(size.width <= Self.smallestContent)
    }
}
