import SwiftUI

/// The three things to do with what is on screen: Add sets (Add workouts in Workout) and Save on the left half, Start workout on the
/// right half.
///
/// A view of its own because it reads the rows and the saved plans: only the bar redraws when they
/// change, not the screen around the workout list.
struct ConvertBottomBar: View {
    let app: AppModel
    let text: DistanceText
    @Binding var sheet: ConvertSheet?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(spacing: Space.gutter) {
                start
                add
                save
            }
        } else {
            HStack(spacing: Space.gutter) {
                HStack(spacing: Space.gutter) {
                    add
                    save
                }
                .frame(maxWidth: .infinity)
                start.frame(maxWidth: .infinity)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var convert: ConvertModel { app.convert }

    private var start: some View {
        Button("deck.start") { app.startShownWorkout(text: text) }
            .buttonStyle(ComicButtonStyle(kind: .go))
            .disabled(!app.canSave)
    }

    private var add: some View {
        Button(action: addSet) { SmallActionLabel(title: addTitle, icon: "plus") }
            .buttonStyle(PanelButtonStyle())
            .disabled(convert.workout.isFull)
    }

    private var addTitle: LocalizedStringKey { convert.mode == .workout ? "action.addWorkout" : "action.addSet" }

    @ViewBuilder private var save: some View {
        if app.currentPlan == nil {
            Button {
                app.savePlan(text: text)
            } label: {
                SmallActionLabel(title: "action.save", icon: "bookmark")
            }
            .buttonStyle(PanelButtonStyle())
            .disabled(!app.canSave)
        } else {
            Button {
                app.selectedTab = .saved
            } label: {
                SmallActionLabel(title: "action.saved", icon: "bookmark.fill")
            }
            .buttonStyle(PanelButtonStyle())
            .accessibilityHint(Text("action.saved.hint"))
        }
    }

    /// From Quick, the set shown there joins the workout first. With no set yet, it is the one to enter.
    private func addSet() {
        if convert.mode == .quick {
            guard !convert.quick.isBlank else {
                sheet = .quickSet
                return
            }
            convert.addQuickSetToWorkout()
        }
        if !convert.workout.isFull { sheet = .newSet }
    }
}

/// An icon over one or two short words, which may take two lines, for the two smaller buttons.
private struct SmallActionLabel: View {
    let title: LocalizedStringKey
    let icon: String

    var body: some View {
        VStack(spacing: Space.rhythm / 4) {
            Image(systemName: icon).oddFont(.callout)
            Text(title).oddFont(.caption).multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.8)
        }
        .padding(.horizontal, Space.rhythm / 2)
        .frame(maxWidth: .infinity, minHeight: Space.deckButton, maxHeight: .infinity)
    }
}
