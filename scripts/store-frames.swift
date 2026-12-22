// Puts captures of the real app into the App Store frames of design/store (design.md §17).
// Usage: swift scripts/store-frames.swift <folder with captures> <output folder> <large|medium>
import AppKit

struct Frame {
    let name: String
    let caption: [String]
    let background: UInt32
    let text: UInt32
    let edge: UInt32
}

let water: UInt32 = 0x56DFF6, cap: UInt32 = 0xFFDA44, paper: UInt32 = 0xFFF8E8, night: UInt32 = 0x081323
let ink: UInt32 = 0x101C34, mist: UInt32 = 0xB8C4E0
let frames = [
    Frame(name: "01-pool", caption: ["Your pool is 20 m.", "Now what?"], background: water, text: ink, edge: ink),
    Frame(name: "02-strategies", caption: ["Keep the count or", "match distance"], background: cap, text: ink, edge: ink),
    Frame(name: "03-walls", caption: ["Know which wall", "you finish at"], background: paper, text: ink, edge: ink),
    Frame(name: "04-deck", caption: ["Read it", "from the deck"], background: night, text: paper, edge: mist),
    Frame(name: "05-widgets", caption: ["Your plan on your", "Home Screen"], background: water, text: ink, edge: ink),
]

func color(_ hex: UInt32) -> CGColor {
    CGColor(
        srgbRed: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255, blue: CGFloat(hex & 255) / 255,
        alpha: 1)
}

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(1)
}

/// Draws one frame. Positions are in points of the 440 × 956 pt design, counted from the top left.
func draw(_ frame: Frame, _ capture: CGImage, _ size: CGSize) -> CGImage? {
    let scale = size.width / 440
    // No alpha channel: App Store Connect rejects one.
    guard let space = CGColorSpace(name: CGColorSpace.sRGB),
        let context = CGContext(
            data: nil, width: Int(size.width), height: Int(size.height), bitsPerComponent: 8, bytesPerRow: 0,
            space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
    else { return nil }
    context.setFillColor(color(frame.background))
    context.fill(CGRect(origin: .zero, size: size))
    context.translateBy(x: 0, y: size.height)
    context.scaleBy(x: scale, y: -scale)

    let phoneWidth: CGFloat = 352
    let phone = CGRect(
        x: 44, y: 212, width: phoneWidth, height: phoneWidth * CGFloat(capture.height) / CGFloat(capture.width))
    func fill(_ rect: CGRect, _ radius: CGFloat, _ hex: UInt32) {
        context.setFillColor(color(hex))
        context.addPath(CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil))
        context.fillPath()
    }
    fill(phone.insetBy(dx: -8, dy: -8).offsetBy(dx: 6, dy: 8), 52, frame.edge == ink ? ink : 0x000000)
    fill(phone.insetBy(dx: -8, dy: -8), 52, frame.edge)
    context.saveGState()
    context.addPath(CGPath(roundedRect: phone, cornerWidth: 44, cornerHeight: 44, transform: nil))
    context.clip()
    context.translateBy(x: 0, y: phone.minY * 2 + phone.height)
    context.scaleBy(x: 1, y: -1)
    context.interpolationQuality = .high
    context.draw(capture, in: phone)
    context.restoreGState()

    let base = NSFont.systemFont(ofSize: 44, weight: .black)
    let font = base.fontDescriptor.withDesign(.rounded).flatMap { NSFont(descriptor: $0, size: 44) } ?? base
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: true)
    for (index, line) in frame.caption.enumerated() {
        let text = NSAttributedString(
            string: line, attributes: [.font: font, .foregroundColor: NSColor(cgColor: color(frame.text)) ?? .black])
        text.draw(at: CGPoint(x: (440 - text.size().width) / 2, y: 68 + CGFloat(index) * 52))
    }
    return context.makeImage()
}

let arguments = CommandLine.arguments
guard arguments.count == 4, let size = ["large": CGSize(width: 1320, height: 2868), "medium": CGSize(width: 1206, height: 2622)][arguments[3]]
else { fail("usage: store-frames.swift <captures> <output> <large|medium>") }
for frame in frames {
    let source = URL(filePath: arguments[1]).appending(path: "\(frame.name).png")
    guard let capture = NSImage(contentsOf: source)?.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        print("skipped \(frame.name): no capture")
        continue
    }
    guard capture.width == Int(size.width), capture.height == Int(size.height) else {
        fail("\(frame.name) is \(capture.width) × \(capture.height), not the \(arguments[3]) size")
    }
    guard let image = draw(frame, capture, size),
        let data = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])
    else { fail("could not draw \(frame.name)") }
    let target = URL(filePath: arguments[2]).appending(path: "\(arguments[3])-\(frame.name).png")
    try data.write(to: target)
    print("wrote \(target.lastPathComponent)")
}
