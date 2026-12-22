import OddPoolCore

/// Both strategies for one Quick set, plus the facts the screen branches on (design.md §8).
struct QuickConvertResult: Equatable, Sendable {
    /// Keep swim count: the planned reps, each rounded to whole lengths.
    let keep: ConvertedSet
    /// Match distance; equals Keep swim count (with `usedFallback`) when it cannot fit.
    let match: ConvertedSet

    /// The plan already fits: Keep swim count changes nothing, so no choice is needed.
    var fitsExactly: Bool {
        keep.delta == .zero && keep.distancePerRep == keep.source.distancePerRep
    }

    /// Match distance has no rep between half and 1.5 × the planned rep; only Keep swim count is offered.
    var matchUnavailable: Bool { match.usedFallback }

    /// Both strategies give the same reps and lengths, so one panel is shown.
    var strategiesAgree: Bool {
        !matchUnavailable && keep.reps == match.reps && keep.lengthsPerRep == match.lengthsPerRep
    }

    /// True when there is nothing to choose, so the result is selected by itself.
    var isSettled: Bool { fitsExactly || strategiesAgree }

    /// Why there was nothing to choose: "Exact fit" or "Same result either way".
    var settledHeading: String? {
        if fitsExactly { return String(localized: "strategy.exactFit") }
        return strategiesAgree ? String(localized: "strategy.agree") : nil
    }

    /// The result for `strategy`.
    func converted(for strategy: Strategy) -> ConvertedSet {
        strategy == .keepReps ? keep : match
    }
}
