import SwiftUI

/// The top of a screen: only its controls, on the page itself (design.md §7).
///
/// There is no bar to see. Content scrolls away under plain paper, so nothing shows blurred or tinted
/// behind the clock and the buttons. The paper repeats the page's halftone corner, so it has no seam.
/// It would also cover a large navigation title: use `ScreenTitle` instead.
struct PaperTopBar: ViewModifier {
    /// False on sheets, whose page has no halftone.
    var hasHalftone: Bool

    func body(content: Content) -> some View {
        content
            .modifier(HiddenTopEdgeEffect())
            .overlay(alignment: .top) {
                GeometryReader { proxy in
                    let height = proxy.safeAreaInsets.top
                    ZStack {
                        Palette.canvas
                        if hasHalftone { HalftoneCorners(style: .topBar) }
                    }
                    .frame(height: height)
                    .offset(y: -height)
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
            .toolbarBackground(.hidden, for: .navigationBar)
    }
}

/// iOS 26 and later blur whatever scrolls under a bar. The paper does that job here.
private struct HiddenTopEdgeEffect: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26, *) { content.scrollEdgeEffectHidden(for: .top) } else { content }
    }
}

extension View {
    /// Shows a screen's top controls on plain paper instead of a translucent bar.
    func paperTopBar(hasHalftone: Bool = true) -> some View { modifier(PaperTopBar(hasHalftone: hasHalftone)) }
}
