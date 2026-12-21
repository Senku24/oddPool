/// A row whose number of reps changed, with the rest that adds or removes.
struct RepChange: Hashable, Sendable {
    /// 1-based place in the workout, used when the row has no label.
    let position: Int
    let label: String?
    let from: Int
    let to: Int
    /// Signed change in total rest.
    let restSeconds: Int
}
