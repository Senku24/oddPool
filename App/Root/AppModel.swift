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
    let preferences: PreferencesModel
    let rating: RatingPrompt
    private(set) var library = Library()
    /// Set while a library file on this phone cannot be opened.
    private(set) var unopenedLibraryFile: URL?
    /// False until the files have been read, and while they are being erased; nothing is written then.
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
    /// The first-time walkthrough is on screen.
    var isShowingWalkthrough = false
    /// The walkthrough shows once Settings has closed.
    private(set) var isWalkthroughDue = false
    /// The walkthrough ended with "Add my first set"; Convert then opens the editor.
    var wantsFirstSet = false
    /// The workout on Convert when Deck's place in it was last checked.
    var checkedOutline: [SetOutline] = []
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
    /// Announced once everything it claims is stored; kept after a failed write for Try again.
    private var announcement: Announcement?
    private var draftWrite: Task<Void, Never>?
    private var loading: Task<Void, Never>?

    private struct Announcement {
        let stamp: StampKind
        let pinDone: PinDone?
    }

    /// Waits for typing and dragging to settle before writing the draft.
    private static let draftDelay = Duration.milliseconds(300)

    init(
        draft: ConvertDraft, store: any PlanStoring, haptics: any Haptics, deck: DeckModel, widget: WidgetModel,
        hints: HintCoordinator, preferences: PreferencesModel, rating: RatingPrompt,
        now: @escaping () -> Date = { Date() }
    ) {
        convert = ConvertModel(draft: draft)
        self.deck = deck
        self.widget = widget
        self.hints = hints
        self.preferences = preferences
        self.rating = rating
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
        case .draft(let draft): convert.replace(with: draft.withoutSample())
        case .unreadable: toast = Toast(message: String(localized: "draft.unreadable"))
        case .none: break
        }
        checkedOutline = convert.workout.outline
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
        forgetChangedDeckPosition()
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
        if !libraryWriteFailed, !widget.writeFailed { announce() }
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

    /// Erase all data: files, widget, Live Activity, hints and settings, back to a first launch.
    /// - Returns: false when something could not be erased. Nothing is cleared from memory until the
    ///   files are gone, so the app never looks empty while they are still there.
    func eraseAll() async -> Bool {
        isLoaded = false
        defer { isLoaded = true }
        draftWrite?.cancel()
        await draftWrite?.value
        await finishWriting()
        await deck.finishWriting()
        do { try await store.eraseAll() } catch { return false }
        await deck.erase()
        show(LibraryLoad(library: Library()))
        if let blank = try? ConvertDraft.blank() { convert.replace(with: blank) }
        (toast, stamp, pinDone, announcement) = (nil, nil, nil, nil)
        checkedOutline = convert.workout.outline
        (libraryWriteFailed, draftWriteFailed, isLinkMissing) = (false, false, false)
        selectedTab = .convert
        hints.erase()
        preferences.erase()
        rating.erase()
        isWalkthroughDue = true
        widget.show(nil)
        await widget.finishWriting()
        return !widget.writeFailed
    }

    /// Settings › How OddPool works. Settings closes first: one sheet cannot open over another here.
    func requestWalkthrough() { isWalkthroughDue = true }

    func showDueWalkthrough() {
        guard isWalkthroughDue else { return }
        (isWalkthroughDue, isShowingWalkthrough) = (false, true)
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

    func changeLibrary(
        stamping kind: StampKind? = nil, pinDone: PinDone? = nil, _ change: (inout Library) -> Void
    ) {
        change(&library)
        if let kind { announcement = Announcement(stamp: kind, pinDone: pinDone) }
        persistLibrary()
    }

    /// Writes run one after another and always write the latest library.
    /// The stamp waits for the write, so "Saved" is never shown for something that was not stored,
    /// and "Pinned" also waits until the widget has the plan.
    private func persistLibrary() {
        libraryWrite = Task { [previous = libraryWrite] in
            await previous?.value
            do {
                try await store.saveLibrary(library)
                libraryWriteFailed = false
                updateWidget()
                if announcement?.stamp == .pinned {
                    await widget.finishWriting()
                    guard !widget.writeFailed else { return }
                }
                announce()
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
        guard let shown = shownWorkout(id: UUID(), text: text) else { return }
        let plan = shown.renamed(
            PlanTitle.unique(shown.title, existing: library.plans.map(\.title)), now: shown.updatedAt)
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

    private func announce() {
        guard let announcement else { return }
        self.announcement = nil
        // Deleted, or another plan pinned, while the write was waiting.
        if let pinDone = announcement.pinDone, pinDone.plan.id != library.pinnedPlanId { return }
        stamp = announcement.stamp
        if let pinDone = announcement.pinDone { self.pinDone = pinDone }
        haptics.success()
    }
}
