import SwiftUI
import FamilyControls
import UserNotifications

/// App state shown in the UI. Persistent values live in SharedStore so the extensions can read them.
@MainActor
final class AppModel: ObservableObject {
    private let shared = SharedStore.shared

    @Published private(set) var authorized = false
    @Published private(set) var notificationsAllowed = true
    @Published var onboarded: Bool { didSet { shared.onboarded = onboarded } }
    @Published private(set) var selection: FamilyActivitySelection
    @Published private(set) var unlockUntil: Date?
    @Published var blockingEnabled: Bool {
        didSet {
            shared.blockingEnabled = blockingEnabled
            if blockingEnabled { ShieldController.applyShields() } else { ShieldController.removeShields() }
        }
    }
    @Published var unlockMinutes: Int { didSet { shared.unlockMinutes = unlockMinutes } }
    @Published var morningLockEnabled: Bool { didSet { shared.morningLockEnabled = morningLockEnabled } }
    @Published var morningLockTime: Date {
        didSet {
            let c = Calendar.current.dateComponents([.hour, .minute], from: morningLockTime)
            shared.morningLockMinutes = (c.hour ?? 9) * 60 + (c.minute ?? 0)
        }
    }
    /// Bumped to make views re-read stats.
    @Published private(set) var statsVersion = 0

    init() {
        onboarded = shared.onboarded
        selection = shared.selection
        unlockUntil = shared.unlockUntil
        blockingEnabled = shared.blockingEnabled
        unlockMinutes = shared.unlockMinutes
        morningLockEnabled = shared.morningLockEnabled
        let m = shared.morningLockMinutes
        morningLockTime = Calendar.current.date(bySettingHour: m / 60, minute: m % 60, second: 0, of: Date()) ?? Date()
        refreshAuthorization()
    }

    var selectionCount: Int {
        selection.applicationTokens.count + selection.categoryTokens.count + selection.webDomainTokens.count
    }

    var isUnlocked: Bool {
        if let until = unlockUntil { return until > Date() }
        return false
    }

    func refreshAuthorization() {
        authorized = AuthorizationCenter.shared.authorizationStatus == .approved
    }

    func requestScreenTimeAccess() async -> Bool {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
        } catch {
            // Declined or unavailable; the onboarding screen explains how to retry.
        }
        refreshAuthorization()
        return authorized
    }

    func requestNotifications() async {
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
        await refreshNotificationStatus()
    }

    func refreshNotificationStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        notificationsAllowed = settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional
    }

    /// Saves the chosen apps. Returns false when the free plan's limit would be exceeded.
    @discardableResult
    func save(selection newSelection: FamilyActivitySelection, isPro: Bool) -> Bool {
        let count = newSelection.applicationTokens.count + newSelection.categoryTokens.count + newSelection.webDomainTokens.count
        if !isPro && count > Config.freeAppLimit { return false }
        shared.selection = newSelection
        selection = newSelection
        if !isUnlocked { ShieldController.applyShields() }
        return true
    }

    func unlock() throws {
        try ShieldController.unlock(minutes: unlockMinutes)
        unlockUntil = shared.unlockUntil
    }

    func lockNow() {
        ShieldController.relock()
        unlockUntil = nil
    }

    func recordPrayer() {
        shared.recordPrayer()
        statsVersion += 1
    }

    func completeDevotional() {
        shared.lastDevotionalDay = Day.key(Date())
        recordPrayer()
    }

    var devotionalRequiredNow: Bool { shared.devotionalRequiredNow }
    var devotionalDoneToday: Bool { shared.lastDevotionalDay == Day.key(Date()) }

    /// Called when the app becomes active.
    func sync() {
        refreshAuthorization()
        Task { await refreshNotificationStatus() }
        ShieldController.relockIfExpired()
        unlockUntil = shared.unlockUntil
        selection = shared.selection
        statsVersion += 1
    }

    // Stats (read fresh; extensions write some of them)
    var streak: Int { shared.streak }
    var pausesThisWeek: Int { shared.pauses(since: Day.startOfWeek) }
    var prayersThisWeek: Int { shared.prayers(since: Day.startOfWeek) }
    var skipCount: Int { shared.skipCount }

    /// Days of this week with a prayer, as pane numbers in the stained glass window (0 is the first day of the week).
    var litPanes: Set<Int> {
        let days = shared.activeDays
        return Set((0..<StainedGlass.paneCount).filter { i in
            guard let day = Calendar.current.date(byAdding: .day, value: i, to: Day.startOfWeek) else { return false }
            return days.contains(Day.key(day))
        })
    }
    /// Today's pane number.
    var todayPane: Int {
        Calendar.current.dateComponents([.day], from: Day.startOfWeek, to: Date()).day ?? 0
    }
}
