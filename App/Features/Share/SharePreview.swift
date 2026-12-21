import SwiftUI

/// The drawn pages, one at a time, scaled to fit.
struct SharePreview: View {
    let images: [CGImage]
    let description: String

    var body: some View {
        Group {
            if images.count > 1 {
                TabView {
                    ForEach(images.indices, id: \.self) { index in
                        page(images[index], label: "\(description), \(position(index))")
                            // Clear of the page dots.
                            .padding(.bottom, Space.hit)
                    }
                }
                .tabViewStyle(.page)
                .indexViewStyle(.page(backgroundDisplayMode: .always))
            } else if let image = images.first {
                page(image, label: description)
            } else {
                Color.clear
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func position(_ index: Int) -> String { String(localized: "card.page \(index + 1) \(images.count)") }

    private func page(_ image: CGImage, label: String) -> some View {
        Image(image, scale: ShareCardMetrics.scale, label: Text(label))
            .resizable()
            .scaledToFit()
            .accessibilityIgnoresInvertColors()
    }
}
