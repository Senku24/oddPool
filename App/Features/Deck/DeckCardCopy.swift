import OddPoolCore

/// Everything one Deck card says, as text: built once, tested without a view (design.md §8).
struct DeckCardCopy: Equatable {
    struct Fact: Equatable, Identifiable {
        enum Kind: Hashable { case distance, rest, endsAt }

        let id: Kind
        let title: String
        let value: String
    }

    /// "Before  Back · 4 × 5 lengths".
    struct Neighbour: Equatable {
        let title: String
        let text: String
        /// The large-text line, "Next: Easy, 5 lengths".
        let line: String
    }

    /// "Set 4 of 5".
    let count: String
    let title: String
    /// "Changed from 4 × 25 m", or "As planned".
    let plan: String
    let isChanged: Bool
    /// `nil` for a single swim, which shows only its lengths.
    let reps: String?
    let repsChanged: Bool
    let lengths: String
    let lengthsChanged: Bool
    let unitLine: String
    let facts: [Fact]
    let finishWall: Wall
    let lane: LaneRoute
    let laneTitle: String
    let laneNote: String
    let laneDetail: String?
    let before: Neighbour?
    let next: Neighbour
    let spoken: String

    init?(session: DeckSession, text: DistanceText) {
        guard let set = session.current else { return nil }
        let isOneSwim = set.reps == 1
        count = String(localized: "deck.count \(set.position) \(session.sets.count)")
        title = SetText.name(set.label, position: set.position)
        isChanged = set.isChanged
        plan =
            set.isChanged
            ? String(localized: "deck.changedFrom \(PlanTitle.figure(set.source, text: text))")
            : String(localized: "deck.asPlanned")
        reps = isOneSwim ? nil : set.reps.formatted(.number.locale(text.locale))
        repsChanged = set.repsChanged
        lengths = set.lengthsPerRep.formatted(.number.locale(text.locale))
        // A single swim has no reps figure to mark, so its lengths carry any change.
        lengthsChanged = set.repDistanceChanged || (isOneSwim && set.repsChanged)
        unitLine = Self.unitLine(isOneSwim: isOneSwim, lengths: set.lengthsPerRep)
        facts = Self.facts(for: set, text: text)
        finishWall = set.finishWall
        lane = LaneRoute(lengths: set.lengthsPerRep, startingAt: set.startWall)
        let finish = WallText.name(set.finishWall)
        laneTitle =
            isOneSwim ? String(localized: "wall.endsAt \(finish)") : String(localized: "convert.lane.setEnds \(finish)")
        laneNote =
            isOneSwim
            ? String(localized: "deck.lane.startsAt \(WallText.name(set.startWall))")
            : String(localized: "deck.lane.showingRep \(set.reps)")
        laneDetail = SetText.repDetail(
            reps: set.reps, lengthsPerRep: set.lengthsPerRep, startingAt: set.startWall)
        before = session.previous.map { Self.neighbour($0, title: String(localized: "deck.before"), text: text) }
        next = Self.next(after: session, text: text)
        spoken = Self.spoken(set, count: count, detail: laneDetail, text: text)
    }

    /// The number is drawn separately, so singular and plural are separate strings.
    private static func unitLine(isOneSwim: Bool, lengths: Int) -> String {
        switch (isOneSwim, lengths == 1) {
        case (true, true): String(localized: "deck.hero.oneSwim.one")
        case (true, false): String(localized: "deck.hero.oneSwim.other")
        case (false, true): String(localized: "deck.hero.eachRep.one")
        case (false, false): String(localized: "deck.hero.eachRep.other")
        }
    }

    private static func facts(for set: PlanSet, text: DistanceText) -> [Fact] {
        let distance = text.short(set.distancePerRep, in: set.source.unit)
        let rest = set.source.restSeconds
        return [
            Fact(
                id: .distance,
                title: set.reps == 1 ? String(localized: "deck.fact.total") : String(localized: "deck.fact.eachRep"),
                value: distance),
            Fact(
                id: .rest, title: String(localized: "deck.fact.rest"),
                value: rest > 0 ? String(localized: "unit.second.short \(rest)") : String(localized: "deck.rest.none")),
            Fact(id: .endsAt, title: String(localized: "deck.fact.endsAt"), value: WallText.name(set.finishWall)),
        ]
    }

    private static func neighbour(_ set: PlanSet, title: String, text: DistanceText) -> Neighbour {
        let name = SetText.name(set.label, position: set.position)
        let count = String(localized: "unit.length \(set.lengthsPerRep)")
        let swim = set.reps == 1 ? count : "\(set.reps.formatted(.number.locale(text.locale))) × \(count)"
        return Neighbour(title: title, text: "\(name) · \(swim)", line: "\(title): \(name), \(swim)")
    }

    private static func next(after session: DeckSession, text: DistanceText) -> Neighbour {
        let title = String(localized: "deck.next")
        guard let next = session.next else {
            let summary = String(localized: "deck.next.summary")
            return Neighbour(title: title, text: summary, line: "\(title): \(summary)")
        }
        let base = neighbour(next, title: title, text: text)
        // Said only when it is not the usual wall.
        guard next.startWall != .start else { return base }
        let start = String(localized: "deck.next.startsAt \(WallText.name(next.startWall))")
        return Neighbour(title: title, text: "\(base.text) · \(start)", line: "\(base.line), \(start)")
    }

    /// "Set 4 of 5, Sprint, changed from 4 times 25 metres. 5 reps of 1 length, 20 metres each,
    /// 30 seconds rest. Reps alternate walls, ends at the far wall." (strings.md §13)
    private static func spoken(_ set: PlanSet, count: String, detail: String?, text: DistanceText) -> String {
        let unit = set.source.unit
        var heading = [count]
        if let label = set.label { heading.append(label) }
        if set.isChanged {
            let planned = text.spoken(set.source.distancePerRep, in: unit)
            let from = String(localized: "spoken.times \(set.source.reps) \(planned)")
            heading.append(String(localized: "spoken.deck.changedFrom \(from)"))
        }
        let lengths = String(localized: "unit.length \(set.lengthsPerRep)")
        let distance = text.spoken(set.distancePerRep, in: unit)
        let swim =
            set.reps == 1
            ? "\(lengths), \(distance)" : String(localized: "spoken.deck.reps \(set.reps) \(lengths) \(distance)")
        let rest = set.source.restSeconds
        let restText =
            rest > 0
            ? String(localized: "convert.rest \(String(localized: "unit.second.long \(rest)"))")
            : String(localized: "workout.row.noRest")
        let ends = String(localized: "spoken.endsAt \(WallText.spoken(set.finishWall))")
        let walls = [detail, ends].compactMap { $0 }.joined(separator: ", ")
        return "\(heading.joined(separator: ", ")). \(swim), \(restText). \(walls)."
    }
}
