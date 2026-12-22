import SwiftUI

/// An inline error under its field: warning glyph, one line, Punch fill (design.md §5). It appears
/// away from VoiceOver’s place on the screen, so it is also announced.
struct FieldError: View {
    let message: String

    var body: some View {
        Label(message, systemImage: "exclamationmark.triangle.fill")
            .oddFont(.callout)
            .foregroundStyle(Palette.onFill)
            .padding(Space.rhythm)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.changed, in: .rect(cornerRadius: Space.rhythm, style: .continuous))
            .onChange(of: message, initial: true) { announce() }
    }

    private func announce() {
        var announcement = AttributedString(message)
        // Said even while VoiceOver is reading the field that focus moves to.
        announcement.accessibilitySpeechAnnouncementPriority = .high
        AccessibilityNotification.Announcement(announcement).post()
    }
}
