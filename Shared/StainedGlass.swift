import UIKit

/// The stained glass window used across Still: seven panes, one for each day of the week.
/// Shared so the app and the pause screen draw exactly the same window.
enum StainedGlass {
    static let size = CGSize(width: 200, height: 290)
    static let paneCount = 7

    static let ground = UIColor(red: 0.047, green: 0.227, blue: 0.235, alpha: 1)
    static let unlit = UIColor(red: 0.102, green: 0.302, blue: 0.310, alpha: 1)
    static let lead = UIColor(red: 0.024, green: 0.137, blue: 0.145, alpha: 1)

    static let blue = UIColor(red: 0.247, green: 0.561, blue: 0.878, alpha: 1)
    static let gold = UIColor(red: 1.000, green: 0.788, blue: 0.302, alpha: 1)
    static let goldInk = UIColor(red: 0.122, green: 0.086, blue: 0.000, alpha: 1)
    static let red = UIColor(red: 0.886, green: 0.278, blue: 0.294, alpha: 1)
    static let green = UIColor(red: 0.349, green: 0.725, blue: 0.561, alpha: 1)
    static let orange = UIColor(red: 0.941, green: 0.541, blue: 0.235, alpha: 1)
    static let cream = UIColor(red: 0.969, green: 0.906, blue: 0.722, alpha: 1)

    /// Colors of the panes when lit, in day order.
    private static let paneColors = [blue, gold, red, red, cream, green, blue]
    /// The pane holding the round medallion.
    private static let medallionPane = 4

    private static let archCenter = CGPoint(x: 100, y: 110)
    private static let archRadius: CGFloat = 90

    /// Three wedges in the arch, three panes across the middle, one along the bottom.
    private static let panes: [CGPath] = {
        let wedges = (0..<3).map { i -> CGPath in
            let p = CGMutablePath()
            p.move(to: archCenter)
            p.addRelativeArc(center: archCenter, radius: archRadius,
                             startAngle: .pi + CGFloat(i) * .pi / 3, delta: .pi / 3)
            p.closeSubpath()
            return p
        }
        let rects = [
            CGRect(x: 10, y: 110, width: 62, height: 90),
            CGRect(x: 72, y: 110, width: 56, height: 90),
            CGRect(x: 128, y: 110, width: 62, height: 90),
            CGRect(x: 10, y: 200, width: 180, height: 80),
        ].map { CGPath(rect: $0, transform: nil) }
        return wedges + rects
    }()

    private static let outline: CGPath = {
        let p = CGMutablePath()
        p.move(to: CGPoint(x: 10, y: 280))
        p.addLine(to: CGPoint(x: 10, y: 110))
        p.addRelativeArc(center: archCenter, radius: archRadius, startAngle: .pi, delta: .pi)
        p.addLine(to: CGPoint(x: 190, y: 280))
        p.closeSubpath()
        return p
    }()

    /// Extra lead lines that break up the larger panes.
    private static let bars: CGPath = {
        let p = CGMutablePath()
        for (a, b) in [(CGPoint(x: 100, y: 110), CGPoint(x: 100, y: 280)),
                       (CGPoint(x: 10, y: 200), CGPoint(x: 72, y: 155)),
                       (CGPoint(x: 190, y: 200), CGPoint(x: 128, y: 155))] {
            p.move(to: a)
            p.addLine(to: b)
        }
        return p
    }()

    /// Draws the window to fill `rect` (same proportions as `size`).
    static func draw(in context: CGContext, rect: CGRect, lit: Set<Int>) {
        context.saveGState()
        context.translateBy(x: rect.minX, y: rect.minY)
        context.scaleBy(x: rect.width / size.width, y: rect.height / size.height)
        context.setLineJoin(.round)
        context.setStrokeColor(lead.cgColor)

        context.setLineWidth(7)
        for (i, pane) in panes.enumerated() {
            context.addPath(pane)
            context.setFillColor((lit.contains(i) ? paneColors[i] : unlit).cgColor)
            context.drawPath(using: .fillStroke)
        }
        context.addPath(bars)
        context.strokePath()

        context.addEllipse(in: CGRect(x: 81, y: 136, width: 38, height: 38))
        context.setFillColor((lit.contains(medallionPane) ? gold : unlit).cgColor)
        context.drawPath(using: .fillStroke)

        context.setLineWidth(10)
        context.addPath(outline)
        context.strokePath()
        context.restoreGState()
    }

    /// The fully lit window as an image, for the pause screen's icon.
    static func image(height: CGFloat) -> UIImage {
        let target = CGSize(width: height * size.width / size.height, height: height)
        return UIGraphicsImageRenderer(size: target).image { renderer in
            draw(in: renderer.cgContext, rect: CGRect(origin: .zero, size: target), lit: Set(0..<paneCount))
        }
    }
}
