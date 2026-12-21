import CoreGraphics
import Foundation
import ImageIO
import SwiftUI
import UniformTypeIdentifiers

/// Draws each page once and writes it as an opaque PNG in a temporary folder.
@MainActor
enum ShareCardRenderer {
    enum ExportError: Error, Equatable {
        case writeFailed
    }

    /// One image per page, or `nil` if any page could not be drawn: a missing page is never silent.
    static func images(of card: ShareCard) -> [CGImage]? {
        let images = card.pages.compactMap { page -> CGImage? in
            let renderer = ImageRenderer(content: ShareCardView(card: card, page: page))
            renderer.scale = ShareCardMetrics.scale
            renderer.isOpaque = true
            return renderer.cgImage
        }
        return images.count == card.pages.count ? images : nil
    }

    static var folder: URL { .temporaryDirectory.appending(path: "Share", directoryHint: .isDirectory) }

    /// Replaces any earlier export.
    static func write(_ images: [CGImage], to folder: URL = folder) throws(ExportError) -> [URL] {
        cleanUp(folder)
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        } catch {
            throw .writeFailed
        }
        var urls: [URL] = []
        for (index, image) in images.enumerated() {
            let name =
                images.count == 1
                ? String(localized: "share.fileName") : String(localized: "share.fileName.page \(index + 1)")
            let url = folder.appending(path: "\(name).png")
            guard
                let destination = CGImageDestinationCreateWithURL(
                    url as CFURL, UTType.png.identifier as CFString, 1, nil)
            else { throw .writeFailed }
            CGImageDestinationAddImage(destination, image, nil)
            guard CGImageDestinationFinalize(destination) else { throw .writeFailed }
            urls.append(url)
        }
        return urls
    }

    static func cleanUp(_ folder: URL = folder) { try? FileManager.default.removeItem(at: folder) }
}
