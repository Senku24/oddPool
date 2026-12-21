import OddPoolCore
import Testing

@testable import OddPool

/// Panel copy and VoiceOver summaries (strings.md §3, §14). Runs in en_GB.
@MainActor
@Suite("Strategy copy")
struct StrategyCopyTests {
    private func copy(_ strategy: Strategy) throws -> StrategyCopy {
        let result = try #require(try QuickConvertModel.sample().result)
        return StrategyCopy(
            converted: strategy == .keepReps ? result.keep : result.match, text: ConvertFixtures.english)
    }

    @Test("Keep reps: 8 × 40 m, 2 lengths each, 320 m, 80 m short")
    func keepReps() throws {
        let copy = try copy(.keepReps)
        #expect(copy.title == "Keep reps")
        #expect(copy.repsText == "8" && !copy.repsChanged)
        #expect(copy.repDistanceText == "40" && copy.repDistanceChanged)
        #expect(copy.unitText == "m")
        #expect(copy.lengthsEach == "2 lengths each")
        #expect(copy.total == "320\u{00A0}m")
        #expect(copy.difference == .badge("80\u{00A0}m short"))
        // 80 m of 400 m is 20%: over the 10% review threshold (app.md §05).
        #expect(copy.badges == ["Each rep 10\u{00A0}m shorter", "Review: over 10%"])
        #expect(copy.finishWall == .start)
    }

    @Test("Match distance lists extra reps and extra rest with its seconds")
    func matchDistance() throws {
        let copy = try copy(.matchDistance)
        #expect(copy.repsText == "10" && copy.repsChanged)
        #expect(copy.difference == .matches)
        #expect(copy.badges == ["Each rep 10\u{00A0}m shorter", "2 extra reps", "2 extra rest breaks (+30 s)"])
        #expect(copy.compactBadge == "2 extra reps")
    }

    @Test("VoiceOver reads the panel as one sentence with long units")
    func spoken() throws {
        #expect(
            try copy(.keepReps).spokenSummary
                == "Keep reps. 8 times 40 metres, 2 lengths each, ends at the start wall. 320 metres total, 80 metres short."
        )
        #expect(
            try copy(.matchDistance).spokenSummary
                == "Match distance. 10 times 40 metres, 2 lengths each, ends at the start wall. 400 metres total, matches the plan. 2 extra reps, 2 extra rest breaks."
        )
    }

    @Test("A large change is flagged for review")
    func reviewFlag() throws {
        let model = QuickConvertModel(
            pool: try ConvertFixtures.pool(50), set: try ConvertFixtures.set(reps: 1, metres: 10))
        let keep = try #require(model.result?.keep)
        let copy = StrategyCopy(converted: keep, text: ConvertFixtures.english)
        #expect(copy.difference == .badge("40\u{00A0}m over"))
        #expect(copy.badges.contains("Review: over 10%"))
        #expect(copy.lengthsEach == "1 length each")
    }

    @Test("Rest is stated, including when there is none")
    func restText() {
        #expect(StrategyCopy.restText(seconds: 15) == "15 s rest")
        #expect(StrategyCopy.restText(seconds: 0) == "No rest")
    }

    @Test("Picking a strategy announces its set and main change")
    func announcement() throws {
        let result = try #require(try QuickConvertModel.sample().result)
        let match = StrategyCopy(converted: result.match, text: ConvertFixtures.english)
        let keep = StrategyCopy(converted: result.keep, text: ConvertFixtures.english)
        #expect(match.announcement == "Match distance. 10 times 40 metres, 2 extra reps.")
        #expect(keep.announcement == "Keep reps. 8 times 40 metres.")
    }
}
