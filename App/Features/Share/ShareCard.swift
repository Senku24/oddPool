import OddPoolCore

/// The text on the share image, split into pages at row boundaries (design.md §15). Holds no pool
/// name and no notes.
struct ShareCard: Equatable {
    struct Row: Equatable, Identifiable {
        /// The set's position.
        let id: Int
        let name: String
        /// "was 8 × 50 m" on a changed set.
        let was: String?
        /// "10 × 2".
        let figure: String
        let finishWall: Wall
        let ends: String
        let distance: String
        /// "40 m each" for more than one rep.
        let each: String?
        let rest: String
    }

    struct Totals: Equatable {
        let lengths: String
        let distance: String
        let finishWall: Wall
        let ends: String
        let planned: String
    }

    struct Page: Equatable, Identifiable {
        /// 1-based.
        let id: Int
        let rows: [Row]
        let footer: String
        /// "Continues on page 2" on every page but the last.
        let continues: String?
        /// On the last page only.
        let totals: Totals?
    }

    static let rowsPerPage = 9

    let title: String
    let pool: String
    let distance: String
    let lengths: String
    let pages: [Page]
    /// VoiceOver's description of the picture.
    let spoken: String

    init(plan: SavedPlan, text: DistanceText) {
        let unit = plan.pool.unit
        title = plan.title
        pool = String(localized: "pool.chip \(text.short(plan.pool.length, in: plan.pool.unit))")
        distance = text.short(plan.actualDistance, in: unit)
        lengths = String(localized: "unit.length \(plan.totalLengths)")
        let spokenPool = String(localized: "pool.chip \(text.spoken(plan.pool.length, in: plan.pool.unit))")
        spoken = String(
            localized:
                "share.preview \(plan.title) \(spokenPool) \(lengths) \(text.spoken(plan.actualDistance, in: unit))")

        let sets = plan.sets
        let changed = sets.count(where: \.isChanged)
        let planned = String(localized: "card.planned \(text.short(plan.plannedDistance, in: plan.plannedUnit))")
        let changes =
            changed == 0 ? String(localized: "card.noneChanged") : String(localized: "card.setsChanged \(changed)")
        let totals = Totals(
            lengths: lengths, distance: distance, finishWall: plan.finishWall,
            ends: String(localized: "wall.endsAt \(WallText.name(plan.finishWall))"), planned: "\(planned) · \(changes)"
        )

        let rows = sets.map { Self.row($0, text: text) }
        let count = (rows.count + Self.rowsPerPage - 1) / Self.rowsPerPage
        pages = (0..<count).map { index in
            let start = index * Self.rowsPerPage
            let isLast = index == count - 1
            return Page(
                id: index + 1, rows: Array(rows[start..<min(start + Self.rowsPerPage, rows.count)]),
                footer: String(localized: "card.page \(index + 1) \(count)"),
                continues: isLast ? nil : String(localized: "card.continues \(index + 2)"),
                totals: isLast ? totals : nil)
        }
    }

    private static func row(_ set: PlanSet, text: DistanceText) -> Row {
        let unit = set.poolUnit
        let locale = text.locale
        let rest = set.restSeconds
        return Row(
            id: set.position, name: SetText.name(set.label, position: set.position),
            was: set.isChanged ? String(localized: "card.was \(PlanTitle.figure(set.source, text: text))") : nil,
            figure:
                "\(set.reps.formatted(.number.locale(locale))) × \(set.lengthsPerRep.formatted(.number.locale(locale)))",
            finishWall: set.finishWall, ends: String(localized: "card.ends \(WallText.name(set.finishWall))"),
            distance: text.short(set.actual, in: unit),
            each: set.reps > 1
                ? String(localized: "strategy.lengthsEach \(text.short(set.distancePerRep, in: unit))") : nil,
            rest: rest > 0 ? String(localized: "unit.second.short \(rest)") : "—")
    }
}
