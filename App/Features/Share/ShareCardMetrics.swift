import CoreGraphics

/// Fixed geometry of the share image, in points at 360 wide (design/export). It never follows Dynamic
/// Type or dark mode: the picture is the same whoever opens it.
enum ShareCardMetrics {
    static let width: CGFloat = 360
    /// 1080 px wide.
    static let scale: CGFloat = 3
    static let margin: CGFloat = 20
    static let headerHeight: CGFloat = 88
    static let columnTitlesHeight: CGFloat = 32
    static let rowHeight: CGFloat = 44
    static let totalsHeight: CGFloat = 82
    static let continuesHeight: CGFloat = 30
    static let footerHeight: CGFloat = 50
    static let corner: CGFloat = 18
    static let outline: CGFloat = 3
    static let rule: CGFloat = 1
    static let ruleOpacity = 0.2
    static let titleOpacity = 0.72
    static let nameWidth: CGFloat = 100
    static let distanceWidth: CGFloat = 86
    static let restWidth: CGFloat = 46
    static let flip: CGFloat = 26

    /// Every page of a card is as tall as its tallest page.
    static func height(of card: ShareCard) -> CGFloat {
        let tallest =
            card.pages.map { page in
                CGFloat(page.rows.count) * rowHeight + (page.totals == nil ? continuesHeight : totalsHeight)
            }
            .max() ?? 0
        return headerHeight + columnTitlesHeight + tallest + footerHeight
    }
}
