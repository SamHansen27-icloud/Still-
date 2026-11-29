import SwiftUI

enum Theme {
    static let night = Color(red: 0.078, green: 0.102, blue: 0.200)
    static let night2 = Color(red: 0.122, green: 0.157, blue: 0.314)
    static let dusk = Color(red: 0.231, green: 0.227, blue: 0.361)
    static let dawn = Color(red: 0.914, green: 0.714, blue: 0.373)
    static let dawnInk = Color(red: 0.106, green: 0.086, blue: 0.031)
    static let star = Color(red: 0.933, green: 0.941, blue: 0.980)
    static let starDim = Color(red: 0.659, green: 0.686, blue: 0.800)
    static let glass = Color.white.opacity(0.08)
    static let glassLine = Color.white.opacity(0.14)

    static func serif(_ size: CGFloat) -> Font { .system(size: size, weight: .regular, design: .serif) }
}

/// The night-to-dawn background used on every screen.
struct SkyBackground: View {
    var glow: Double = 0.5

    var body: some View {
        ZStack {
            LinearGradient(colors: [Theme.night, Theme.night2, Theme.dusk], startPoint: .top, endPoint: .bottom)
            RadialGradient(colors: [Theme.dawn.opacity(glow), .clear], center: .bottom, startRadius: 10, endRadius: 520)
        }
        .ignoresSafeArea()
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Theme.dawn.opacity(configuration.isPressed ? 0.8 : 1), in: RoundedRectangle(cornerRadius: 16))
            .foregroundStyle(Theme.dawnInk)
    }
}

struct GlassButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Theme.glass.opacity(configuration.isPressed ? 2 : 1), in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.glassLine))
            .foregroundStyle(Theme.star)
    }
}

struct GlassCard<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.glass, in: RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(Theme.glassLine))
    }
}

struct Eyebrow: View {
    let text: String
    var body: some View {
        Text(text.uppercased())
            .font(.caption.weight(.bold))
            .kerning(1.2)
            .foregroundStyle(Theme.starDim)
    }
}

struct VerseView: View {
    let verse: Verse
    var size: CGFloat = 26

    var body: some View {
        VStack(spacing: 12) {
            Text("“\(verse.text)”")
                .font(Theme.serif(size))
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.star)
                .fixedSize(horizontal: false, vertical: true)
            Eyebrow(text: verse.reference)
        }
        .accessibilityElement(children: .combine)
    }
}
