import Foundation
import OddPoolCore

/// A saved workout: the original rows, the settings, and the results confirmed when saving.
/// Keeps its own copy of the pool, so deleting a pool never changes it.
struct SavedPlan: Hashable, Codable, Identifiable, Sendable {
    let id: UUID
    let title: String
    let createdAt: Date
    let updatedAt: Date
    let pool: Pool
    let sourceRows: [WorkoutRow]
    let strategy: Strategy
    let returnAfterEachRep: Bool
    let solverVersion: Int
    let confirmedResults: [ConfirmedResult]
    let notes: String?

    /// Converts the rows and records the results.
    /// - Throws: `ValidationError` for no rows, more than 50 rows, or overflow.
    init(
        id: UUID = UUID(), title: String, pool: Pool, rows: [WorkoutRow], strategy: Strategy,
        returnAfterEachRep: Bool, now: Date
    ) throws(ValidationError) {
        let summary = try ConversionEngine.convert(
            Workout(rows: rows.map(\.set)), in: pool,
            options: ConversionOptions(strategy: strategy, returnAfterEachRep: returnAfterEachRep))
        self.id = id
        self.title = title
        createdAt = now
        updatedAt = now
        self.pool = pool
        sourceRows = rows
        self.strategy = strategy
        self.returnAfterEachRep = returnAfterEachRep
        solverVersion = SolverVersion.current
        confirmedResults = zip(rows, summary.rows).map { row, result in
            ConfirmedResult(
                rowId: row.id, reps: result.converted.reps, lengthsPerRep: result.converted.lengthsPerRep,
                actual: result.converted.actualDistance, finishWall: result.finishWall)
        }
        notes = nil
    }

    private init(copying plan: SavedPlan, id: UUID, title: String, createdAt: Date, updatedAt: Date) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        pool = plan.pool
        sourceRows = plan.sourceRows
        strategy = plan.strategy
        returnAfterEachRep = plan.returnAfterEachRep
        solverVersion = plan.solverVersion
        confirmedResults = plan.confirmedResults
        notes = plan.notes
    }

    func renamed(_ title: String, now: Date) -> SavedPlan {
        SavedPlan(copying: self, id: id, title: title, createdAt: createdAt, updatedAt: now)
    }

    /// The same workout as a separate plan.
    func duplicated(title: String, now: Date) -> SavedPlan {
        SavedPlan(copying: self, id: UUID(), title: title, createdAt: now, updatedAt: now)
    }
}

extension SavedPlan {
    var totalLengths: Int { confirmedResults.reduce(0) { $0 + $1.reps * $1.lengthsPerRep } }

    var finishWall: Wall { confirmedResults.last?.finishWall ?? .start }

    /// Sum of the confirmed distances. Decoding checked that it does not overflow.
    var actualDistance: Distance { Distance(ticks: confirmedResults.reduce(0) { $0 &+ $1.actual.ticks }) }

    /// Rows whose rep count differs from the plan, confirmed before pinning (agents.md §3).
    var repChanges: [RepChange] {
        zip(sourceRows, confirmedResults).enumerated().compactMap { index, pair in
            let (row, result) = pair
            guard row.set.reps != result.reps else { return nil }
            return RepChange(
                position: index + 1, label: row.label, from: row.set.reps, to: result.reps,
                restSeconds: (result.reps - row.set.reps) * row.set.restSeconds)
        }
    }
}

extension SavedPlan {
    /// Decodes and then checks that the results belong to the rows, are whole lengths of the pool and
    /// end at the walls they say.
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
        pool = try container.decode(Pool.self, forKey: .pool)
        sourceRows = try container.decode([WorkoutRow].self, forKey: .sourceRows)
        strategy = try container.decode(Strategy.self, forKey: .strategy)
        returnAfterEachRep = try container.decode(Bool.self, forKey: .returnAfterEachRep)
        solverVersion = try container.decode(Int.self, forKey: .solverVersion)
        confirmedResults = try container.decode([ConfirmedResult].self, forKey: .confirmedResults)
        notes = try container.decodeIfPresent(String.self, forKey: .notes)
        guard isConsistent else {
            throw DecodingError.dataCorruptedError(
                forKey: .confirmedResults, in: container, debugDescription: "Results do not match the rows and pool")
        }
    }

    private var isConsistent: Bool {
        guard InputLimits.rows.contains(sourceRows.count), sourceRows.map(\.id) == confirmedResults.map(\.rowId) else {
            return false
        }
        var total = Distance.zero
        var wall = Wall.start
        for result in confirmedResults {
            guard InputLimits.reps.contains(result.reps), result.lengthsPerRep > 0,
                let rep = try? pool.length.multiplied(by: Int64(result.lengthsPerRep)),
                let actual = try? rep.multiplied(by: Int64(result.reps)), actual == result.actual,
                let sum = try? total.adding(actual)
            else { return false }
            total = sum
            wall = wall.after(lengths: result.reps * result.lengthsPerRep)
            guard wall == result.finishWall else { return false }
        }
        return true
    }
}
