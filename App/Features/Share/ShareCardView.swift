import OddPoolCore
import SwiftUI

/// One page of the share image: always light, opaque, fixed size (design.md §15).
struct ShareCardView: View {
    let card: ShareCard
    let page: ShareCard.Page

    private typealias Metrics = ShareCardMetrics

    var body: some View {
        VStack(spacing: 0) {
            header
            columnTitles
            ForEach(page.rows) { row in
                ShareCardRow(row: row)
                if row.id != page.rows.last?.id { rule }
            }
            if let totals = page.totals { ShareCardTotals(totals: totals) }
            if let continues = page.continues {
                Text(continues).font(ShareCardFont.note)
                    .frame(maxWidth: .infinity, minHeight: Metrics.continuesHeight, alignment: .leading)
            }
            Spacer(minLength: 0)
            footer
        }
        .padding(.horizontal, Metrics.margin)
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .foregroundStyle(Palette.Brand.ink)
        .frame(width: Metrics.width, height: Metrics.height(of: card))
        .background(alignment: .top) {
            VStack(spacing: 0) {
                Palette.Brand.water.frame(height: Metrics.headerHeight - Metrics.outline)
                Palette.Brand.ink.frame(height: Metrics.outline)
            }
        }
        .clipShape(shape)
        .overlay { shape.strokeBorder(Palette.Brand.ink, lineWidth: Metrics.outline) }
        // Fills the corners outside the rounded outline, so the picture has no see-through pixels.
        .background(Palette.Brand.paper)
        .environment(\.colorScheme, .light)
    }

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: Metrics.corner, style: .continuous) }

    private var rule: some View {
        Palette.Brand.ink.opacity(Metrics.ruleOpacity).frame(height: Metrics.rule)
    }

    private var header: some View {
        VStack(spacing: Space.rhythm / 2) {
            HStack(alignment: .firstTextBaseline, spacing: Space.gutter) {
                Text(card.title).font(ShareCardFont.title).truncationMode(.tail)
                Spacer(minLength: 0)
                Text(card.distance).font(ShareCardFont.total).layoutPriority(1)
            }
            HStack {
                Text(card.pool).font(ShareCardFont.pool)
                    .padding(.horizontal, Space.rhythm)
                    .frame(height: Space.badgeHeight)
                    .background(Palette.Brand.cap, in: .capsule)
                    .overlay { Capsule().strokeBorder(Palette.Brand.ink, lineWidth: Space.outlineThin) }
                Spacer(minLength: Space.gutter)
                Text(card.lengths).font(ShareCardFont.note)
            }
        }
        .frame(height: Metrics.headerHeight)
    }

    private var columnTitles: some View {
        HStack(spacing: 0) {
            Text("card.column.set").frame(width: Metrics.nameWidth, alignment: .leading)
            Text("card.column.figure").frame(maxWidth: .infinity, alignment: .leading)
            Text("card.column.distance").frame(width: Metrics.distanceWidth, alignment: .trailing)
            Text("card.column.rest").frame(width: Metrics.restWidth, alignment: .trailing)
        }
        .font(ShareCardFont.column)
        .opacity(Metrics.titleOpacity)
        .frame(height: Metrics.columnTitlesHeight)
        .overlay(alignment: .bottom) { rule }
    }

    private var footer: some View {
        HStack {
            if let number = page.footer { Text(number).font(ShareCardFont.column) }
            Spacer()
            FlipView(pose: .idle).frame(width: Metrics.flip, height: Metrics.flip)
            VStack(alignment: .leading, spacing: 0) {
                Text("card.signature").font(ShareCardFont.signature)
                Text(verbatim: Website.address).font(ShareCardFont.column)
            }
        }
        .frame(height: Metrics.footerHeight)
        .overlay(alignment: .top) { rule }
    }
}

/// One set: name and its "was" flag, figure and lengths, total and finish, rest.
private struct ShareCardRow: View {
    let row: ShareCard.Row

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            VStack(alignment: .leading, spacing: 1) {
                Text(row.name).font(ShareCardFont.name)
                if let was = row.was {
                    Text(was).font(ShareCardFont.was)
                        .padding(.horizontal, Space.rhythm * 0.75)
                        .padding(.vertical, 1)
                        .background(Palette.Brand.punch, in: .capsule)
                        .overlay { Capsule().strokeBorder(Palette.Brand.ink, lineWidth: ShareCardMetrics.rule) }
                }
            }
            .padding(.trailing, Space.rhythm / 2)
            .frame(width: ShareCardMetrics.nameWidth, alignment: .leading)
            VStack(alignment: .leading, spacing: 1) {
                Text(row.figure).font(ShareCardFont.figure)
                Text(row.lengths).font(ShareCardFont.detail)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: 1) {
                Text(row.distance).font(ShareCardFont.distance)
                FinishLabel(wall: row.finishWall, text: row.ends).font(ShareCardFont.detail)
            }
            .frame(width: ShareCardMetrics.distanceWidth, alignment: .trailing)
            Text(row.rest).font(ShareCardFont.name)
                .frame(width: ShareCardMetrics.restWidth, alignment: .trailing)
        }
        .padding(.top, Space.rhythm * 0.75)
        .frame(height: ShareCardMetrics.rowHeight - ShareCardMetrics.rule, alignment: .top)
    }
}

/// Whole-workout totals under a heavy rule, on the last page.
private struct ShareCardTotals: View {
    let totals: ShareCard.Totals

    var body: some View {
        VStack(alignment: .leading, spacing: Space.rhythm / 2) {
            Palette.Brand.ink.frame(height: ShareCardMetrics.outline)
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text("card.total").font(ShareCardFont.name)
                    .frame(width: ShareCardMetrics.nameWidth, alignment: .leading)
                Text(totals.lengths).font(ShareCardFont.figure)
                Spacer(minLength: Space.rhythm)
                Text(totals.distance).font(ShareCardFont.figure)
            }
            FinishLabel(wall: totals.finishWall, text: totals.ends).font(ShareCardFont.note)
            Text(totals.planned).font(ShareCardFont.column)
        }
        .frame(height: ShareCardMetrics.totalsHeight, alignment: .top)
    }
}

/// An arrow and the wall in words.
private struct FinishLabel: View {
    let wall: Wall
    let text: String

    var body: some View {
        HStack(spacing: Space.rhythm / 2) {
            Image(systemName: wall == .start ? "arrow.left" : "arrow.right").imageScale(.small)
            Text(text)
        }
    }
}

/// Fixed sizes for the picture; not Dynamic Type.
private enum ShareCardFont {
    static let title = font(22, .heavy)
    static let total = font(22, .black)
    static let figure = font(17, .black)
    static let distance = font(15, .heavy)
    static let signature = font(15, .heavy)
    static let name = font(15, .bold)
    static let note = font(13, .heavy)
    static let pool = font(12, .bold)
    static let column = font(12, .bold)
    static let detail = font(11, .bold)
    static let was = font(10.5, .bold)

    private static func font(_ size: CGFloat, _ weight: Font.Weight) -> Font {
        .system(size: size, weight: weight, design: .rounded).monospacedDigit()
    }
}
