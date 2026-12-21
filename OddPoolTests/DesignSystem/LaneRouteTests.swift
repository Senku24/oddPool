import OddPoolCore
import Testing

@testable import OddPool

/// LaneRoute is the pure model behind LaneView (design.md §7, §16).
@Suite("Lane route")
struct LaneRouteTests {
    private var twentyMetres: Pool {
        get throws { try Pool(length: .whole(20, .metres), unit: .metres) }
    }

    @Test("Two lengths from Start: there and back, finishing at Start")
    func twoLengths() {
        let route = LaneRoute(lengths: 2, startingAt: .start)
        #expect(route.rows == [.init(towardFar: true, extent: .full), .init(towardFar: false, extent: .full)])
        #expect(!route.isCompressed)
        #expect(route.finish == .wall(.start))
    }

    @Test("One length from Far swims toward Start")
    func oneLengthFromFar() {
        let route = LaneRoute(lengths: 1, startingAt: .far)
        #expect(route.rows == [.init(towardFar: false, extent: .full)])
        #expect(route.finish == .wall(.start))
    }

    @Test("More than 3 lengths compresses, keeping the finish wall")
    func compressed() {
        let odd = LaneRoute(lengths: 57, startingAt: .start)
        #expect(odd.isCompressed)
        #expect(odd.rows.count == 3)
        #expect(odd.rows.last?.towardFar == true)
        #expect(odd.finish == .wall(.far))
        #expect(odd.totalLengths == 57)

        let even = LaneRoute(lengths: 58, startingAt: .start)
        #expect(even.rows.count == 2)
        #expect(even.rows.last?.towardFar == false)
        #expect(even.finish == .wall(.start))
    }

    @Test("50 m in a 20 m pool: two lengths, then a ghost half length")
    func midPool() throws {
        let route = LaneRoute(distance: try .whole(50, .metres), pool: try twentyMetres, startingAt: .start)
        #expect(
            route.rows == [
                .init(towardFar: true, extent: .full),
                .init(towardFar: false, extent: .full),
                .init(towardFar: true, extent: .partial(numerator: 3_000_000, denominator: 6_000_000)),
            ])
        #expect(route.finish == .midPool)
        #expect(!route.isCompressed)
        #expect(route.wholeLengths == 2)
    }

    @Test("A distance shorter than the pool is one partial length")
    func shorterThanPool() throws {
        let fifty = try Pool(length: .whole(50, .metres), unit: .metres)
        let route = LaneRoute(distance: try .whole(10, .metres), pool: fifty, startingAt: .start)
        #expect(route.rows == [.init(towardFar: true, extent: .partial(numerator: 3_000_000, denominator: 15_000_000))])
        #expect(route.finish == .midPool)
    }

    @Test("Long mid-pool routes compress and keep the ghost length's real direction")
    func compressedMidPool() throws {
        // 1,000 m in 17.5 m: 57 whole lengths end at Far, so the 58th (partial) heads back to Start.
        let pool = try Pool(length: Distance(ticks: 5_250_000), unit: .metres)
        let route = LaneRoute(distance: try .whole(1_000, .metres), pool: pool, startingAt: .start)
        #expect(route.isCompressed)
        #expect(route.wholeLengths == 57)
        #expect(route.totalLengths == 58)
        #expect(route.rows.last?.towardFar == false)
        if case .partial = route.rows.last?.extent {} else { Issue.record("last row should be partial") }

        let fromFar = LaneRoute(distance: try .whole(1_000, .metres), pool: pool, startingAt: .far)
        #expect(fromFar.rows.last?.towardFar == true)
    }

    @Test("An exact multiple has no ghost length")
    func exactMultiple() throws {
        let route = LaneRoute(distance: try .whole(40, .metres), pool: try twentyMetres, startingAt: .start)
        #expect(route.rows.count == 2)
        #expect(route.finish == .wall(.start))
    }
}
