import OddPoolCore

/// Both strategies for one Quick set, plus the facts the screen branches on (design.md §8).
struct QuickConvertResult: Equatable, Sendable {
    /// Keep sets: the planned count, each rounded to whole lengths.
    let keep: ConvertedSet
    /// Keep distance; equals Keep sets (with `usedFallback`) when it cannot fit.
    let match: ConvertedSet

    /// The plan already fits: Keep sets changes nothing, so no choice is needed.
    var fitsExactly: Bool {
        keep.delta == .zero && keep.distancePerRep == keep.source.distancePerRep
    }

    /// Keep distance has no whole-length swim between half and 1.5 × the planned one; only Keep sets is left.
    var matchUnavailable: Bool { match.usedFallback }

    /// Both strategies give the same reps and lengths, so one panel is shown.
    var strategiesAgree: Bool {
        !matchUnavailable && keep.reps == match.reps && keep.lengthsPerRep == match.lengthsPerRep
    }

    /// True when there is nothing to choose, so the result is selected by itself.
    var isSettled: Bool { fitsExactly || strategiesAgree || matchUnavailable }

    /// Why there was nothing to choose: "Fits your pool" or "The only fit".
    var settledHeading: String? {
        if fitsExactly { return String(localized: "strategy.exactFit") }
        return isSettled ? String(localized: "strategy.onlyFit") : nil
    }

    /// The result for `strategy`.
    func converted(for strategy: Strategy) -> ConvertedSet {
        strategy == .keepReps ? keep : match
    }
}
