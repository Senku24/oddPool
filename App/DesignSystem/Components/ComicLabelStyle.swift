import SwiftUI

/// Icon beside its word on a comic button. A `List` lays plain labels out as rows of its own, and at
/// large text sizes drops the word.
struct ComicLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Space.rhythm) {
            configuration.icon
            configuration.title
        }
    }
}
