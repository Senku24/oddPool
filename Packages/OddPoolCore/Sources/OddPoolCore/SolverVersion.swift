/// The version of the conversion rules that produced a saved result.
///
/// Saved plans store this number (`plan.md` §8.2, `solverVersion`) so that a later
/// change to the app.md §05 rules can be detected instead of silently
/// changing a confirmed workout.
public enum SolverVersion {
    /// The rules version this build implements. Starts at 1; bump only with a
    /// migration and an owner-approved change to the acceptance fixtures.
    public static let current: Int = 1
}
