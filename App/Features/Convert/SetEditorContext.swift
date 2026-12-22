import OddPoolCore

/// Where the set being edited lives; decides which parts of the editor show.
enum SetEditorContext {
    /// Quick mode: no strategy choice, both strategies are on the screen behind.
    case quick
    /// A workout row: shows both results for this set, starting at the wall the previous set ends at, and
    /// lets it override the workout.
    case workout(pool: Pool, strategy: Strategy, returnAfterEachRep: Bool, startWall: Wall)
}
