import SwiftUI

struct JournalView: View {
    @EnvironmentObject private var journal: JournalStore
    @EnvironmentObject private var purchases: Purchases
    @EnvironmentObject private var router: Router

    var body: some View {
        NavigationStack {
            ZStack {
                GroundBackground()
                if !purchases.isPro {
                    locked
                } else if journal.entries.isEmpty {
                    empty
                } else {
                    list
                }
            }
            .navigationTitle("Prayer journal")
            .toolbarBackground(Theme.ground, for: .navigationBar)
        }
    }

    private var list: some View {
        List {
            ForEach(journal.entries) { entry in
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Eyebrow(text: label(for: entry))
                        Spacer()
                        Text(entry.date.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption).foregroundStyle(Theme.textDim)
                    }
                    Text(entry.text).font(Theme.display(19))
                    Text(entry.verseReference).font(.caption).foregroundStyle(Theme.gold)
                }
                .padding(.vertical, 6)
                .listRowBackground(Theme.panel)
            }
            .onDelete { offsets in
                let doomed = offsets.map { journal.entries[$0] }
                doomed.forEach { journal.delete($0) }
            }
        }
        .scrollContentBackground(.hidden)
    }

    private func label(for entry: PrayerEntry) -> String {
        switch entry.kind {
        case .prayer: return "Prayer"
        case .gratitude: return "Thankful for"
        case .devotional: return "Morning devotional"
        }
    }

    private var empty: some View {
        VStack(spacing: 14) {
            Image(systemName: "book.closed").font(.system(size: 40)).foregroundStyle(Theme.gold)
            Text("Your prayers will appear here").font(Theme.display(26)).multilineTextAlignment(.center)
            Text("Write a prayer or something you're thankful for when you unlock your apps.")
                .foregroundStyle(Theme.textDim).multilineTextAlignment(.center)
        }
        .padding(32)
    }

    private var locked: some View {
        VStack(spacing: 16) {
            Image(systemName: "lock.fill").font(.system(size: 36)).foregroundStyle(Theme.gold)
            Text("Look back on your prayers").font(Theme.display(28)).multilineTextAlignment(.center)
            Text("Still Pro keeps a private journal of every prayer and thanks you write, so you can see how God has answered over time. Prayers you write now are saved and appear when you upgrade.")
                .foregroundStyle(Theme.textDim).multilineTextAlignment(.center)
            Button("See Still Pro") { router.sheet = .paywall }.buttonStyle(PrimaryButtonStyle())
        }
        .padding(28)
    }
}
