import Foundation
import OddPoolCore

/// What the summary says changed: one entry per changed set, then rest and the unchanged sets.
struct SummaryCopy: Equatable {
    struct Change: Equatable, Identifiable {
        /// The set's position.
        let id: Int
        let name: String
        let from: String
        let to: String
        let badges: [String]
        let spoken: String
    }

    let changes: [Change]
    /// "Total rest increases by 1 minute." and "Warm-up and Easy are as planned."
    let notes: [String]

    init(plan: SavedPlan, sets: [PlanSet], text: DistanceText) {
        changes = sets.filter(\.isChanged).map { Self.change($0, text: text) }
        let unchanged = sets.filter { !$0.isChanged }.map { SetText.name($0.label, position: $0.position) }
        var notes: [String] = []
        if let rest = RepChangeText.summary(of: plan.repChanges, locale: text.locale) { notes.append(rest) }
        if let only = unchanged.first, unchanged.count == 1 {
            notes.append(String(localized: "summary.unchanged.one \(only)"))
        } else if !unchanged.isEmpty {
            let names = unchanged.formatted(.list(type: .and).locale(text.locale))
            notes.append(String(localized: "summary.unchanged \(names)"))
        }
        self.notes = notes
    }

    private static func change(_ set: PlanSet, text: DistanceText) -> Change {
        let name = SetText.name(set.label, position: set.position)
        let planned = String(
            localized: "spoken.times \(set.source.reps) \(text.spoken(set.source.distancePerRep, in: set.source.unit))")
        let now = String(localized: "spoken.times \(set.reps) \(text.spoken(set.distancePerRep, in: set.poolUnit))")
        let swim = String(localized: "spoken.row.changed \(planned) \(now)")
        return Change(
            id: set.position, name: name, from: PlanTitle.figure(set.source, text: text),
            to: SetText.figure(reps: set.reps, distance: set.distancePerRep, unit: set.poolUnit, text: text),
            badges: badges(set, text: text),
            spoken: ([name, swim] + badges(set, text: text, isSpoken: true)).joined(separator: ", "))
    }

    /// Long units when `isSpoken`.
    private static func badges(_ set: PlanSet, text: DistanceText, isSpoken: Bool = false) -> [String] {
        let repChange = set.reps - set.source.reps
        return [
            repChange == 0
                ? nil : SetText.timesChange(from: set.source.reps, to: set.reps, isSpoken: isSpoken),
            SetText.repDistanceChange(
                from: set.source.distancePerRep, to: set.distancePerRep, unit: set.source.unit, text: text,
                isSpoken: isSpoken),
            SetText.restChange(seconds: repChange * set.source.restSeconds, isSpoken: isSpoken),
        ].compactMap { $0 }
    }
}
