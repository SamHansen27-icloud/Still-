import SwiftUI

/// The moment between tapping "Pray to unlock" and the apps opening.
struct PrayView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var purchases: Purchases
    @EnvironmentObject private var journal: JournalStore
    @Environment(\.dismiss) private var dismiss

    @State private var topic: Topic?
    @State private var verse = VerseLibrary.verseForNow()
    @State private var mode: Mode = .amen
    @State private var text = ""
    @State private var done = false
    @State private var errorText: String?
    @State private var showPaywall = false
    @FocusState private var writing: Bool
    /// Decided once when the screen opens, so finishing the devotional doesn't swap the screen mid-way.
    @State private var needsDevotional = SharedStore.shared.devotionalRequiredNow

    enum Mode: String, CaseIterable, Identifiable {
        case amen = "Amen", prayer = "Prayer", gratitude = "Thanks"
        var id: String { rawValue }
    }

    var body: some View {
        if needsDevotional {
            DevotionalView(unlockAfter: true)
        } else {
            ZStack {
                GroundBackground()
                if done { doneView } else { prayView }
            }
            .animation(.easeInOut(duration: 0.4), value: done)
            .fullScreenCover(isPresented: $showPaywall) { PaywallView() }
            .onAppear {
                if purchases.isPro, let saved = SharedStore.shared.preferredTopic, let t = Topic(rawValue: saved) {
                    topic = t
                    verse = VerseLibrary.random(topic: t)
                }
            }
        }
    }

    private var prayView: some View {
        VStack(spacing: 0) {
            Color.clear
                .frame(height: writing ? 52 : raysHeight)
                .frame(maxWidth: .infinity)
                .background { GlassRays().ignoresSafeArea(edges: .top) }
                .overlay(alignment: .topTrailing) {
                    CloseButton { dismiss() }.padding(.trailing, 16)
                }
                .animation(.easeInOut(duration: 0.25), value: writing)
            prayContent
        }
    }

    /// Leaves room for the verse and buttons on smaller iPhones.
    private var raysHeight: CGFloat { UIScreen.main.bounds.height < 750 ? 90 : 170 }

    private var prayContent: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 22) {
                    Eyebrow(text: "What's on your heart?")
                    topics
                    VerseView(verse: verse, size: 29)
                        .padding(.vertical, 8)
                        .onTapGesture { verse = VerseLibrary.random(topic: topic, excluding: verse) }
                    Picker("How do you want to pray?", selection: $mode) {
                        ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    if mode != .amen {
                        TextField(mode == .prayer ? "Lord, …" : "Today I'm thankful for…", text: $text, axis: .vertical)
                            .lineLimit(3...6)
                            .focused($writing)
                            .padding(14)
                            .background(Theme.panel, in: RoundedRectangle(cornerRadius: 14))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.panelLine))
                    } else {
                        Text((topic ?? .peace).reflection)
                            .font(.callout).foregroundStyle(Theme.textDim).multilineTextAlignment(.center)
                    }
                }
                .padding(.top, 8)
            }
            .scrollDismissesKeyboard(.interactively)
            VStack(spacing: 10) {
                if let errorText {
                    Text(errorText).font(.footnote).foregroundStyle(Theme.gold).multilineTextAlignment(.center)
                }
                Button(buttonTitle) { complete() }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(mode != .amen && text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                Text(unlockNote).font(.caption).foregroundStyle(Theme.textDim)
            }
            .padding(.top, 12)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
    }

    private var topics: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Topic.pickable) { t in
                    let on = topic == t
                    Button {
                        guard purchases.isPro else { showPaywall = true; return }
                        topic = on ? nil : t
                        SharedStore.shared.preferredTopic = topic?.rawValue
                        verse = VerseLibrary.random(topic: topic, excluding: verse)
                    } label: {
                        HStack(spacing: 4) {
                            if !purchases.isPro { Image(systemName: "lock.fill").font(.caption2) }
                            Text(t.title)
                        }
                        .font(.subheadline.weight(on ? .bold : .medium))
                        .padding(.horizontal, 14).padding(.vertical, 11)
                        .background(on ? Theme.gold : Theme.panel, in: RoundedRectangle(cornerRadius: 12))
                        .foregroundStyle(on ? Theme.goldInk : Theme.text)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 2)
        }
    }

    private var buttonTitle: String {
        guard shouldUnlock else { return "Amen" }
        return "Amen · open for \(model.unlockMinutes) min"
    }

    private var unlockNote: String {
        guard shouldUnlock else { return "Your apps aren't paused right now." }
        return "Your paused apps open for \(model.unlockMinutes) minutes, then pause again."
    }

    private var shouldUnlock: Bool { model.blockingEnabled && model.selectionCount > 0 }

    private var doneView: some View {
        VStack(spacing: 22) {
            Spacer()
            TodayLitWindow(lit: model.litPanes, today: model.todayPane)
            Text("Amen").font(Theme.display(48))
            if shouldUnlock, let until = model.unlockUntil {
                Text("Your apps are open until \(until.formatted(date: .omitted, time: .shortened)). Go ahead and open them from your home screen.")
                    .foregroundStyle(Theme.textDim).multilineTextAlignment(.center)
            } else {
                Text("Thank you for spending a moment with God.")
                    .foregroundStyle(Theme.textDim).multilineTextAlignment(.center)
            }
            Text("\(model.streak)-day streak").font(.headline).foregroundStyle(Theme.gold)
            Spacer()
            Button("Done") { dismiss() }.buttonStyle(PrimaryButtonStyle())
        }
        .padding(24)
    }

    private func complete() {
        writing = false
        errorText = nil
        if mode != .amen {
            journal.add(PrayerEntry(date: Date(), text: text, verseReference: verse.reference,
                                    topic: topic?.rawValue, kind: mode == .prayer ? .prayer : .gratitude))
        }
        model.recordPrayer()
        if shouldUnlock {
            do {
                try model.unlock()
            } catch {
                errorText = "Your apps couldn't be opened just now. Please try again in a moment."
                return
            }
        }
        done = true
    }
}
