import Foundation
import OddPoolCore
import Testing

@testable import OddPool

@MainActor
@Suite("Convert model")
struct ConvertModelTests {
    private func demo() throws -> ConvertModel {
        ConvertModel(draft: try ConvertDraft.sample().loadingDemo())
    }

    @Test("The demo matches app.md §03: 1,200 m, 60 lengths, back at Start")
    func demoTotals() throws {
        let summary = try #require(try demo().workout.summary)
        #expect(summary.totalLengths == 60 && summary.delta == .zero && summary.finishWall == .start)
        #expect(summary.rows.map(\.finishWall) == [.start, .start, .start, .far, .start])
    }

    @Test("Quick to Workout keeps the swimmer's set and strategy, and follows later Quick edits")
    func carry() throws {
        let model = ConvertModel(draft: try .sample())
        model.updateQuick(set: try ConvertFixtures.set(reps: 4, metres: 50), label: nil)
        model.quick.choose(.matchDistance)
        model.setMode(.workout)
        #expect(model.workout.rows == [model.quick.row] && model.workout.strategy == .matchDistance)
        model.setMode(.quick)
        model.updateQuick(set: try ConvertFixtures.set(reps: 6, metres: 50), label: nil)
        model.setMode(.workout)
        #expect(model.workout.rows.map(\.set.reps) == [6])
    }

    @Test("Pool and return setting apply to both modes and recompute from the original sets")
    func sharedSettings() throws {
        let model = try demo()
        let rows = model.workout.rows
        model.update(pool: try ConvertFixtures.pool(25))
        model.setReturnAfterEachRep(true)
        #expect(model.quick.pool == model.workout.pool)
        #expect(model.workout.rows == rows)
        #expect(model.workout.summary?.rows.allSatisfy { $0.converted.lengthsPerRep.isMultiple(of: 2) } == true)
    }

    @Test("Row words disclose every change")
    func rowCopy() throws {
        let model = try demo().workout
        let summary = try #require(model.summary)
        let copy = { (index: Int) in
            WorkoutRowCopy(
                row: model.rows[index], position: index + 1, result: summary.rows[index], pool: model.pool,
                text: ConvertFixtures.english)
        }
        #expect(copy(0).detail == "No rest" && copy(0).figure.figure == "200\u{00A0}m" && copy(0).figure.badges.isEmpty)
        #expect(copy(1).detail == "Was 8 × 50\u{00A0}m · 15 s rest" && copy(1).figure.figure == "10 × 40\u{00A0}m")
        #expect(copy(1).figure.badges == ["2 more sets", "10\u{00A0}m shorter each", "30 s more rest"])
        #expect(copy(3).figure.lengthsEach == "1 length each" && copy(3).finishWall == .far)
        model.setStrategy(.keepReps)
        let keep = try #require(model.summary)
        let free = WorkoutRowCopy(
            row: model.rows[1], position: 2, result: keep.rows[1], pool: model.pool, text: ConvertFixtures.english)
        #expect(free.figure.badges == ["80\u{00A0}m less, over 10%", "10\u{00A0}m shorter each"])
    }
}
