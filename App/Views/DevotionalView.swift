import SwiftUI

/// A two-minute morning devotional: read, reflect, pray.
struct DevotionalView: View {
    /// When true (morning lock), finishing opens the paused apps.
    let unlockAfter: Bool

    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var journal: JournalStore
    @Environment(\.dismiss) private var dismiss

    @State private var step = 0
    @State private var reflection = ""
    @State private var prayer = ""
    @State private var errorText: String?
    private let verse = VerseLibrary.morningVerse()

    var body: some View {
        ZStack {
            SkyBackground(glow: 0.4 + Double(step) * 0.15)
            VStack(spacing: 20) {
                HStack {
                    Eyebrow(text: unlockAfter ? "Morning lock" : "Morning devotional")
                    Spacer()
                    if !unlockAfter || step == 3 {
                        Button { dismiss() } label: {
                            Image(systemName: "xmark").font(.headline).padding(10).background(Theme.glass, in: Circle())
                        }
                        .accessibilityLabel("Close")
                    }
                }
                HStack(spacing: 6) {
                    ForEach(0..<3) { i in Capsule().fill(i <= step ? Theme.dawn : Theme.glassLine).frame(height: 4) }
                }
                Spacer()
                Group {
                    switch step {
                    case 0: read
                    case 1: reflect
                    case 2: pray
                    default: finished
                    }
                }
                .transition(.opacity)
                Spacer()
            }
            .padding(24)
            .animation(.easeInOut(duration: 0.35), value: step)
        }
    }

    private var read: some View {
        VStack(spacing: 28) {
            Eyebrow(text: "Read slowly")
            VerseView(verse: verse, size: 28)
            Button("Continue") { step = 1 }.buttonStyle(PrimaryButtonStyle())
        }
    }

    private var reflect: some View {
        VStack(spacing: 20) {
            Eyebrow(text: "Reflect")
            Text(Topic.morning.reflection).font(Theme.serif(28)).multilineTextAlignment(.center)
            field("Write a thought (optional)", text: $reflection)
            Button("Continue") { step = 2 }.buttonStyle(PrimaryButtonStyle())
        }
    }

    private var pray: some View {
        VStack(spacing: 20) {
            Eyebrow(text: "Pray")
            Text("Give this day to God in your own words.").font(Theme.serif(28)).multilineTextAlignment(.center)
            field("Lord, today…", text: $prayer)
            if let errorText { Text(errorText).font(.footnote).foregroundStyle(Theme.dawn) }
            Button(unlockAfter ? "Amen · start my day" : "Amen") { finish() }.buttonStyle(PrimaryButtonStyle())
        }
    }

    private var finished: some View {
        VStack(spacing: 20) {
            Image(systemName: "sunrise.fill").font(.system(size: 54)).foregroundStyle(Theme.dawn)
            Text("Your day is off to a good start").font(Theme.serif(32)).multilineTextAlignment(.center)
            Text(unlockAfter ? "Your apps are open. They'll pause again later as usual." : "\(model.streak)-day streak")
                .foregroundStyle(Theme.starDim).multilineTextAlignment(.center)
            Button("Done") { dismiss() }.buttonStyle(PrimaryButtonStyle())
        }
    }

    private func field(_ placeholder: String, text: Binding<String>) -> some View {
        TextField(placeholder, text: text, axis: .vertical)
            .lineLimit(3...6)
            .padding(14)
            .background(Theme.glass, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.glassLine))
    }

    private func finish() {
        let combined = [reflection, prayer]
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: "\n\n")
        journal.add(PrayerEntry(date: Date(), text: combined, verseReference: verse.reference, topic: Topic.morning.rawValue, kind: .devotional))
        model.completeDevotional()
        if unlockAfter && model.blockingEnabled && model.selectionCount > 0 {
            do { try model.unlock() } catch {
                errorText = "Your apps couldn't be opened just now. Please try again."
                return
            }
        }
        step = 3
    }
}
