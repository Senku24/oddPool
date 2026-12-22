import SwiftUI

/// The Saved tab: pinned plan, recent workouts, and recovery when the file cannot be opened.
struct SavedScreen: View {
    let app: AppModel
    @Binding var isShowingSettings: Bool

    @State private var pinRequest: SavedPlan?
    @State private var shareRequest: SavedPlan?
    @State private var planToDelete: SavedPlan?
    @State private var planToRename: SavedPlan?
    @State private var planToCopy: SavedPlan?
    @State private var newTitle = ""
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.gutter) {
                    ScreenTitle(title: "saved.title")
                    if app.writeFailed { WriteFailedNotice(app: app) }
                    if app.isLinkMissing {
                        NoticePanel(
                            title: "link.missing.title",
                            message: app.library.plans.isEmpty ? nil : "link.missing.body"
                        ) { Button("hint.dismiss") { app.isLinkMissing = false } }
                    }
                    if let file = app.unopenedLibraryFile { RecoveryNotice(app: app, file: file) }
                    if app.library.plans.isEmpty { empty } else { plans }
                }
                .padding(.horizontal, Space.margin)
                .padding(.bottom, Space.gutter)
            }
            .safeAreaInset(edge: .bottom) {
                ToastHost(app: app).padding(.horizontal, Space.margin).padding(.bottom, Space.gutter)
            }
            .background { ScreenBackground() }
            .paperTopBar()
            .unshownNavigationTitle("saved.title")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("settings.title", systemImage: "gearshape") { isShowingSettings = true }
                }
            }
            .pinConfirmation(request: $pinRequest, app: app)
            .shareFlow(request: $shareRequest)
            .sheet(item: $planToCopy) { CopyForPoolSheet(app: app, plan: $0) }
            .alert("saved.rename.title", isPresented: isPresented($planToRename), presenting: planToRename) { plan in
                TextField("saved.rename.title", text: $newTitle)
                Button("action.cancel", role: .cancel) {}
                Button("action.done") { app.rename(plan.id, to: newTitle) }
            }
            .alert(
                "saved.delete.title \(planToDelete?.title ?? "")", isPresented: isPresented($planToDelete),
                presenting: planToDelete
            ) { plan in
                Button("action.cancel", role: .cancel) {}
                Button("saved.menu.delete", role: .destructive) { app.deletePlan(plan.id) }
            } message: { _ in
                Text("saved.delete.body")
            }
        }
    }

    private var text: DistanceText { DistanceText(locale: locale) }

    @ViewBuilder private var plans: some View {
        if let pinned = app.library.pinnedPlan {
            menu(for: pinned) { PinnedPlanCard(plan: pinned, text: text) }
                .buttonStyle(PanelButtonStyle(isSelected: true))
                .overlay(alignment: .topTrailing) { moreButton(for: pinned, color: Palette.onFill) }
                .accessibilityElement(children: .contain)
            Button("saved.openDeck") { app.deck.open(pinned) }.buttonStyle(ComicButtonStyle(kind: .go))
        }
        if !app.library.recentPlans.isEmpty {
            heading("saved.recent")
            ForEach(app.library.recentPlans) { plan in
                menu(for: plan) { RecentPlanRow(plan: plan, text: text) }
                    .buttonStyle(PanelButtonStyle())
                    .overlay(alignment: .topTrailing) { moreButton(for: plan, color: Palette.text) }
                    .accessibilityElement(children: .contain)
            }
        }
        HintSlot(text: String(localized: "hint.savedMenu"), isShown: app.showsSavedHint) {
            app.hints.markSeen(.savedMenu)
        }
    }

    @ViewBuilder private var empty: some View {
        if app.unopenedLibraryFile == nil {
            EmptyPanel(pose: .idle, title: "saved.empty.title", message: "saved.empty.body") {
                Button("saved.empty.action", action: app.loadDemo).buttonStyle(ComicButtonStyle())
            }
        } else {
            EmptyPanel(pose: .puzzled, title: "saved.recovery.empty.title", message: "saved.recovery.empty.body") {}
        }
    }

    private func heading(_ title: LocalizedStringKey) -> some View {
        Text(title).oddFont(.callout).foregroundStyle(Palette.textSecondary).accessibilityAddTraits(.isHeader)
    }

    /// Tapping a plan opens Deck; holding it shows its actions, like the … button.
    private func menu(for plan: SavedPlan, @ViewBuilder label: () -> some View) -> some View {
        Menu {
            actions(for: plan)
        } label: {
            label()
        } primaryAction: {
            app.deck.open(plan)
        }
        .accessibilityHint(Text("saved.menu.hint"))
    }

    /// "…" in the corner. The cards keep `Space.hit` free for it.
    private func moreButton(for plan: SavedPlan, color: Color) -> some View {
        Menu {
            actions(for: plan)
        } label: {
            Image(systemName: "ellipsis")
                .oddFont(.bodyStrong)
                // Larger would not fit its 44 points.
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .foregroundStyle(color)
                .frame(width: Space.hit, height: Space.hit)
                .contentShape(.rect)
        }
        .accessibilityLabel(Text("saved.menu.more \(plan.title)"))
        // Read after the plan itself.
        .accessibilitySortPriority(-1)
    }

    @ViewBuilder private func actions(for plan: SavedPlan) -> some View {
        item("saved.openDeck", "rectangle.portrait.on.rectangle.portrait") { app.deck.open(plan) }
        Divider()
        item("saved.menu.rename", "pencil") {
            newTitle = plan.title
            planToRename = plan
        }
        item("saved.menu.duplicate", "plus.square.on.square") { app.duplicate(plan.id) }
        item("saved.menu.edit", "square.and.pencil") { app.editCopy(of: plan) }
        item("saved.menu.copy", "water.waves") { planToCopy = plan }
        if plan.id != app.library.pinnedPlanId {
            item("action.pinPlan", "pin") { pinRequest = plan }
        }
        item("share.title", "square.and.arrow.up") { shareRequest = plan }
        Divider()
        item("saved.menu.delete", "trash", role: .destructive) { planToDelete = plan }
    }

    /// A menu action. Using one shows the swimmer found the menu, so its hint has done its job.
    private func item(
        _ title: LocalizedStringKey, _ icon: String, role: ButtonRole? = nil, action: @escaping () -> Void
    ) -> some View {
        Button(title, systemImage: icon, role: role) {
            app.hints.markSeen(.savedMenu)
            action()
        }
    }

    private func isPresented(_ plan: Binding<SavedPlan?>) -> Binding<Bool> {
        Binding(get: { plan.wrappedValue != nil }, set: { if !$0 { plan.wrappedValue = nil } })
    }
}
