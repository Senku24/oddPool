import OddPoolCore

/// The route Flip swims in a lane drawing: which lengths are shown, which way each goes, and where
/// the swim finishes (design.md §7). Pure and testable; `LaneView` draws it.
///
/// Start is always drawn on the left, so `towardFar` means "moving right". Routes of more than three
/// lengths are compressed to the first turns plus the final length, keeping the finish wall.
struct LaneRoute: Equatable, Sendable {
    /// Where the swim stops.
    enum Finish: Equatable, Sendable {
        case wall(Wall)
        /// The distance ends inside a length: the "ghost marker" problem state.
        case midPool
    }

    /// How much of a length a row covers.
    enum Extent: Equatable, Sendable {
        case full
        /// `numerator / denominator` of a length, in ticks (exact; converted to points only when drawn).
        case partial(numerator: Int64, denominator: Int64)
    }

    /// One drawn length.
    struct Row: Equatable, Sendable {
        let towardFar: Bool
        let extent: Extent
    }

    /// Largest number of rows drawn before the route is compressed.
    static let maximumUncompressedRows = 3

    /// The wall the swim starts from.
    let startWall: Wall
    /// Whole lengths swum before any partial length.
    let wholeLengths: Int
    /// The drawn rows, compressed when there are more than three.
    let rows: [Row]
    /// True when middle lengths are left out; the view then shows a count pill.
    let isCompressed: Bool
    /// Where the swim stops.
    let finish: Finish

    /// Total lengths for the count pill, counting a partial length as one.
    var totalLengths: Int { wholeLengths + (finish == .midPool ? 1 : 0) }

    /// A resolved swim of whole lengths.
    init(lengths: Int, startingAt start: Wall) {
        self.init(start: start, wholeLengths: max(lengths, 1), partial: nil)
    }

    /// A planned distance drawn in `pool`: whole lengths, then a ghost partial length if it does not
    /// end on a wall.
    init(distance: Distance, pool: Pool, startingAt start: Wall) {
        let poolTicks = pool.length.ticks
        let whole = distance.ticks / poolTicks
        let remainder = distance.ticks % poolTicks
        let partial = remainder == 0 ? nil : Extent.partial(numerator: remainder, denominator: poolTicks)
        self.init(start: start, wholeLengths: Int(clamping: whole), partial: partial)
    }

    private init(start: Wall, wholeLengths: Int, partial: Extent?) {
        startWall = start
        self.wholeLengths = wholeLengths
        let rowCount = wholeLengths + (partial == nil ? 0 : 1)
        isCompressed = rowCount > Self.maximumUncompressedRows
        let shown = Self.shownRowCount(rowCount: rowCount)
        rows = (0..<shown).map { index in
            let towardFar = (start == .start) == index.isMultiple(of: 2)
            let isLast = index == shown - 1
            return Row(towardFar: towardFar, extent: isLast ? (partial ?? .full) : .full)
        }
        finish = partial == nil ? .wall(start.after(lengths: wholeLengths)) : .midPool
    }

    /// Compressed routes keep the parity of the real last row, so the drawn finish (or the ghost
    /// length's direction) matches the real swim: 3 rows when the last real row is an odd-numbered
    /// length, else 2.
    private static func shownRowCount(rowCount: Int) -> Int {
        guard rowCount > maximumUncompressedRows else { return rowCount }
        return (rowCount - 1).isMultiple(of: 2) ? maximumUncompressedRows : maximumUncompressedRows - 1
    }
}
