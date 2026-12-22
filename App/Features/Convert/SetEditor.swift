import OddPoolCore
import SwiftUI

/// Edits one set: label, reps, distance per rep and unit, rest and, in a workout, this set's strategy.
/// Errors appear under their field after a save attempt; the typed text stays (design.md §5).
struct SetEditor: View {
    let title: LocalizedStringKey
    let context: SetEditorContext
    let onSave: (_ label: String, _ set: SourceSet) -> Void
    var onDuplicate: (() -> Void)?
    var onDelete: (() -> Void)?

    @State private var draft: SetDraft
    @State private var errors: [InputField: String] = [:]
    @FocusState private var focusedField: InputField?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    /// `draft` seeds the fields once; edits stay here until Done.
    init(
        title: LocalizedStringKey, draft: SetDraft, context: SetEditorContext,
        onSave: @escaping (_ label: String, _ set: SourceSet) -> Void,
        onDuplicate: (() -> Void)? = nil, onDelete: (() -> Void)? = nil
    ) {
        self.title = title
        self.context = context
        self.onSave = onSave
        self.onDuplicate = onDuplicate
        self.onDelete = onDelete
        _draft = State(initialValue: draft)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent("editor.label") {
                        TextField("editor.label.placeholder", text: $draft.label).multilineTextAlignment(.trailing)
                    }
                }
                numbers
                if case .workout(let pool, let strategy, let returns) = context {
                    SetStrategySection(
                        set: draft.validate().set, pool: pool, workoutStrategy: strategy, returnAfterEachRep: returns,
                        text: DistanceText(locale: locale), override: $draft.strategyOverride)
                }
                actions
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(title)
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

    /// Comic panels on the form's own background, with room for their shadows.
    private var numbers: some View {
        Section {
            Group {
                field(.reps, title: "editor.reps", scale: .reps, text: $draft.repsText)
                VStack(spacing: Space.gutter) {
                    field(
                        .distancePerRep, title: "editor.distance", unit: DistanceText.shortUnit(draft.unit),
                        scale: .swimDistance(draft.unit), keyboard: .decimalPad, text: $draft.distanceText)
                    Picker("editor.unit", selection: $draft.unit) {
                        Text("unit.metre.short").tag(LengthUnit.metres)
                        Text("unit.yard.short").tag(LengthUnit.yards)
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: draft.unit) { errors[.distancePerRep] = nil }
                }
                field(
                    .rest, title: "editor.rest", unit: String(localized: "unit.second.unit"), scale: .restSeconds,
                    text: $draft.restText)
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: Space.rhythm, leading: 0, bottom: Space.gutter, trailing: Space.shadow))
        }
    }

    @ViewBuilder private var actions: some View {
        if onDuplicate != nil || onDelete != nil {
            Section {
                if let onDuplicate {
                    Button("editor.duplicate", systemImage: "plus.square.on.square") {
                        onDuplicate()
                        dismiss()
                    }
                }
                if let onDelete {
                    Button("editor.delete", systemImage: "trash", role: .destructive) {
                        onDelete()
                        dismiss()
                    }
                }
            }
        }
    }

    private func field(
        _ field: InputField, title: LocalizedStringKey, unit: String? = nil, scale: NumberScale,
        keyboard: UIKeyboardType = .numberPad, text: Binding<String>
    ) -> some View {
        VStack(alignment: .leading, spacing: Space.gutter) {
            // A dash marks an empty field.
            NumberField(
                title: title, prompt: Text(verbatim: "–"), unit: unit, scale: scale, isInvalid: errors[field] != nil,
                showsTitle: true, text: text
            )
            .keyboardType(keyboard)
            .focused($focusedField, equals: field)
            // An error describes the text it was found in, so it goes once that text changes.
            .onChange(of: text.wrappedValue) { errors[field] = nil }
            if let message = errors[field] { FieldError(message: message) }
        }
    }

    private func save() {
        let outcome = draft.validate()
        errors = outcome.errors
        guard let set = outcome.set else {
            focusedField = [InputField.reps, .distancePerRep, .rest].first { outcome.errors[$0] != nil }
            return
        }
        onSave(draft.label, set)
        dismiss()
    }
}
