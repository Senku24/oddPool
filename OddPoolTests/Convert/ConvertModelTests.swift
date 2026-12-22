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

    @Test("The untouched sample never joins the swimmer's workout")
    func sampleStaysOut() throws {
        let model = ConvertModel(draft: try .sample())
        model.quick.choose(.keepReps)
        model.setMode(.workout)
        #expect(model.workout.rows.isEmpty)
        model.setMode(.quick)
        model.addQuickSetToWorkout()
        #expect(model.workout.rows.isEmpty && model.mode == .workout)
    }

    @Test("Add a set keeps the strategy picked in Quick when the workout's would give another result")
    func addKeepsChoice() throws {
        let model = try demo()
        model.setMode(.quick)
        model.updateQuick(set: try ConvertFixtures.set(reps: 8, metres: 50), label: nil)
        model.quick.choose(.keepReps)
        model.addQuickSetToWorkout()
        #expect(model.workout.strategy == .matchDistance)
        #expect(model.workout.rows.last?.set.strategyOverride == .keepReps)
        #expect(model.workout.summary?.rows.last?.converted.reps == 8)

        model.updateQuick(set: try ConvertFixtures.set(reps: 6, metres: 40), label: nil)
        model.addQuickSetToWorkout()
        #expect(model.workout.rows.last?.set.strategyOverride == nil, "Both strategies agree")
    }

    @Test("Switching never replaces a workout the swimmer has changed")
    func carryKeepsWorkout() throws {
        let model = try demo()
        let rows = model.workout.rows
        model.setMode(.quick)
        model.setMode(.workout)
        #expect(model.workout.rows == rows)
    }

    @Test("Add a set from Quick appends once per version of the set")
    func addFromQuick() throws {
        let model = try demo()
        model.setMode(.quick)
        model.updateQuick(set: try ConvertFixtures.set(reps: 8, metres: 50), label: nil)
        model.addQuickSetToWorkout()
        model.addQuickSetToWorkout()
        #expect(model.workout.rows.count == 6 && model.mode == .workout)
        model.updateQuick(set: try ConvertFixtures.set(reps: 6, metres: 50), label: nil)
        model.addQuickSetToWorkout()
        #expect(model.workout.rows.map(\.set.reps).suffix(2) == [8, 6])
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

    @Test("Reorder, duplicate and delete recompute walls; 50 sets is the limit")
    func rows() throws {
        let model = try demo().workout
        model.move(from: IndexSet(integer: 3), to: 0)
        #expect(model.rows.first?.label == "Sprint" && model.summary?.rows.first?.finishWall == .far)
        model.move(model.rows[0].id, by: -1)
        #expect(model.rows.first?.label == "Sprint")
        while !model.isFull { model.duplicate(model.rows[0].id) }
        #expect(model.rows.count == 50 && Set(model.rows.map(\.id)).count == 50)
        model.duplicate(model.rows[0].id)
        #expect(model.rows.count == 50)
        for row in model.rows { model.delete(row.id) }
        #expect(model.rows.isEmpty && model.summary == nil && model.conversionError == nil)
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
        #expect(
            copy(0).detail == "Unchanged · no rest" && copy(0).figure.figure == "10\u{00A0}lengths"
                && copy(0).distance == "200\u{00A0}m")
        #expect(copy(1).detail == "Was 8 × 50\u{00A0}m · 15 s rest" && copy(1).badges == ["+30 s rest"])
        #expect(
            copy(3).figure.figure == "5 × 1\u{00A0}length" && copy(3).distance == "20\u{00A0}m each"
                && copy(3).finishWall == .far)
        model.setStrategy(.keepReps)
        let keep = try #require(model.summary)
        let free = WorkoutRowCopy(
            row: model.rows[1], position: 2, result: keep.rows[1], pool: model.pool, text: ConvertFixtures.english)
        #expect(free.badges == ["\u{2212}80\u{00A0}m", "Review: over 10%"])
    }

    @Test("A row override beats the workout strategy and is named")
    func override() throws {
        let model = try demo().workout
        let row = model.rows[1]
        let set = try SourceSet(
            reps: row.set.reps, distancePerRep: row.set.distancePerRep, unit: row.set.unit,
            restSeconds: row.set.restSeconds, strategyOverride: .keepReps)
        model.update(WorkoutRow(id: row.id, label: row.label, set: set))
        let result = try #require(model.summary?.rows[1])
        #expect(result.converted.reps == 8)
        let copy = WorkoutRowCopy(
            row: model.rows[1], position: 2, result: result, pool: model.pool, text: ConvertFixtures.english)
        #expect(copy.overrideBadge == "Set to Keep reps")
    }
}
