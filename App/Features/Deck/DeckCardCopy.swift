import OddPoolCore

/// Everything one Deck card says, as text: built once, tested without a view (design.md §8).
struct DeckCardCopy: Equatable {
    struct Fact: Equatable, Identifiable {
        enum Kind: Hashable { case rest, total, finish }

        let id: Kind
        let title: String
        let value: String
    }

    /// "Next  Backstroke · 4 × 100 m".
    struct Neighbour: Equatable {
        let title: String
        let text: String
        /// The large-text line, "Next: Easy, 100 m".
        let line: String
    }

    /// "Part 4 of 5".
    let count: String
    let title: String
    /// "Was 4 × 25 m", or "As planned".
    let plan: String
    let isChanged: Bool
    /// `nil` for a single swim, which shows only its distance.
    let reps: String?
    let repsChanged: Bool
    let distance: String
    let distanceChanged: Bool
    let unit: String
    /// "2 lengths each", or "10 lengths" for a single swim.
    let lengths: String
    let facts: [Fact]
    let finishWall: Wall
    let lane: LaneRoute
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
        distance = text.number(set.distancePerRep, in: set.poolUnit)
        // A single swim has no count to mark, so its distance carries any change.
        distanceChanged = set.repDistanceChanged || (isOneSwim && set.repsChanged)
        unit = DistanceText.shortUnit(set.poolUnit)
        lengths = Self.lengths(of: set)
        facts = Self.facts(for: set, text: text)
        finishWall = set.finishWall
        lane = LaneRoute(lengths: set.lengthsPerRep, startingAt: set.startWall)
        before = session.previous.map { Self.neighbour($0, title: String(localized: "deck.before"), text: text) }
        next = Self.next(after: session, text: text)
        spoken = Self.spoken(set, count: count, text: text)
    }

    private static func lengths(of set: PlanSet) -> String {
        let count = String(localized: "unit.length \(set.lengthsPerRep)")
        return set.reps == 1 ? count : String(localized: "strategy.lengthsEach \(count)")
    }

    private static func facts(for set: PlanSet, text: DistanceText) -> [Fact] {
        let rest = Fact(
            id: .rest, title: String(localized: "deck.fact.rest"),
            value: set.restSeconds > 0
                ? String(localized: "unit.second.short \(set.restSeconds)") : String(localized: "deck.rest.none"))
        let total = Fact(
            id: .total, title: String(localized: "deck.fact.total"), value: text.short(set.actual, in: set.poolUnit))
        let finish = Fact(
            id: .finish, title: String(localized: "deck.fact.endsAt"), value: WallText.name(set.finishWall))
        // A single swim's distance is its total.
        return set.reps == 1 ? [rest, finish] : [rest, total, finish]
    }

    private static func neighbour(_ set: PlanSet, title: String, text: DistanceText) -> Neighbour {
        let name = SetText.name(set.label, position: set.position)
        let swim =
            set.reps == 1
            ? text.short(set.distancePerRep, in: set.poolUnit)
            : SetText.figure(reps: set.reps, distance: set.distancePerRep, unit: set.poolUnit, text: text)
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

    /// "Part 4 of 5, Sprint, changed from 4 times 25 metres. 5 times 20 metres, 1 length each, 30 seconds
    /// rest, ends at the far wall." (strings.md §13)
    private static func spoken(_ set: PlanSet, count: String, text: DistanceText) -> String {
        var heading = [count]
        if let label = set.label { heading.append(label) }
        if set.isChanged {
            let planned = text.spoken(set.source.distancePerRep, in: set.source.unit)
            let from = String(localized: "spoken.times \(set.source.reps) \(planned)")
            heading.append(String(localized: "spoken.deck.changedFrom \(from)"))
        }
        let distance = text.spoken(set.distancePerRep, in: set.poolUnit)
        let swim = set.reps == 1 ? distance : String(localized: "spoken.times \(set.reps) \(distance)")
        let ends = String(localized: "spoken.endsAt \(WallText.spoken(set.finishWall))")
        let facts = [swim, lengths(of: set), SetText.spokenRest(seconds: set.restSeconds), ends]
        return "\(heading.joined(separator: ", ")). \(facts.joined(separator: ", "))."
    }
}
