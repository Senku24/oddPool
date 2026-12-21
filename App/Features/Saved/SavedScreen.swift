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
                    if app.writeFailed { WriteFailedNotice(app: app) }
                    if let file = app.unopenedLibraryFile { RecoveryNotice(app: app, file: file) }
                    if app.library.plans.isEmpty { empty } else { plans }
                }
                .padding(.horizontal, Space.margin)
                .padding(.vertical, Space.gutter)
            }
            .safeAreaInset(edge: .bottom) {
                ToastHost(app: app).padding(.horizontal, Space.margin).padding(.bottom, Space.gutter)
            }
            .background { ScreenBackground() }
            .navigationTitle("saved.title")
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
            heading("saved.pinned")
            menu(for: pinned) { PinnedPlanCard(plan: pinned, text: text) }
                .buttonStyle(PanelButtonStyle(isSelected: true))
            Button("saved.openDeck") { app.deck.open(pinned) }.buttonStyle(ComicButtonStyle())
        }
        if !app.library.recentPlans.isEmpty {
            heading("saved.recent")
            ForEach(app.library.recentPlans) { plan in
                menu(for: plan) { RecentPlanRow(plan: plan, text: text) }.buttonStyle(PanelButtonStyle())
            }
        }
        Text("saved.menu.tip").oddFont(.caption).foregroundStyle(Palette.textSecondary)
            .frame(maxWidth: .infinity)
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

    /// Tapping a plan opens Deck; holding it shows its actions.
    private func menu(for plan: SavedPlan, @ViewBuilder label: () -> some View) -> some View {
        Menu {
            Button("saved.openDeck", systemImage: "rectangle.portrait.on.rectangle.portrait") { app.deck.open(plan) }
            Divider()
            Button("saved.menu.rename", systemImage: "pencil") {
                newTitle = plan.title
                planToRename = plan
            }
            Button("saved.menu.duplicate", systemImage: "plus.square.on.square") { app.duplicate(plan.id) }
            Button("saved.menu.edit", systemImage: "square.and.pencil") { app.editCopy(of: plan) }
            Button("saved.menu.copy", systemImage: "water.waves") { planToCopy = plan }
            if plan.id != app.library.pinnedPlanId {
                Button("action.pinPlan", systemImage: "pin") { pinRequest = plan }
            }
            Button("share.title", systemImage: "square.and.arrow.up") { shareRequest = plan }
            Divider()
            Button("saved.menu.delete", systemImage: "trash", role: .destructive) { planToDelete = plan }
        } label: {
            label()
        } primaryAction: {
            app.deck.open(plan)
        }
        .accessibilityHint(Text("saved.menu.hint"))
    }

    private func isPresented(_ plan: Binding<SavedPlan?>) -> Binding<Bool> {
        Binding(get: { plan.wrappedValue != nil }, set: { if !$0 { plan.wrappedValue = nil } })
    }
}
