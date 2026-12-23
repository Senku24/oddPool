import SwiftUI

extension View {
    /// A light tap when a card or button goes down, unless the Haptics setting is off (design.md §10).
    func pressFeedback(isPressed: Bool) -> some View { modifier(PressFeedback(isPressed: isPressed)) }
}

private struct PressFeedback: ViewModifier {
    let isPressed: Bool

    @Environment(\.playsHaptics) private var playsHaptics

    func body(content: Content) -> some View {
        content.sensoryFeedback(.impact(weight: .light), trigger: isPressed) { _, isDown in isDown && playsHaptics }
    }
}

/// Looks as the label does, with the light tap of every other button.
struct PlainPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.contentShape(.rect).pressFeedback(isPressed: configuration.isPressed)
    }
}
