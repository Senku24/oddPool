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
            converted: strategy == .keepReps ? result.keep : result.match, pool: try ConvertFixtures.pool(20),
            text: ConvertFixtures.english)
    }

    @Test("Keep reps: 8 × 2 lengths, 40 m each, 320 m, 80 m short")
    func keepReps() throws {
        let copy = try copy(.keepReps)
        #expect(copy.title == "Keep reps")
        #expect(copy.repsText == "8" && !copy.repsChanged)
        #expect(copy.lengthsText == "2" && copy.lengthsChanged && copy.lengthsUnit == "lengths")
        #expect(copy.figure == "8 × 2\u{00A0}lengths" && copy.distanceEach == "40\u{00A0}m each")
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
        #expect(copy.compactBadge == "2 extra reps" && copy.restBadge == "+30 s rest")
    }

    @Test("VoiceOver reads the panel as one sentence with long units")
    func spoken() throws {
        #expect(
            try copy(.keepReps).spokenSummary
                == "Keep reps. 8 times 2 lengths, 40 metres each, 15 seconds rest, ends at the start wall. 320 metres total, 80 metres short. Each rep 10 metres shorter, Review: over 10%."
        )
        #expect(
            try copy(.matchDistance).spokenSummary
                == "Match distance. 10 times 2 lengths, 40 metres each, 15 seconds rest, ends at the start wall. 400 metres total, matches the plan. Each rep 10 metres shorter, 2 extra reps, 2 extra rest breaks, 30 seconds more rest."
        )
    }

    @Test("A large change is flagged for review")
    func reviewFlag() throws {
        let model = QuickConvertModel(
            pool: try ConvertFixtures.pool(50), set: try ConvertFixtures.set(reps: 1, metres: 10))
        let keep = try #require(model.result?.keep)
        let copy = StrategyCopy(converted: keep, pool: model.pool, text: ConvertFixtures.english)
        #expect(copy.difference == .badge("40\u{00A0}m over"))
        #expect(copy.badges.contains("Review: over 10%"))
        #expect(copy.repsText == nil && copy.figure == "1\u{00A0}length" && copy.distanceEach == "50\u{00A0}m")
    }

    @Test("Rest is stated, including when there is none")
    func restText() {
        #expect(SetText.rest(seconds: 15) == "15 s rest")
        #expect(SetText.rest(seconds: 0) == "No rest")
    }

    @Test("Picking a strategy announces its set and main change")
    func announcement() throws {
        let result = try #require(try QuickConvertModel.sample().result)
        let pool = try ConvertFixtures.pool(20)
        let match = StrategyCopy(converted: result.match, pool: pool, text: ConvertFixtures.english)
        let keep = StrategyCopy(converted: result.keep, pool: pool, text: ConvertFixtures.english)
        #expect(match.announcement == "Match distance. 10 times 2 lengths, 2 extra reps.")
        #expect(keep.announcement == "Keep reps. 8 times 2 lengths.")
    }

    @Test("One rep has no rest, whatever was typed")
    func oneRepHasNoRest() throws {
        let model = QuickConvertModel(
            pool: try ConvertFixtures.pool(20), set: try ConvertFixtures.set(reps: 1, metres: 100, rest: 30))
        let keep = try #require(model.result?.keep)
        #expect(StrategyCopy(converted: keep, pool: model.pool, text: ConvertFixtures.english).restText == "No rest")
        let workout = WorkoutModel(
            pool: model.pool, returnAfterEachRep: false,
            draft: .init(rows: [model.row], strategy: .keepReps, isSample: false))
        let result = try #require(workout.summary?.rows.first)
        let row = WorkoutRowCopy(
            row: model.row, position: 1, result: result, pool: model.pool, text: ConvertFixtures.english)
        #expect(row.detail == "Unchanged · no rest")
    }

    @Test("VoiceOver reads a workout row with long units only")
    func spokenRow() throws {
        let row = WorkoutRow(label: "Free", set: try ConvertFixtures.set(reps: 8, metres: 50, rest: 15))
        func spoken(_ strategy: Strategy) throws -> String {
            let workout = WorkoutModel(
                pool: try ConvertFixtures.pool(20), returnAfterEachRep: false,
                draft: .init(rows: [row], strategy: strategy, isSample: false))
            let result = try #require(workout.summary?.rows.first)
            return WorkoutRowCopy(
                row: row, position: 1, result: result, pool: workout.pool, text: ConvertFixtures.english
            ).spokenSummary
        }
        #expect(
            try spoken(.keepReps)
                == "Free, was 8 times 50 metres, now 8 times 2 lengths, 40 metres each, 15 seconds rest, ends at the start wall, 80 metres short, Review: over 10%"
        )
        #expect(
            try spoken(.matchDistance)
                == "Free, was 8 times 50 metres, now 10 times 2 lengths, 40 metres each, 15 seconds rest, ends at the start wall, 30 seconds more rest"
        )
    }

    @Test("In a yard pool, a set in metres shows yards to swim, metres as planned, and both for one rep")
    func poolUnit() throws {
        let model = QuickConvertModel(
            pool: try ConvertFixtures.yardPool(), set: try ConvertFixtures.set(reps: 8, metres: 100))
        let keep = try #require(model.result?.keep)
        let copy = StrategyCopy(converted: keep, pool: model.pool, text: ConvertFixtures.english)
        #expect(copy.figure == "8 × 4\u{00A0}lengths")
        #expect(copy.distanceEach == "100\u{00A0}yd each (91.44\u{00A0}m)")
        #expect(copy.total == "800\u{00A0}yd")
        #expect(copy.difference == .badge("68.48\u{00A0}m short"))
        #expect(copy.badges == ["Each rep 8.56\u{00A0}m shorter"])
        #expect(
            copy.spokenSummary
                == "Keep reps. 8 times 4 lengths, 100 yards each, 91.44 metres, 15 seconds rest, ends at the start wall. 800 yards total, 68.48 metres short. Each rep 8.56 metres shorter."
        )
    }

    @Test("A rounded equivalent keeps its ≈")
    func roundedEquivalent() throws {
        let set = try SourceSet(reps: 1, distancePerRep: .whole(100, .yards), unit: .yards, restSeconds: 0)
        let model = QuickConvertModel(pool: try ConvertFixtures.pool(25), set: set)
        let keep = try #require(model.result?.keep)
        let copy = StrategyCopy(converted: keep, pool: model.pool, text: ConvertFixtures.english)
        #expect(copy.figure == "4\u{00A0}lengths" && copy.distanceEach == "100\u{00A0}m (≈\u{00A0}109.36\u{00A0}yd)")
    }

    @Test("The set editor says the wall the set really ends at, like the workout's list")
    func editorWall() throws {
        let workout = WorkoutModel(
            pool: try ConvertFixtures.pool(20), returnAfterEachRep: false,
            draft: .init(rows: try SampleWorkout.demoRows(), strategy: .matchDistance, isSample: true))
        for (row, result) in zip(workout.rows, try #require(workout.summary).rows) {
            let copy = try #require(
                SetStrategyCopy(
                    set: row.set, strategy: .matchDistance, pool: workout.pool, returnAfterEachRep: false,
                    startWall: workout.startWall(of: row.id), text: ConvertFixtures.english))
            #expect(
                copy.spoken.contains("ends at \(WallText.spoken(result.finishWall))"),
                "\(row.label ?? ""): \(copy.spoken)")
        }
        // Easy, 5 lengths, begins at Far because Sprint ends there.
        #expect(workout.startWall(of: workout.rows[4].id) == .far)
        workout.delete(workout.rows[4].id)
        #expect(workout.startWall(of: nil) == .far, "A new set begins where the last one ends")
    }

    @Test("The set editor leads with lengths")
    func editorFigure() throws {
        func shown(reps: Int, metres: Int64) throws -> String? {
            SetStrategyCopy(
                set: try ConvertFixtures.set(reps: reps, metres: metres), strategy: .matchDistance,
                pool: try ConvertFixtures.pool(20), returnAfterEachRep: false, startWall: .start,
                text: ConvertFixtures.english)?.shown
        }
        #expect(
            try shown(reps: 8, metres: 50)
                == "10 × 2\u{00A0}lengths · 40\u{00A0}m each · 400\u{00A0}m · Matches the plan")
        #expect(try shown(reps: 1, metres: 100) == "5\u{00A0}lengths · 100\u{00A0}m · Matches the plan")
    }
}
