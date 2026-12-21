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
    let deck: DeckModel
    let widget: WidgetModel
    let hints: HintCoordinator
    private(set) var library = Library()
    /// Set while a library file on this phone cannot be opened.
    private(set) var unopenedLibraryFile: URL?
    /// False until the files have been read; nothing is written before that.
    private(set) var isLoaded = false
    private(set) var libraryWriteFailed = false
    private(set) var draftWriteFailed = false
    var toast: Toast?
    /// Shown briefly after Save and Pin.
    private(set) var stamp: StampKind?
    /// The sheet after a pin.
    private(set) var pinDone: PinDone?
    /// Convert shows a sheet, which then hosts Deck.
    var isConvertSheetOpen = false
    /// A link named a workout that is not here; Saved says so until the swimmer moves on.
    var isLinkMissing = false
    /// The draft the walls hint appeared with.
    var wallsHintDraft: ConvertDraft?
    var selectedTab = Tab.convert {
        didSet {
            guard oldValue == .saved, selectedTab != .saved else { return }
            isLinkMissing = false
            if showsSavedHint { hints.markSeen(.savedMenu) }
        }
    }

    private let store: any PlanStoring
    private let haptics: any Haptics
    let now: () -> Date
    private var libraryWrite: Task<Void, Never>?
    private var draftWrite: Task<Void, Never>?
    private var loading: Task<Void, Never>?

    /// Waits for typing and dragging to settle before writing the draft.
    private static let draftDelay = Duration.milliseconds(300)

    init(
        draft: ConvertDraft, store: any PlanStoring, haptics: any Haptics, deck: DeckModel, widget: WidgetModel,
        hints: HintCoordinator,
        now: @escaping () -> Date = { Date() }
    ) {
        convert = ConvertModel(draft: draft)
        self.deck = deck
        self.widget = widget
        self.hints = hints
        self.store = store
        self.haptics = haptics
        self.now = now
    }

    var writeFailed: Bool { libraryWriteFailed || draftWriteFailed || deck.writeFailed || widget.writeFailed }

    // MARK: Loading and writing

    /// Reads the files once, however many callers wait for them (the first screen, a link, the
    /// Lock Screen button).
    func load() async {
        if loading == nil { loading = Task { await readFiles() } }
        await loading?.value
    }

    private func readFiles() async {
        show(await store.loadLibrary())
        switch await store.loadDraft() {
        case .draft(let draft): convert.replace(with: draft)
        case .unreadable: toast = Toast(message: String(localized: "draft.unreadable"))
        case .none: break
        }
        await deck.load()
        await deck.restoreRunning(plan: plan(withId:))
        startHints()
        updateWidget()
        isLoaded = true
    }

    /// Call whenever `convert.draft` changes.
    func draftChanged() {
        if let toast, let expected = toast.draft, expected != convert.draft { self.toast = nil }
        guard isLoaded else { return }
        retireConvertHints()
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
        await deck.retryWrite()
        await widget.retryWrite()
    }

    /// Waits for library writes already started.
    func finishWriting() async {
        await libraryWrite?.value
        await widget.finishWriting()
    }

    /// "Try again" on the recovery banner.
    func retryRecovery() async {
        await finishWriting()
        // Unwritten changes would be lost by reading the file again.
        guard !libraryWriteFailed else { return await retryWrites() }
        show(await store.retryRecovery())
        updateWidget()
    }

    private func show(_ load: LibraryLoad) {
        library = load.library
        unopenedLibraryFile = load.unopenedFile
    }

    /// The widget shows the pinned plan. While a library file cannot be opened its pin may come back,
    /// so the widget then keeps what it has.
    private func updateWidget() {
        guard library.pinnedPlan != nil || unopenedLibraryFile == nil else { return }
        widget.show(library.pinnedPlan.map { WidgetSnapshot(plan: $0, text: DistanceText(), now: now()) })
    }

    private func changeLibrary(
        stamping kind: StampKind? = nil, pinDone: PinDone? = nil, _ change: (inout Library) -> Void
    ) {
        change(&library)
        persistLibrary(stamping: kind, pinDone: pinDone)
    }

    /// Writes run one after another and always write the latest library.
    /// The stamp waits for the write, so "Saved" is never shown for something that was not stored.
    private func persistLibrary(stamping kind: StampKind? = nil, pinDone: PinDone? = nil) {
        libraryWrite = Task { [previous = libraryWrite] in
            await previous?.value
            do {
                try await store.saveLibrary(library)
                libraryWriteFailed = false
                updateWidget()
                if let kind { celebrate(kind) }
                if let pinDone { self.pinDone = pinDone }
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
        // `canSave` means these rows already converted, so this cannot fail; if it did, nothing is stamped.
        guard let plan = shownWorkout(id: UUID(), text: text) else { return }
        changeLibrary(stamping: .saved) { $0.plans.append(plan) }
        if convert.mode == .quick {
            convert.quick.markSaved(as: plan.id)
        } else {
            convert.workout.markSaved(as: plan.id)
        }
    }

    func pin(_ id: SavedPlan.ID) {
        guard library.pinnedPlanId != id, let plan = library.plans.first(where: { $0.id == id }) else { return }
        let done = PinDone(
            plan: plan, replacedTitle: library.pinnedPlan?.title, showsSteps: hints.isAvailable(.widgetSteps))
        changeLibrary(stamping: .pinned, pinDone: done) { $0.pinnedPlanId = id }
    }

    func closePinDone() {
        if pinDone?.showsSteps == true { hints.markSeen(.widgetSteps) }
        pinDone = nil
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
        forgetOldDeckPositions()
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
}
