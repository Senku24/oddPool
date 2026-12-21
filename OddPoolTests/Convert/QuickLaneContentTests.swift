import OddPoolCore
import Testing

@testable import OddPool

/// Lane titles and notes (design.md §7 round 10 rule, strings.md §3).
@MainActor
@Suite("Quick lane content")
struct QuickLaneContentTests {
    @Test("Before a pick: the planned rep drawn in the pool, with the mid-pool problem")
    func problem() throws {
        let model = try QuickConvertModel.sample()
        let lane = try #require(QuickLaneContent(model: model, text: ConvertFixtures.english))
        #expect(lane.title == "50\u{00A0}m ends mid-pool")
        #expect(lane.note == nil)
        #expect(lane.route.finish == .midPool)
        #expect(lane.marker == "10\u{00A0}m")
        #expect(lane.spokenLabel == "50 metres ends in the middle of the pool, 10 metres into length 3.")
    }

    @Test("After a pick: one rep drawn, titled with the whole set's finish wall")
    func resolved() throws {
        let model = try QuickConvertModel.sample()
        model.choose(.keepReps)
        let lane = try #require(QuickLaneContent(model: model, text: ConvertFixtures.english))
        #expect(lane.title == "Set ends at Start")
        #expect(lane.note == "Showing 1 rep of 8")
        #expect(lane.detail == "Every rep ends at Start")
        #expect(lane.route == LaneRoute(lengths: 2, startingAt: .start))
        #expect(lane.spokenLabel == "2 lengths each rep. Every rep ends at Start. The set ends at the start wall.")
    }

    @Test("Odd lengths per rep alternate walls; one rep says Ends at")
    func oddAndSingle() throws {
        let model = QuickConvertModel(
            pool: try ConvertFixtures.pool(20), set: try ConvertFixtures.set(reps: 5, metres: 20))
        let lane = try #require(QuickLaneContent(model: model, text: ConvertFixtures.english))
        #expect(lane.title == "Set ends at Far")
        #expect(lane.detail == "Reps alternate walls")

        let single = QuickConvertModel(
            pool: try ConvertFixtures.pool(20), set: try ConvertFixtures.set(reps: 1, metres: 40))
        let singleLane = try #require(QuickLaneContent(model: single, text: ConvertFixtures.english))
        #expect(singleLane.title == "Ends at Start")
        #expect(singleLane.note == nil && singleLane.detail == nil)
    }

    @Test("A whole-length plan that Return rules out says you'd finish across the pool")
    func acrossPool() throws {
        let model = QuickConvertModel(
            pool: try ConvertFixtures.pool(20), set: try ConvertFixtures.set(reps: 4, metres: 60))
        model.setReturnAfterEachRep(true)
        let lane = try #require(QuickLaneContent(model: model, text: ConvertFixtures.english))
        #expect(lane.title == "You’ll finish across the pool")
    }
}
