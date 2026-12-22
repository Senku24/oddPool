import OddPoolCore
import SwiftUI

/// Type a pool length, with a 33⅓ m shortcut and an optional private name.
struct CustomPoolScreen: View {
    let onSave: (Pool, _ name: String) -> Void

    @State private var draft: CustomPoolDraft
    @State private var name = ""
    @State private var error: CustomPoolError?
    @FocusState private var isLengthFocused: Bool
    @Environment(\.locale) private var locale

    /// `unit` is where the picker starts; the swimmer can change it.
    init(unit: LengthUnit, onSave: @escaping (Pool, _ name: String) -> Void) {
        self.onSave = onSave
        _draft = State(initialValue: CustomPoolDraft(unit: unit))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.gutter) {
                Text("pools.length").oddFont(.callout).foregroundStyle(Palette.textSecondary)
                TextField("pools.length", text: $draft.lengthText, prompt: Text(verbatim: "25"))
                    .oddFont(.panelHero)
                    .foregroundStyle(Palette.text)
                    .keyboardType(.decimalPad)
                    .focused($isLengthFocused)
                    .padding(Space.gutter)
                    .comicSurface()
                if let error { FieldError(message: error.message) }
                Picker("editor.unit", selection: $draft.unit) {
                    Text("unit.metre.short").tag(LengthUnit.metres)
                    Text("unit.yard.short").tag(LengthUnit.yards)
                }
                .pickerStyle(.segmented)
                FlowLayout(spacing: Space.gutter) {
                    Button("pools.thirdShortcut") {
                        draft.lengthText = CustomPoolDraft.thirdText
                        draft.unit = .metres
                    }
                    .buttonStyle(ChipButtonStyle(fill: Palette.action))
                    Text("pools.third.note")
                        .oddFont(.callout)
                        .foregroundStyle(Palette.textSecondary)
                        .frame(minHeight: Space.hit)
                }
                lookalikes
                Text("pools.name").oddFont(.callout).foregroundStyle(Palette.textSecondary)
                TextField("pools.name", text: $name, prompt: Text("pools.name.placeholder"))
                    .oddFont(.body)
                    .foregroundStyle(Palette.text)
                    .padding(Space.gutter)
                    .comicSurface()
                Text("pools.name.private").oddFont(.callout).foregroundStyle(Palette.textSecondary)
            }
            .padding(Space.margin)
        }
        .background(Palette.canvas)
        .paperTopBar(hasHalftone: false)
        .navigationTitle("pools.custom.title")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) { Button("action.add", action: save) }
        }
        .onAppear { isLengthFocused = true }
        // An error describes the text it was found in, so it goes once that text changes.
        .onChange(of: draft) { error = nil }
    }

    @ViewBuilder private var lookalikes: some View {
        let text = DistanceText(locale: locale)
        let rows = draft.lookalikes(locale: locale)
        if !rows.isEmpty {
            VStack(alignment: .leading, spacing: Space.rhythm) {
                Text("pools.close.note").oddFont(.bodyStrong)
                ForEach(rows, id: \.length) { row in
                    HStack {
                        Text(text.short(row.length, in: .metres)).oddFont(.bodyStrong)
                        Spacer(minLength: Space.rhythm)
                        Text(
                            "pools.close.row \(String(localized: "unit.length \(row.lengths)")) \(text.short(row.actual, in: .metres))"
                        )
                        .oddFont(.callout)
                    }
                    .foregroundStyle(row.isTyped ? Palette.onFill : Palette.text)
                    .padding(Space.rhythm)
                    .background(
                        row.isTyped ? Palette.selected : .clear,
                        in: .rect(cornerRadius: Space.rhythm, style: .continuous)
                    )
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(row.isTyped ? .isSelected : [])
                }
            }
            .foregroundStyle(Palette.text)
            .padding(Space.gutter)
            .comicSurface()
        }
    }

    private func save() {
        switch draft.pool(locale: locale) {
        case .success(let pool): onSave(pool, name)
        case .failure(let failure):
            error = failure
            isLengthFocused = true
        }
    }
}
