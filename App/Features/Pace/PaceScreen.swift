import OddPoolCore
import SwiftUI

/// The Pace tab: a distance and a time in, a steady pace out (design.md §8). It only estimates: it
/// changes no plan, no rest and no pool on Convert.
struct PaceScreen<PoolsSheet: View>: View {
    let app: AppModel
    @Binding var isShowingSettings: Bool
    /// The Pools sheet, supplied by the root so features do not import each other.
    @ViewBuilder let poolsSheet: (_ pool: Pool, _ onPick: @escaping (Pool) -> Void) -> PoolsSheet

    @State private var draft: PaceDraft
    /// A pool picked here; otherwise the one on Convert.
    @State private var pickedPool: Pool?
    @State private var isShowingPools = false
    @FocusState private var focus: PaceDraft.Field?
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(
        app: AppModel, isShowingSettings: Binding<Bool>,
        @ViewBuilder poolsSheet: @escaping (_ pool: Pool, _ onPick: @escaping (Pool) -> Void) -> PoolsSheet
    ) {
        self.app = app
        _isShowingSettings = isShowingSettings
        self.poolsSheet = poolsSheet
        _draft = State(initialValue: PaceDraft(unit: app.preferences.defaultUnit))
    }

    var body: some View {
        let outcome = draft.outcome(pool: pool, locale: locale)
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.margin) {
                    ScreenTitle(title: "pace.title")
                    distance(outcome)
                    time(outcome)
                    result(outcome)
                }
                .padding(.horizontal, Space.margin)
                .padding(.bottom, Space.gutter)
            }
            .scrollDismissesKeyboard(.interactively)
            .background { ScreenBackground() }
            .paperTopBar()
            .unshownNavigationTitle("pace.title")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("settings.title", systemImage: "gearshape") { isShowingSettings = true }
                }
                // Number pads have no Return key.
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("action.done") { focus = nil }
                }
            }
            .sheet(isPresented: $isShowingPools) { poolsSheet(pool) { pickedPool = $0 } }
        }
        .onChange(of: app.convert.pool) { pickedPool = nil }
        .onChange(of: app.preferences.defaultUnit) { _, unit in
            if draft.distanceText.isEmpty { draft.unit = unit }
        }
    }

    private var pool: Pool { pickedPool ?? app.convert.pool }
    private var text: DistanceText { DistanceText(locale: locale) }

    private func distance(_ outcome: PaceDraft.Outcome) -> some View {
        VStack(alignment: .leading, spacing: Space.rhythm) {
            label("pace.distance")
            stack {
                PaceField(
                    title: "pace.distance", prompt: Text("pace.placeholder"), unit: DistanceText.shortUnit(draft.unit),
                    isInvalid: message(outcome, .distance) != nil, text: $draft.distanceText
                )
                .keyboardType(.decimalPad)
                .focused($focus, equals: .distance)
                Picker("editor.unit", selection: $draft.unit) {
                    Text("unit.metre.short").tag(LengthUnit.metres)
                    Text("unit.yard.short").tag(LengthUnit.yards)
                }
                .pickerStyle(.segmented)
                .fixedSize()
                .frame(minHeight: Space.hit)
            }
            if let message = message(outcome, .distance) { FieldError(message: message) }
        }
    }

    private func time(_ outcome: PaceDraft.Outcome) -> some View {
        VStack(alignment: .leading, spacing: Space.rhythm) {
            label("pace.time")
            stack {
                PaceField(
                    title: "pace.minutes", prompt: Text(0, format: .number),
                    unit: String(localized: "unit.minute.short"),
                    isInvalid: message(outcome, .minutes) != nil, text: $draft.minutesText
                )
                .focused($focus, equals: .minutes)
                if !dynamicTypeSize.isAccessibilitySize {
                    Text(verbatim: ":").oddFont(.panelHero).foregroundStyle(Palette.text).accessibilityHidden(true)
                }
                PaceField(
                    title: "pace.seconds", prompt: Text(verbatim: "00"), unit: String(localized: "unit.second.unit"),
                    isInvalid: message(outcome, .seconds) != nil, text: $draft.secondsText
                )
                .focused($focus, equals: .seconds)
            }
            .keyboardType(.numberPad)
            if let message = message(outcome, .minutes) ?? message(outcome, .seconds) { FieldError(message: message) }
        }
    }

    @ViewBuilder private func result(_ outcome: PaceDraft.Outcome) -> some View {
        switch outcome {
        case .incomplete:
            EmptyPanel(
                pose: .idle, title: "pace.empty.title",
                message: draft.unit == .yards ? "pace.empty.body.yards" : "pace.empty.body"
            ) {}
        case .invalid:
            EmptyView()
        case .pace(let perHundred, let perLength):
            PaceResultPanel(
                perHundred: perHundred, perLength: perLength, unit: draft.unit, pool: pool, text: text,
                onPool: {
                    focus = nil
                    isShowingPools = true
                })
            Text("pace.note").oddFont(.callout).foregroundStyle(Palette.textSecondary)
        }
    }

    private func label(_ title: LocalizedStringKey) -> some View {
        Text(title).oddFont(.callout).foregroundStyle(Palette.textSecondary).accessibilityHidden(true)
    }

    /// Side by side, or stacked at accessibility text sizes.
    private func stack(@ViewBuilder _ content: () -> some View) -> some View {
        let layout =
            dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Space.gutter))
            : AnyLayout(HStackLayout(spacing: Space.gutter))
        return layout(content)
    }

    private func message(_ outcome: PaceDraft.Outcome, _ field: PaceDraft.Field) -> String? {
        if case .invalid(field, let message) = outcome { message } else { nil }
    }
}
