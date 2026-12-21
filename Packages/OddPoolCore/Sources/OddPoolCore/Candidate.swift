/// One (reps, lengths per rep) option and its §05 ranking key.
struct Candidate {
    /// Reps in this option.
    let reps: Int
    /// Whole lengths in each rep.
    let lengthsPerRep: Int
    /// (|total error|, |rep distance error|, |rep count change|, k, r); smaller is better.
    let key: [Int64]
}
