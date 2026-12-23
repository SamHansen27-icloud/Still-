import SwiftUI

enum Theme {
    static let ground = Color(uiColor: StainedGlass.ground)
    static let bar = Color(red: 0.031, green: 0.173, blue: 0.180)
    static let panel = Color(red: 0.090, green: 0.294, blue: 0.302)
    static let panelLine = Color(red: 0.196, green: 0.424, blue: 0.431)
    static let gold = Color(uiColor: StainedGlass.gold)
    static let goldInk = Color(uiColor: StainedGlass.goldInk)
    static let text = Color.white
    static let textDim = Color(red: 0.706, green: 0.816, blue: 0.804)
    /// Lighter glass tints that stay readable as text on the dark ground.
    static let sky = Color(red: 0.561, green: 0.769, blue: 1.000)
    static let rose = Color(red: 1.000, green: 0.627, blue: 0.627)
    /// Glass colors for progress bars and bullets, in order.
    static let glass = [StainedGlass.blue, StainedGlass.gold, StainedGlass.red, StainedGlass.green, StainedGlass.orange]
        .map { Color(uiColor: $0) }

    /// Headings and verses.
    static func display(_ size: CGFloat) -> Font { .custom("Marcellus-Regular", fixedSize: size) }
}

/// The deep green background used on every screen.
struct GroundBackground: View {
    var body: some View { Theme.ground.ignoresSafeArea() }
}

/// The stained glass window. Lit panes are the days someone has prayed.
struct GlassWindow: View {
    var lit: Set<Int> = Set(0..<StainedGlass.paneCount)
    var height: CGFloat

    var body: some View {
        Canvas { context, size in
            context.withCGContext { StainedGlass.draw(in: $0, rect: CGRect(origin: .zero, size: size), lit: lit) }
        }
        .frame(width: height * StainedGlass.size.width / StainedGlass.size.height, height: height)
        .accessibilityHidden(true)
    }
}

/// This week's window, with today's pane lighting up as it appears. Shown after someone prays.
struct TodayLitWindow: View {
    let lit: Set<Int>
    let today: Int
    var height: CGFloat = 230
    @State private var shown = false

    var body: some View {
        ZStack {
            GlassWindow(lit: lit.subtracting([today]), height: height)
            GlassWindow(lit: lit, height: height).opacity(shown ? 1 : 0)
        }
        .onAppear { withAnimation(.easeInOut(duration: 1.2).delay(0.4)) { shown = true } }
    }
}

/// Colored glass rays around a small sun, across the top of the prayer screen.
struct GlassRays: View {
    var body: some View {
        Canvas { context, size in
            let sun = min(40, size.height * 0.15)
            let center = CGPoint(x: size.width / 2, y: size.height * 0.72)
            // Angles are measured from straight up. The outer rays slope down to the bottom corners.
            let edge = 90 + atan2(size.height * 0.22, size.width / 2) * 180 / .pi
            let angles = [-edge, -68, -26, 0, 26, 68, edge]
            let colors = [StainedGlass.orange, StainedGlass.blue, StainedGlass.red,
                          StainedGlass.gold, StainedGlass.green, StainedGlass.blue]
            let far = size.width + size.height
            func point(_ degrees: Double) -> CGPoint {
                let r = degrees * .pi / 180
                return CGPoint(x: center.x + far * sin(r), y: center.y - far * cos(r))
            }
            let lead = GraphicsContext.Shading.color(Color(uiColor: StainedGlass.lead))
            let line = StrokeStyle(lineWidth: 7, lineJoin: .round)
            for (i, color) in colors.enumerated() {
                var ray = Path()
                ray.move(to: center)
                ray.addLine(to: point(angles[i]))
                ray.addLine(to: point(angles[i + 1]))
                ray.closeSubpath()
                context.fill(ray, with: .color(Color(uiColor: color)))
                context.stroke(ray, with: lead, style: line)
            }
            let disc = Path(ellipseIn: CGRect(x: center.x - sun, y: center.y - sun, width: sun * 2, height: sun * 2))
            context.fill(disc, with: .color(Color(uiColor: StainedGlass.cream)))
            context.stroke(disc, with: lead, style: line)
        }
        .accessibilityHidden(true)
    }
}

/// Step progress, with each finished step in its own glass color.
struct GlassProgress: View {
    let step: Int
    let count: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<count, id: \.self) { i in
                Capsule().fill(i <= step ? Theme.glass[i % Theme.glass.count] : Theme.panelLine).frame(height: 5)
            }
        }
        .accessibilityHidden(true)
    }
}

struct CloseButton: View {
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark").font(.headline)
                .frame(width: 44, height: 44)
                .background(Theme.bar, in: Circle())
                .foregroundStyle(Theme.text)
        }
        .accessibilityLabel("Close")
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Theme.gold.opacity(configuration.isPressed ? 0.8 : 1), in: RoundedRectangle(cornerRadius: 14))
            .foregroundStyle(Theme.goldInk)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Theme.ground.opacity(configuration.isPressed ? 0.6 : 1), in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.panelLine, lineWidth: 1.5))
            .foregroundStyle(Theme.text)
    }
}

struct PanelCard<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        content
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.panel, in: RoundedRectangle(cornerRadius: 18))
    }
}

struct Eyebrow: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Theme.textDim)
    }
}

struct VerseView: View {
    let verse: Verse
    var size: CGFloat = 26

    var body: some View {
        VStack(spacing: 12) {
            Text("“\(verse.text)”")
                .font(Theme.display(size))
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.text)
                .fixedSize(horizontal: false, vertical: true)
            Text(verse.reference)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.gold)
        }
        .accessibilityElement(children: .combine)
    }
}
