/// One end of the pool. The wall a swimmer pushes off first is `start`; the other is `far`.
///
/// "Start" and "Far" are the only wall names the app uses (agents.md §3).
public enum Wall: String, Codable, Sendable, CaseIterable {
    /// The wall the swimmer pushes off from at the start of the set.
    case start
    /// The opposite wall.
    case far

    /// The other wall: one length moves a swimmer from a wall to its opposite.
    public var opposite: Wall {
        switch self {
        case .start: .far
        case .far: .start
        }
    }

    /// The wall reached after swimming `lengths` lengths from this wall.
    /// - Parameter lengths: whole lengths, zero or more.
    public func after(lengths: Int) -> Wall {
        lengths.isMultiple(of: 2) ? self : opposite
    }
}
