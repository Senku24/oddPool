import OddPoolCore
import SwiftUI

/// Settings, as a sheet (design.md §8). Every change applies at once, so there is only Done.
struct SettingsScreen: View {
    let app: AppModel

    @State private var isConfirmingErase = false
    @State private var isErasing = false
    @State private var hasEraseFailed = false
    @Environment(\.dismiss) private var dismiss

    // `tint(nil)` keeps switches in the system's green (design.md §2.5).
    var body: some View {
        @Bindable var preferences = app.preferences
        NavigationStack {
            Form {
                Section {
                    LabeledContent("settings.units") {
                        UnitPicker(title: "settings.units", unit: $preferences.defaultUnit).fixedSize()
                    }
                } footer: {
                    FormNote(
                        preferences.defaultUnit == .yards
                            ? "settings.units.footer.yards" : "settings.units.footer.metres")
                }
                Section {
                    Toggle("settings.haptics", isOn: $preferences.playsHaptics).tint(nil)
                    Toggle("settings.reduced", isOn: $preferences.reducesEffects).tint(nil)
                } header: {
                    FormNote("settings.feel")
                } footer: {
                    FormNote("settings.reduced.footer")
                }
                lockScreen
                Section {
                    Button("settings.walkthrough") {
                        app.requestWalkthrough()
                        dismiss()
                    }
                    NavigationLink("settings.privacy") { PrivacyScreen() }
                    SupportRow()
                } header: {
                    FormNote("settings.about")
                }
                Section {
                    Button("settings.erase", role: .destructive) { isConfirmingErase = true }.disabled(isErasing)
                } footer: {
                    FormNote("settings.footer \(Self.version)")
                }
            }
            .tint(Palette.text)  // A sheet starts from the system blue.
            .fontDesign(.rounded)
            .scrollContentBackground(.hidden)
            .background { Palette.canvas.ignoresSafeArea() }
            .paperTopBar(hasHalftone: false)
            .navigationTitle("settings.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("action.done") { dismiss() } }
            }
            .alert("settings.erase.title", isPresented: $isConfirmingErase) {
                Button("action.cancel", role: .cancel) {}
                Button("settings.erase.action", role: .destructive, action: erase)
            } message: {
                Text("settings.erase.body")
            }
            .alert("settings.erase.failed.title", isPresented: $hasEraseFailed) {
                Button("action.close", role: .cancel) {}
            } message: {
                Text("settings.erase.failed.body")
            }
        }
    }

    private var lockScreen: some View {
        Section {
            Toggle("settings.live", isOn: activity(\.isShown)).tint(nil)
            if app.preferences.activity.isShown {
                Toggle("settings.live.hideNames", isOn: activity(\.hidesSetNames)).tint(nil)
            }
        } header: {
            FormNote("settings.live.header")
        } footer: {
            FormNote(app.preferences.activity.isShown ? "settings.live.footer" : "settings.live.footer.off")
        }
    }

    private func activity(_ setting: WritableKeyPath<WorkoutActivityPreferences, Bool>) -> Binding<Bool> {
        Binding(
            get: { app.preferences.activity[keyPath: setting] },
            set: {
                var changed = app.preferences.activity
                changed[keyPath: setting] = $0
                app.setActivityPreferences(changed)
            })
    }

    private func erase() {
        isErasing = true
        Task {
            let isErased = await app.eraseAll()
            isErasing = false
            if isErased { dismiss() } else { hasEraseFailed = true }
        }
    }

    private static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }
}
