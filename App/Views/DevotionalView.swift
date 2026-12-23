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
            GroundBackground()
            VStack(spacing: 20) {
                HStack {
                    Eyebrow(text: unlockAfter ? "Morning lock" : "Morning devotional")
                    Spacer()
                    if !unlockAfter || step == 3 {
                        CloseButton { dismiss() }
                    }
                }
                GlassProgress(step: step, count: 3)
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
            Text(Topic.morning.reflection).font(Theme.display(28)).multilineTextAlignment(.center)
            field("Write a thought (optional)", text: $reflection)
            Button("Continue") { step = 2 }.buttonStyle(PrimaryButtonStyle())
        }
    }

    private var pray: some View {
        VStack(spacing: 20) {
            Eyebrow(text: "Pray")
            Text("Give this day to God in your own words.").font(Theme.display(28)).multilineTextAlignment(.center)
            field("Lord, today…", text: $prayer)
            if let errorText { Text(errorText).font(.footnote).foregroundStyle(Theme.gold) }
            Button(unlockAfter ? "Amen · start my day" : "Amen") { finish() }.buttonStyle(PrimaryButtonStyle())
        }
    }

    private var finished: some View {
        VStack(spacing: 20) {
            TodayLitWindow(lit: model.litPanes, today: model.todayPane)
            Text("Your day is off to a good start").font(Theme.display(32)).multilineTextAlignment(.center)
            Text(unlockAfter ? "Your apps are open. They'll pause again later as usual." : "\(model.streak)-day streak")
                .foregroundStyle(Theme.textDim).multilineTextAlignment(.center)
            Button("Done") { dismiss() }.buttonStyle(PrimaryButtonStyle())
        }
    }

    private func field(_ placeholder: String, text: Binding<String>) -> some View {
        TextField(placeholder, text: text, axis: .vertical)
            .lineLimit(3...6)
            .padding(14)
            .background(Theme.panel, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.panelLine))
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
