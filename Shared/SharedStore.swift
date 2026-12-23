import Foundation
import FamilyControls

/// Settings and stats shared between the app and its Screen Time extensions (through the App Group).
final class SharedStore {
    static let shared = SharedStore()

    static let appGroupID: String = {
        (Bundle.main.object(forInfoDictionaryKey: "AppGroupID") as? String) ?? "group.com.yourname.still"
    }()

    let defaults: UserDefaults

    private init() {
        defaults = UserDefaults(suiteName: SharedStore.appGroupID) ?? .standard
    }

    private enum Key {
        static let selection = "selection"
        static let blockingEnabled = "blockingEnabled"
        static let unlockUntil = "unlockUntil"
        static let unlockMinutes = "unlockMinutes"
        static let pauses = "pauseDates"
        static let prayers = "prayerDates"
        static let activeDays = "activeDays"
        static let isPro = "isPro"
        static let onboarded = "onboarded"
        static let morningLockEnabled = "morningLockEnabled"
        static let morningLockMinutes = "morningLockMinutes"
        static let lastDevotionalDay = "lastDevotionalDay"
        static let topic = "topic"
        static let skips = "skipCount"
    }

    // MARK: Selection of apps to pause

    var selection: FamilyActivitySelection {
        get {
            guard let data = defaults.data(forKey: Key.selection),
                  let sel = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) else {
                return FamilyActivitySelection()
            }
            return sel
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                defaults.set(data, forKey: Key.selection)
            }
        }
    }

    var selectionCount: Int {
        let s = selection
        return s.applicationTokens.count + s.categoryTokens.count + s.webDomainTokens.count
    }

    // MARK: Settings

    var blockingEnabled: Bool {
        get { defaults.object(forKey: Key.blockingEnabled) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Key.blockingEnabled) }
    }

    var unlockUntil: Date? {
        get { defaults.object(forKey: Key.unlockUntil) as? Date }
        set { defaults.set(newValue, forKey: Key.unlockUntil) }
    }

    var isUnlocked: Bool {
        if let until = unlockUntil { return until > Date() }
        return false
    }

    /// 15 minutes is the shortest interval Screen Time can schedule.
    var unlockMinutes: Int {
        get { max(15, defaults.object(forKey: Key.unlockMinutes) as? Int ?? 15) }
        set { defaults.set(max(15, newValue), forKey: Key.unlockMinutes) }
    }

    var isPro: Bool {
        get { defaults.bool(forKey: Key.isPro) }
        set { defaults.set(newValue, forKey: Key.isPro) }
    }

    var onboarded: Bool {
        get { defaults.bool(forKey: Key.onboarded) }
        set { defaults.set(newValue, forKey: Key.onboarded) }
    }

    var morningLockEnabled: Bool {
        get { defaults.bool(forKey: Key.morningLockEnabled) }
        set { defaults.set(newValue, forKey: Key.morningLockEnabled) }
    }

    /// Minutes after midnight when the morning lock ends (default 9:00).
    var morningLockMinutes: Int {
        get { defaults.object(forKey: Key.morningLockMinutes) as? Int ?? 9 * 60 }
        set { defaults.set(newValue, forKey: Key.morningLockMinutes) }
    }

    var lastDevotionalDay: String? {
        get { defaults.string(forKey: Key.lastDevotionalDay) }
        set { defaults.set(newValue, forKey: Key.lastDevotionalDay) }
    }

    var preferredTopic: String? {
        get { defaults.string(forKey: Key.topic) }
        set { defaults.set(newValue, forKey: Key.topic) }
    }

    /// True when the morning devotional must be done before the next unlock.
    var devotionalRequiredNow: Bool {
        guard isPro, morningLockEnabled else { return false }
        if lastDevotionalDay == Day.key(Date()) { return false }
        let comps = Calendar.current.dateComponents([.hour, .minute], from: Date())
        let minutesNow = (comps.hour ?? 0) * 60 + (comps.minute ?? 0)
        return minutesNow < morningLockMinutes
    }

    // MARK: Stats

    func recordPause() {
        append(Date(), to: Key.pauses)
    }

    func recordPrayer(_ d: Date) { append(d, to: Key.prayers); markActive(d) }
    func recordPrayer() {
        append(Date(), to: Key.prayers)
        markActive(Date())
    }

    func markActive(_ date: Date) {
        var days = Set(defaults.stringArray(forKey: Key.activeDays) ?? [])
        days.insert(Day.key(date))
        defaults.set(Array(days).sorted().suffix(400), forKey: Key.activeDays)
    }

    /// Counts each time someone tapped "Not now" on the pause screen instead of opening the app.
    func recordSkip() {
        defaults.set(defaults.integer(forKey: Key.skips) + 1, forKey: Key.skips)
    }

    var skipCount: Int { defaults.integer(forKey: Key.skips) }

    var activeDays: Set<String> { Set(defaults.stringArray(forKey: Key.activeDays) ?? []) }

    func pauses(since date: Date) -> Int { dates(Key.pauses).filter { $0 >= date }.count }
    func prayers(since date: Date) -> Int { dates(Key.prayers).filter { $0 >= date }.count }

    /// Consecutive days with at least one prayer, counting today or (if not yet today) yesterday.
    var streak: Int {
        let days = activeDays
        var day = Date()
        if !days.contains(Day.key(day)) {
            day = Calendar.current.date(byAdding: .day, value: -1, to: day) ?? day
        }
        var count = 0
        while days.contains(Day.key(day)) {
            count += 1
            guard let prev = Calendar.current.date(byAdding: .day, value: -1, to: day) else { break }
            day = prev
        }
        return count
    }

    private func dates(_ key: String) -> [Date] {
        (defaults.array(forKey: key) as? [Double] ?? []).map { Date(timeIntervalSince1970: $0) }
    }

    private func append(_ date: Date, to key: String) {
        var list = defaults.array(forKey: key) as? [Double] ?? []
        list.append(date.timeIntervalSince1970)
        // Keep roughly the last 60 days.
        let cutoff = Date().addingTimeInterval(-60 * 86_400).timeIntervalSince1970
        defaults.set(list.filter { $0 >= cutoff }, forKey: key)
    }
}

enum Day {
    private static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    static func key(_ date: Date) -> String { formatter.string(from: date) }

    static var startOfWeek: Date {
        Calendar.current.dateInterval(of: .weekOfYear, for: Date())?.start ?? Calendar.current.startOfDay(for: Date())
    }
}
