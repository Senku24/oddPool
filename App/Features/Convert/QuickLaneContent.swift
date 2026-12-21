import OddPoolCore

/// What the Quick lane shows (design.md §7): before a pick, the planned rep drawn in the pool with
/// its mid-pool problem; after a pick (or an exact fit), one converted rep and the set's finish wall.
struct QuickLaneContent: Equatable {
    let route: LaneRoute
    /// Always the whole set's finish ("Set ends at Start"), or the problem before a pick.
    let title: String
    /// "Showing 1 rep of 8" when more than one rep.
    let note: String?
    /// "Every rep ends at Start" / "Reps alternate walls" for more than one rep.
    let detail: String?
    /// The leftover distance at the ghost marker, e.g. "10 m".
    let marker: String?
    /// VoiceOver text equivalent; always present.
    let spokenLabel: String

    @MainActor
    init?(model: QuickConvertModel, text: DistanceText) {
        guard model.result != nil else { return nil }
        if let selected = model.selected {
            self.init(resolved: selected)
        } else {
            self.init(problem: model.set, pool: model.pool, text: text)
        }
    }

    private init(resolved converted: ConvertedSet) {
        route = LaneRoute(lengths: converted.lengthsPerRep, startingAt: .start)
        let finish = converted.finishWall(startingAt: .start)
        title =
            converted.reps > 1
            ? String(localized: "convert.lane.setEnds \(WallText.name(finish))")
            : String(localized: "wall.endsAt \(WallText.name(finish))")
        note = converted.reps > 1 ? String(localized: "convert.lane.showingRep \(converted.reps)") : nil
        detail = SetText.repDetail(
            reps: converted.reps, lengthsPerRep: converted.lengthsPerRep, startingAt: .start)
        marker = nil
        let lengths = String(localized: "unit.length \(converted.lengthsPerRep)")
        var parts = [String(localized: "spoken.lane.eachRep \(lengths)")]
        if let detail { parts.append(detail) }
        parts.append(String(localized: "spoken.lane.setEnds \(WallText.spoken(finish))"))
        spokenLabel = parts.joined(separator: ". ") + "."
    }

    private init(problem set: SourceSet, pool: Pool, text: DistanceText) {
        route = LaneRoute(distance: set.distancePerRep, pool: pool, startingAt: .start)
        note = nil
        detail = nil
        let planned = text.short(set.distancePerRep, in: set.unit)
        let remainder = Distance(ticks: set.distancePerRep.ticks % pool.length.ticks)
        guard route.finish == .midPool else {
            marker = nil
            title = String(localized: "convert.lane.acrossPool")
            spokenLabel = title + "."
            return
        }
        marker = text.short(remainder, in: pool.unit)
        title = String(localized: "convert.lane.midPool \(planned)")
        spokenLabel = String(
            localized:
                "spoken.lane.midPool \(text.spoken(set.distancePerRep, in: set.unit)) \(text.spoken(remainder, in: pool.unit)) \(route.wholeLengths + 1)"
        )
    }
}
