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
    /// "In all, that adds 1 minute of rest." and "Warm-up and Easy are as planned."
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
        let unit = set.source.unit
        let name = SetText.name(set.label, position: set.position)
        let repChange = set.reps - set.source.reps
        var badges: [String] = []
        if repChange != 0 { badges.append(SetText.repChange(repChange)) }
        if let distance = SetText.repDistanceChange(
            from: set.source.distancePerRep, to: set.distancePerRep, unit: unit, text: text)
        {
            badges.append(distance)
        }
        if repChange != 0, set.source.restSeconds > 0 { badges.append(SetText.breakChange(repChange)) }
        let planned = String(
            localized: "spoken.times \(set.source.reps) \(text.spoken(set.source.distancePerRep, in: unit))")
        let now = String(localized: "spoken.times \(set.reps) \(text.spoken(set.distancePerRep, in: unit))")
        let swim = String(localized: "spoken.row.changed \(planned) \(now)")
        return Change(
            id: set.position, name: name, from: PlanTitle.figure(set.source, text: text),
            to: SetText.figure(reps: set.reps, distance: set.distancePerRep, unit: unit, text: text), badges: badges,
            spoken: ([name, swim] + badges).joined(separator: ", "))
    }
}
