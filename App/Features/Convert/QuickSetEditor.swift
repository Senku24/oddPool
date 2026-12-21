import OddPoolCore
import SwiftUI

/// Edits the Quick set: reps, distance per rep and its unit, rest. Errors appear under their field
/// only after a save attempt; the typed text stays (design.md §5 Error field).
struct QuickSetEditor: View {
    let onSave: (SourceSet) -> Void

    @State private var draft: QuickSetDraft
    @State private var errors: [InputField: String] = [:]
    @FocusState private var focusedField: InputField?
    @Environment(\.dismiss) private var dismiss

    init(set: SourceSet, locale: Locale, onSave: @escaping (SourceSet) -> Void) {
        self.onSave = onSave
        _draft = State(initialValue: QuickSetDraft(set: set, locale: locale))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    field(.reps, title: "editor.reps", text: $draft.repsText, keyboard: .numberPad)
                    field(.distancePerRep, title: "editor.distance", text: $draft.distanceText, keyboard: .decimalPad)
                    Picker("editor.unit", selection: $draft.unit) {
                        Text("unit.metre.short").tag(LengthUnit.metres)
                        Text("unit.yard.short").tag(LengthUnit.yards)
                    }
                    .pickerStyle(.segmented)
                    field(.rest, title: "editor.rest", text: $draft.restText, keyboard: .numberPad)
                }
            }
            .navigationTitle("editor.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("action.cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("action.done", action: save)
                }
            }
        }
    }

    private func field(_ field: InputField, title: LocalizedStringKey, text: Binding<String>, keyboard: UIKeyboardType)
        -> some View
    {
        VStack(alignment: .leading, spacing: Space.rhythm / 2) {
            LabeledContent(title) {
                TextField(title, text: text)
                    .keyboardType(keyboard)
                    .multilineTextAlignment(.trailing)
                    .focused($focusedField, equals: field)
            }
            if let message = errors[field] {
                Label(message, systemImage: "exclamationmark.triangle.fill")
                    .oddFont(.callout)
                    .foregroundStyle(Palette.onFill)
                    .padding(Space.rhythm)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Palette.changed, in: .rect(cornerRadius: Space.rhythm, style: .continuous))
            }
        }
    }

    private func save() {
        let outcome = draft.validate()
        errors = outcome.errors
        guard let set = outcome.set else {
            focusedField = [InputField.reps, .distancePerRep, .rest].first { outcome.errors[$0] != nil }
            return
        }
        onSave(set)
        dismiss()
    }
}
