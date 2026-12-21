import OddPoolCore
import SwiftUI

/// Shown in place of a result if conversion fails. Validated inputs cannot overflow, so this is a
/// safety net that says what happened instead of showing nothing (agents.md §3).
struct ConversionErrorNotice: View {
    let error: ValidationError

    var body: some View {
        Label("error.distance", systemImage: "exclamationmark.triangle.fill")
            .oddFont(.callout)
            .foregroundStyle(Palette.onFill)
            .padding(Space.gutter)
            .frame(maxWidth: .infinity, alignment: .leading)
            .comicSurface(fill: Palette.changed)
    }
}
