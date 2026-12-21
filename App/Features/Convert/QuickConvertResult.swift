import OddPoolCore

/// Both strategies for one Quick set, plus the facts the screen branches on (design.md §8).
struct QuickConvertResult: Equatable, Sendable {
    /// Keep reps: the planned reps, each rounded to whole lengths.
    let keep: ConvertedSet
    /// Match distance; equals Keep reps (with `usedFallback`) when it cannot fit.
    let match: ConvertedSet

    /// The plan already fits: Keep reps changes nothing, so no choice is needed.
    var fitsExactly: Bool {
        keep.delta == .zero && keep.distancePerRep == keep.source.distancePerRep
    }

    /// Match distance has no rep between half and 1.5 × the planned rep; only Keep reps is offered.
    var matchUnavailable: Bool { match.usedFallback }

    /// Both strategies give the same reps and lengths, so one panel is shown.
    var strategiesAgree: Bool {
        !matchUnavailable && keep.reps == match.reps && keep.lengthsPerRep == match.lengthsPerRep
    }

    /// The result for `strategy`.
    func converted(for strategy: Strategy) -> ConvertedSet {
        strategy == .keepReps ? keep : match
    }
}
