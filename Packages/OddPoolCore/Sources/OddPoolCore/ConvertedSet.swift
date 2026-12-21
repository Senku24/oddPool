/// One row converted to whole lengths of a pool (app.md §05).
public struct ConvertedSet: Hashable, Sendable {
    /// The row as written. Never modified.
    public let source: SourceSet
    /// The strategy that was asked for (the row override, else the workout's).
    public let strategy: Strategy
    /// True when Match distance could not fit and the Keep reps result is shown instead.
    public let usedFallback: Bool
    /// Reps to swim.
    public let reps: Int
    /// Whole lengths in each rep.
    public let lengthsPerRep: Int
    /// Distance of one converted rep: `lengthsPerRep` × pool length.
    public let distancePerRep: Distance
    /// Distance actually swum: `reps` × `distancePerRep`.
    public let actualDistance: Distance
    /// Actual minus planned total; negative when the swimmer swims less.
    public let delta: Distance
    /// Changes to disclose, in display order.
    public let warnings: [ConversionWarning]

    /// The planned total, reps × distance per rep as written.
    public var originalDistance: Distance { source.totalDistance }
    /// Rest breaks between reps: `reps − 1`.
    public var restBreaks: Int { reps - 1 }
    /// Rest per break in seconds; always the planned rest.
    public var restSeconds: Int { source.restSeconds }
    /// Lengths in the whole set.
    public var totalLengths: Int { reps * lengthsPerRep }

    /// The wall the set ends at, given the wall it starts from. Parity of all lengths decides it.
    public func finishWall(startingAt start: Wall) -> Wall {
        start.after(lengths: totalLengths)
    }
}
