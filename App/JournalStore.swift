import Foundation

struct PrayerEntry: Codable, Identifiable, Hashable {
    var id = UUID()
    var date: Date
    var text: String
    var verseReference: String
    var topic: String?
    var kind: Kind

    enum Kind: String, Codable {
        case prayer, gratitude, devotional
    }
}

/// The private prayer journal. Saved as a file on the phone only.
@MainActor
final class JournalStore: ObservableObject {
    @Published private(set) var entries: [PrayerEntry] = []

    private let url: URL = {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("journal.json")
    }()

    init() {
        if let data = try? Data(contentsOf: url),
           let saved = try? JSONDecoder().decode([PrayerEntry].self, from: data) {
            entries = saved
        }
    }

    func add(_ entry: PrayerEntry) {
        guard !entry.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        entries.insert(entry, at: 0)
        save()
    }

    func delete(_ entry: PrayerEntry) {
        entries.removeAll { $0.id == entry.id }
        save()
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(entries) else { return }
        try? data.write(to: url, options: [.atomic, .completeFileProtection])
    }
}
