/// One (reps, lengths per rep) option and its §05 ranking key.
struct Candidate {
    let reps: Int
    let lengthsPerRep: Int
    /// (|total error|, |rep distance error|, |rep count change|, k, r); smaller is better.
    let key: [Int64]
}

/// The §05 candidate search for one row.
struct CandidateSearch {
    let set: SourceSet
    let pool: Pool
    /// 2 with Return after each rep (even lengths per rep), else 1.
    let step: Int64
    private let total: Int64

    init(set: SourceSet, pool: Pool, returnAfterEachRep: Bool) throws(ValidationError) {
        self.set = set
        self.pool = pool
        step = returnAfterEachRep ? 2 : 1
        total = set.totalDistance.ticks
    }

    /// Match distance tries ceil(R/2)…min(2R, 200) reps; a single continuous swim stays one rep.
    var matchRepRange: ClosedRange<Int> {
        guard set.reps > 1 else { return 1...1 }
        return (set.reps + 1) / 2...min(2 * set.reps, InputLimits.reps.upperBound)
    }

    /// The Keep reps result. Always exists: the reps never change and k ≥ step.
    func keepReps() throws(ValidationError) -> Candidate {
        var best: Candidate?
        for candidate in try candidates(reps: set.reps) where isBetter(candidate, than: best) {
            best = candidate
        }
        guard let best else { throw .overflow }
        return best
    }

    /// The best candidate over `reps`, or `nil` when the rep-distance bounds exclude every one.
    func best(reps: ClosedRange<Int>, withinRepBounds: Bool) throws(ValidationError) -> Candidate? {
        var best: Candidate?
        for r in reps {
            for candidate in try candidates(reps: r) {
                if withinRepBounds, !(try isWithinRepBounds(candidate)) { continue }
                if isBetter(candidate, than: best) { best = candidate }
            }
        }
        return best
    }

    /// The multiples of `step` just below and just above T / (r × P), never below one step.
    private func candidates(reps r: Int) throws(ValidationError) -> [Candidate] {
        let divisor = try CheckedMath.multiply(CheckedMath.multiply(Int64(r), pool.length.ticks), step)
        let multiple = total / divisor
        let multiples = Set([max(1, multiple), try CheckedMath.add(multiple, 1)])
        return try multiples.sorted().map { (value: Int64) throws(ValidationError) -> Candidate in
            try candidate(reps: r, lengthsPerRep: CheckedMath.multiply(value, step))
        }
    }

    private func candidate(reps r: Int, lengthsPerRep k: Int64) throws(ValidationError) -> Candidate {
        let repDistance = try CheckedMath.multiply(k, pool.length.ticks)
        let actual = try CheckedMath.multiply(repDistance, Int64(r))
        let key = [
            try CheckedMath.magnitude(CheckedMath.subtract(actual, total)),
            try CheckedMath.magnitude(CheckedMath.subtract(repDistance, set.distancePerRep.ticks)),
            Int64(abs(r - set.reps)),
            k,
            Int64(r),
        ]
        guard let lengths = Int(exactly: k) else { throw .overflow }
        return Candidate(reps: r, lengthsPerRep: lengths, key: key)
    }

    /// Match distance keeps only reps from 0.5 × D to 1.5 × D, compared as 2·rep vs D and 3·D.
    private func isWithinRepBounds(_ candidate: Candidate) throws(ValidationError) -> Bool {
        let twiceRep = try CheckedMath.multiply(
            CheckedMath.multiply(Int64(candidate.lengthsPerRep), pool.length.ticks), 2)
        let planned = set.distancePerRep.ticks
        let thricePlanned = try CheckedMath.multiply(planned, 3)
        return twiceRep >= planned && twiceRep <= thricePlanned
    }

    private func isBetter(_ candidate: Candidate, than current: Candidate?) -> Bool {
        guard let current else { return true }
        return candidate.key.lexicographicallyPrecedes(current.key)
    }
}
