/// A converted row placed in its workout, with the walls it starts and ends at.
public struct ConvertedRow: Hashable, Sendable {
    /// The conversion of this row alone.
    public let converted: ConvertedSet
    /// Where the swimmer is when the row begins: the previous row's finish wall.
    public let startWall: Wall
    /// Where the row ends.
    public let finishWall: Wall
}
