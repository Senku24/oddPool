import Foundation
import Observation
import OddPoolCore

/// Shared app state: the Convert draft, the saved library, and messages about both.
///
/// Changes apply in memory first and are then written. A failed write keeps them in memory and
/// shows Try again (plan.md §8.3).
@MainActor
@Observable
final class AppModel {
    enum Tab: Hashable {
        case convert, saved, pace
    }

    enum StampKind: Equatable {
        case saved, pinned
    }

    let convert: ConvertModel
    private(set) var library = Library()
    /// Set while a library file on this phone cannot be opened.
    private(set) var unopenedLibraryFile: URL?
    /// False until the files have been read; nothing is written before that.
    private(set) var isLoaded = false
    private(set) var libraryWriteFailed = false
    private(set) var draftWriteFailed = false
    private(set) var toast: Toast?
    /// Shown briefly after Save and Pin.
    private(set) var stamp: StampKind?
    var selectedTab = Tab.convert

    private let store: any PlanStoring
    private let haptics: any Haptics
    private let now: () -> Date
    private var libraryWrite: Task<Void, Never>?
    private var draftWrite: Task<Void, Never>?

    /// Waits for typing and dragging to settle before writing the draft.
    private static let draftDelay = Duration.milliseconds(300)

    init(draft: ConvertDraft, store: any PlanStoring, haptics: any Haptics, now: @escaping () -> Date = { Date() }) {
        convert = ConvertModel(draft: draft)
        self.store = store
        self.haptics = haptics
        self.now = now
    }

    var writeFailed: Bool { libraryWriteFailed || draftWriteFailed }

    // MARK: Loading and writing

    func load() async {
        guard !isLoaded else { return }
        show(await store.loadLibrary())
        switch await store.loadDraft() {
        case .draft(let draft): convert.replace(with: draft)
        case .unreadable: toast = Toast(message: String(localized: "draft.unreadable"))
        case .none: break
        }
        isLoaded = true
    }

    /// Call whenever `convert.draft` changes.
    func draftChanged() {
        if let toast, let expected = toast.draft, expected != convert.draft { self.toast = nil }
        guard isLoaded else { return }
        draftWrite?.cancel()
        draftWrite = Task {
            try? await Task.sleep(for: Self.draftDelay)
            if !Task.isCancelled { await writeDraft() }
        }
    }

    /// Writes the draft now, e.g. when the app leaves the foreground.
    func writeDraft() async {
        guard isLoaded else { return }
        do {
            try await store.saveDraft(convert.draft)
            draftWriteFailed = false
        } catch {
            draftWriteFailed = true
        }
    }

    func retryWrites() async {
        if draftWriteFailed { await writeDraft() }
        if libraryWriteFailed {
            persistLibrary()
            await finishWriting()
        }
    }

    /// Waits for library writes already started.
    func finishWriting() async { await libraryWrite?.value }

    /// "Try again" on the recovery banner.
    func retryRecovery() async {
        await finishWriting()
        // Unwritten changes would be lost by reading the file again.
        guard !libraryWriteFailed else { return await retryWrites() }
        show(await store.retryRecovery())
    }

    private func show(_ load: LibraryLoad) {
        library = load.library
        unopenedLibraryFile = load.unopenedFile
    }

    private func changeLibrary(stamping kind: StampKind? = nil, _ change: (inout Library) -> Void) {
        change(&library)
        persistLibrary(stamping: kind)
    }

    /// Writes run one after another and always write the latest library.
    /// The stamp waits for the write, so "Saved" is never shown for something that was not stored.
    private func persistLibrary(stamping kind: StampKind? = nil) {
        libraryWrite = Task { [previous = libraryWrite] in
            await previous?.value
            do {
                try await store.saveLibrary(library)
                libraryWriteFailed = false
                if let kind { celebrate(kind) }
            } catch {
                libraryWriteFailed = true
            }
        }
    }

    // MARK: Saving and pinning

    /// The saved plan that matches what Convert shows now, if any.
    var currentPlan: SavedPlan? {
        let id = convert.mode == .quick ? convert.quick.savedPlanId : convert.workout.savedPlanId
        return library.plans.first { $0.id == id }
    }

    var canSave: Bool {
        convert.mode == .quick ? convert.quick.canSave : convert.workout.summary != nil
    }

    /// Saves what Convert shows as a new plan. Never overwrites an earlier one.
    func savePlan(text: DistanceText) {
        guard canSave, currentPlan == nil else { return }
        let rows: [WorkoutRow]
        let strategy: Strategy
        switch convert.mode {
        case .quick:
            rows = [convert.quick.row]
            strategy = convert.quick.selected?.strategy ?? .keepReps
        case .workout:
            rows = convert.workout.rows
            strategy = convert.workout.strategy
        }
        // `canSave` means these rows already converted, so this cannot fail; if it did, nothing is stamped.
        guard
            let plan = try? SavedPlan(
                title: PlanTitle.suggested(
                    rows: rows, pool: convert.pool,
                    isSample: convert.mode == .quick ? convert.quick.isSample : convert.workout.isSample, text: text),
                pool: convert.pool, rows: rows, strategy: strategy,
                returnAfterEachRep: convert.returnAfterEachRep, now: now())
        else { return }
        changeLibrary(stamping: .saved) { $0.plans.append(plan) }
        if convert.mode == .quick {
            convert.quick.markSaved(as: plan.id)
        } else {
            convert.workout.markSaved(as: plan.id)
        }
    }

    func pin(_ id: SavedPlan.ID) {
        guard library.pinnedPlanId != id, library.plans.contains(where: { $0.id == id }) else { return }
        changeLibrary(stamping: .pinned) { $0.pinnedPlanId = id }
    }

    func clearStamp() { stamp = nil }

    private func celebrate(_ kind: StampKind) {
        stamp = kind
        haptics.success()
    }

    // MARK: Saved plans

    func rename(_ id: SavedPlan.ID, to title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let index = library.plans.firstIndex(where: { $0.id == id }),
            library.plans[index].title != trimmed
        else { return }
        changeLibrary { $0.plans[index] = $0.plans[index].renamed(trimmed, now: now()) }
    }

    func duplicate(_ id: SavedPlan.ID) {
        guard let plan = library.plans.first(where: { $0.id == id }) else { return }
        let title = PlanTitle.duplicate(of: plan.title, existing: library.plans.map(\.title))
        changeLibrary { $0.plans.append(plan.duplicated(title: title, now: now())) }
        toast = Toast(message: String(localized: "saved.duplicated \(title)"))
    }

    func deletePlan(_ id: SavedPlan.ID) {
        guard library.plans.contains(where: { $0.id == id }) else { return }
        changeLibrary {
            $0.plans.removeAll { $0.id == id }
            if $0.pinnedPlanId == id { $0.pinnedPlanId = nil }
        }
    }

    func saveCopy(_ copy: SavedPlan) {
        changeLibrary(stamping: .saved) { $0.plans.append(copy) }
    }

    /// The same source rows converted for another pool, not yet saved.
    func copy(of plan: SavedPlan, for pool: Pool, text: DistanceText) -> SavedPlan? {
        try? SavedPlan(
            title: PlanTitle.copy(of: plan.title, pool: pool, text: text), pool: pool, rows: plan.sourceRows,
            strategy: plan.strategy, returnAfterEachRep: plan.returnAfterEachRep, now: now())
    }

    // MARK: Pools

    /// Adds a custom pool, or finds the same one already there.
    @discardableResult
    func addPool(_ pool: Pool, name: String?) -> StoredPool {
        let new = StoredPool(name: name, pool: pool, createdAt: now())
        if let existing = library.pools.first(where: { $0.pool == new.pool && $0.name == new.name }) { return existing }
        changeLibrary { $0.pools.append(new) }
        return new
    }

    func deletePool(_ id: StoredPool.ID) {
        guard library.pools.contains(where: { $0.id == id }) else { return }
        changeLibrary { $0.pools.removeAll { $0.id == id } }
    }

    // MARK: Draft

    /// Deletes a workout row and offers Undo, saying when the finish wall moved.
    func deleteRow(_ id: WorkoutRow.ID) {
        guard let index = convert.workout.rows.firstIndex(where: { $0.id == id }) else { return }
        let before = convert.draft
        let name = WorkoutRowCopy.name(convert.workout.rows[index], position: index + 1)
        let oldWall = convert.workout.summary?.finishWall
        convert.editWorkout { $0.delete(id) }
        var message = String(localized: "workout.deleted.noWallChange \(name)")
        if index < convert.workout.rows.count, let last = convert.workout.rows.last,
            let wall = convert.workout.summary?.finishWall, wall != oldWall
        {
            let lastName = WorkoutRowCopy.name(last, position: convert.workout.rows.count)
            message = String(localized: "workout.deleted \(name) \(lastName) \(WallText.name(wall))")
        }
        toast = Toast(message: message, undo: before, draft: convert.draft)
    }

    /// Loads the five-set demo into Workout mode.
    func loadDemo() {
        guard let draft = try? convert.draft.loadingDemo() else { return }
        replaceDraft(with: draft, message: String(localized: "draft.loaded.sample"))
        selectedTab = .convert
    }

    /// Opens a saved plan's rows as a new draft; the plan itself stays as it is.
    func editCopy(of plan: SavedPlan) {
        replaceDraft(
            with: convert.draft.loadingCopy(of: plan), message: String(localized: "draft.loaded.copy \(plan.title)"))
        selectedTab = .convert
    }

    func undo() {
        guard let draft = toast?.undo else { return }
        let replaced = toast?.isDraftReplacement ?? false
        convert.replace(with: draft)
        toast = replaced ? Toast(message: String(localized: "draft.restored")) : nil
    }

    func dismissToast(_ id: Toast.ID) {
        if toast?.id == id { toast = nil }
    }

    private func replaceDraft(with draft: ConvertDraft, message: String) {
        let before = convert.draft
        var draft = draft
        draft.isEdited = true
        convert.replace(with: draft)
        guard before.isEdited, before != draft else {
            toast = nil
            return
        }
        toast = Toast(
            message: String(localized: "draft.replaced \(message)"), undo: before, draft: convert.draft,
            isDraftReplacement: true)
    }
}
