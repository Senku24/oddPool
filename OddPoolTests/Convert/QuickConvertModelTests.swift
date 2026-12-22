import OddPoolCore
import Testing

@testable import OddPool

/// Quick mode behaviour from app.md §03 and design.md §8 (P4-04, P4-05).
@MainActor
@Suite("Quick convert model")
struct QuickConvertModelTests {
    @Test("The sample is 8 × 50 m in a 20 m pool, with nothing preselected")
    func sample() throws {
        let model = try QuickConvertModel.sample()
        #expect(model.isSample)
        #expect(model.pool == (try ConvertFixtures.pool(20)))
        #expect(model.set == (try ConvertFixtures.set(reps: 8, metres: 50)))
        #expect(model.choice == nil)
        #expect(model.selected == nil)
        #expect(!model.canSave)
        let result = try #require(model.result)
        #expect(!result.fitsExactly)
        #expect(result.keep.reps == 8)
        #expect(result.keep.distancePerRep == (try .whole(40, .metres)))
        #expect(result.match.reps == 10)
        #expect(result.match.actualDistance == (try .whole(400, .metres)))
        #expect(!result.matchUnavailable && !result.strategiesAgree)
    }

    @Test("Picking a strategy selects it and enables Save")
    func choose() throws {
        let model = try QuickConvertModel.sample()
        let before = model.resultRevision
        model.choose(.matchDistance)
        #expect(model.selected?.reps == 10)
        #expect(model.canSave)
        #expect(model.resultRevision != before, "a new result restarts the lane")
        model.choose(.keepReps)
        #expect(model.selected?.reps == 8)
    }

    @Test("An exact fit needs no choice")
    func exactFit() throws {
        let model = QuickConvertModel(
            pool: try ConvertFixtures.pool(25), set: try ConvertFixtures.set(reps: 8, metres: 50))
        #expect(model.result?.fitsExactly == true)
        #expect(model.selected?.lengthsPerRep == 2)
        #expect(model.canSave)
    }

    @Test("When Match can't fit, only Keep reps is offered, with the warning")
    func matchUnavailable() throws {
        let model = QuickConvertModel(
            pool: try ConvertFixtures.pool(50), set: try ConvertFixtures.set(reps: 1, metres: 10))
        let result = try #require(model.result)
        #expect(result.matchUnavailable)
        #expect(result.keep.lengthsPerRep == 1)
        #expect(model.selected == nil, "The one result differs a lot from the plan, so it waits for a tap")
        #expect(result.keep.warnings.contains(.largeChange))
    }

    @Test("When both strategies give the same answer, they are shown as one")
    func strategiesAgree() throws {
        // 1 × 45 m in 20 m: Keep reps gives 2 lengths; Match distance has only one rep to use.
        let model = QuickConvertModel(
            pool: try ConvertFixtures.pool(20), set: try ConvertFixtures.set(reps: 1, metres: 45))
        #expect(model.result?.strategiesAgree == true)
        #expect(model.choice == nil && model.selected == model.result?.keep, "Nothing to choose")
        #expect(model.canSave && model.result?.settledHeading == "Both strategies agree")
    }

    @Test("Changing an input clears the sample flag, keeps the pick and restarts the lane")
    func inputChange() throws {
        let model = try QuickConvertModel.sample()
        model.choose(.keepReps)
        let revision = model.resultRevision
        model.update(set: try ConvertFixtures.set(reps: 6, metres: 50))
        #expect(!model.isSample)
        #expect(model.choice == .keepReps)
        #expect(model.selected?.reps == 6)
        #expect(model.resultRevision != revision)

        let afterSet = model.resultRevision
        model.update(pool: try ConvertFixtures.pool(25))
        #expect(model.resultRevision != afterSet)
        #expect(model.result?.fitsExactly == true)
    }

    @Test("Return after each rep gives every rep an even number of lengths")
    func returnAfterEachRep() throws {
        let pool = try Pool(length: Distance(ticks: 5_250_000), unit: .metres)
        let model = QuickConvertModel(pool: pool, set: try ConvertFixtures.set(reps: 1, metres: 1_000))
        model.choose(.keepReps)
        #expect(model.selected?.lengthsPerRep == 57)
        model.setReturnAfterEachRep(true)
        #expect(model.selected?.lengthsPerRep == 58)
        #expect(model.selected?.finishWall(startingAt: .start) == .start)
    }

    @Test("Choosing never plays a haptic: the model has no haptics at all (P4-07)")
    func noHapticsOnInput() throws {
        // Haptics are injected only where Save, Pin and Done live (P5); input and strategy changes
        // must never reach them. This guards against wiring one into the model.
        let mirror = Mirror(reflecting: try QuickConvertModel.sample())
        #expect(!mirror.children.contains { $0.value is any Haptics })
    }
}
