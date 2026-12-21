import Observation
import OddPoolCore

/// Quick mode: one set in one pool, both strategies side by side until the swimmer picks one
/// (app.md §03, design.md §8). Nothing is preselected.
///
/// Holds no haptics, store or clock: input and strategy changes never play feedback (P4-07).
@MainActor
@Observable
final class QuickConvertModel {
    private(set) var pool: Pool
    private(set) var set: SourceSet
    /// True until the swimmer changes the sample set; drives the SAMPLE sticker.
    private(set) var isSample: Bool
    private(set) var returnAfterEachRep = false
    /// The swimmer's pick, kept across input changes. `nil` on first load.
    private(set) var choice: Strategy?
    /// Both strategies; `nil` only if conversion failed.
    private(set) var result: QuickConvertResult?
    /// Set when conversion failed (arithmetic overflow); the screen shows it instead of a result.
    private(set) var conversionError: ValidationError?
    /// Changes whenever the displayed result changes, so the lane restarts or cancels its motion.
    private(set) var resultRevision = 0

    init(pool: Pool, set: SourceSet, isSample: Bool = false) {
        self.pool = pool
        self.set = set
        self.isSample = isSample
        recompute()
    }

    /// The 8 × 50 m freestyle sample in a 20 m pool, 15 s rest (app.md §03).
    /// - Throws: only if the sample's literals fall outside `InputLimits` (a programming error the
    ///   tests catch); the screen then shows the error instead of a result.
    static func sample() throws(ValidationError) -> QuickConvertModel {
        QuickConvertModel(pool: try SampleWorkout.pool(), set: try SampleWorkout.set(), isSample: true)
    }

    /// The result to show as chosen: the exact fit, or the swimmer's pick.
    var selected: ConvertedSet? {
        guard let result else { return nil }
        if result.fitsExactly { return result.keep }
        guard let choice else { return nil }
        // Only one panel is offered in these cases, and it is Keep reps.
        if result.matchUnavailable || result.strategiesAgree { return result.keep }
        return result.converted(for: choice)
    }

    /// Save stays disabled until there is a chosen result (design.md §8).
    var canSave: Bool { selected != nil }

    func choose(_ strategy: Strategy) {
        guard choice != strategy else { return }
        choice = strategy
        resultRevision += 1
    }

    func update(set newSet: SourceSet) {
        guard newSet != set else { return }
        set = newSet
        isSample = false
        recompute()
    }

    func update(pool newPool: Pool) {
        guard newPool != pool else { return }
        pool = newPool
        recompute()
    }

    func setReturnAfterEachRep(_ isOn: Bool) {
        guard isOn != returnAfterEachRep else { return }
        returnAfterEachRep = isOn
        recompute()
    }

    private func recompute() {
        do {
            let keep = try ConversionEngine.convert(
                set, in: pool, options: ConversionOptions(strategy: .keepReps, returnAfterEachRep: returnAfterEachRep))
            let match = try ConversionEngine.convert(
                set, in: pool,
                options: ConversionOptions(strategy: .matchDistance, returnAfterEachRep: returnAfterEachRep))
            result = QuickConvertResult(keep: keep, match: match)
            conversionError = nil
        } catch {
            result = nil
            conversionError = error
        }
        resultRevision += 1
    }
}
