import OddPoolCore

/// What the pool card's lane shows (design.md §7): before a pick, the planned swim and where it stops;
/// after it, one swim of the result and where the last one ends.
struct PoolLane: Equatable {
    let route: LaneRoute
    /// The leftover distance at the ghost marker, e.g. "10 m".
    let marker: String?
    /// "50 m stops mid-pool" or "You finish at the start wall". Said once on the screen.
    let line: String
    let spoken: String

    /// `nil` while there is no set.
    @MainActor
    init?(model: QuickConvertModel, text: DistanceText) {
        guard !model.isBlank, model.result != nil else { return nil }
        if let selected = model.selected {
            route = LaneRoute(lengths: selected.lengthsPerRep, startingAt: .start)
            marker = nil
            line = WallText.finish(selected.finishWall(startingAt: .start))
            spoken = line
            return
        }
        let (set, pool) = (model.set, model.pool)
        route = LaneRoute(distance: set.distancePerRep, pool: pool, startingAt: .start)
        let planned = text.short(set.distancePerRep, in: set.unit)
        guard route.finish == .midPool else {
            // Only with "Always finish at the same wall" on.
            marker = nil
            line = String(localized: "convert.lane.acrossPool \(planned)")
            spoken = line
            return
        }
        let remainder = Distance(ticks: set.distancePerRep.ticks % pool.length.ticks)
        marker = text.short(remainder, in: pool.unit)
        line = String(localized: "convert.lane.midPool \(planned)")
        spoken = String(
            localized:
                "spoken.lane.midPool \(text.spoken(set.distancePerRep, in: set.unit)) \(text.spoken(remainder, in: pool.unit)) \(route.wholeLengths + 1)"
        )
    }
}
