import Foundation
import ManagedSettings
import DeviceActivity
import FamilyControls

extension DeviceActivityName {
    /// The temporary window during which paused apps are open after a prayer.
    static let unlockWindow = DeviceActivityName("still.unlockWindow")
}

extension ManagedSettingsStore.Name {
    static let still = ManagedSettingsStore.Name("still.main")
}

/// Turns the pause screens ("shields") on and off for the apps the person chose.
enum ShieldController {
    private static var store: ManagedSettingsStore { ManagedSettingsStore(named: .still) }

    /// Apply shields to every chosen app, unless blocking is off or an unlock window is running.
    static func applyShields() {
        let shared = SharedStore.shared
        guard shared.blockingEnabled, !shared.isUnlocked else {
            if !shared.blockingEnabled { removeShields() }
            return
        }
        let sel = shared.selection
        let s = store
        s.shield.applications = sel.applicationTokens.isEmpty ? nil : sel.applicationTokens
        s.shield.applicationCategories = sel.categoryTokens.isEmpty ? nil : .specific(sel.categoryTokens)
        s.shield.webDomains = sel.webDomainTokens.isEmpty ? nil : sel.webDomainTokens
        s.shield.webDomainCategories = sel.categoryTokens.isEmpty ? nil : .specific(sel.categoryTokens)
    }

    static func removeShields() {
        store.clearAllSettings()
    }

    /// Open the chosen apps for `minutes`, then lock them again automatically.
    static func unlock(minutes: Int) throws {
        let shared = SharedStore.shared
        let minutes = max(15, minutes)
        let now = Date()
        // A few seconds of slack keeps the window above Screen Time's 15-minute minimum.
        let end = now.addingTimeInterval(TimeInterval(minutes * 60 + 5))

        let center = DeviceActivityCenter()
        center.stopMonitoring([.unlockWindow])
        let parts: Set<Calendar.Component> = [.year, .month, .day, .hour, .minute, .second]
        let schedule = DeviceActivitySchedule(
            intervalStart: Calendar.current.dateComponents(parts, from: now),
            intervalEnd: Calendar.current.dateComponents(parts, from: end),
            repeats: false
        )
        try center.startMonitoring(.unlockWindow, during: schedule)

        shared.unlockUntil = end
        removeShields()
    }

    /// Lock again right away (used by "Lock now" and when an unlock window has passed).
    static func relock() {
        DeviceActivityCenter().stopMonitoring([.unlockWindow])
        SharedStore.shared.unlockUntil = nil
        applyShields()
    }

    /// Safety net: if the extension missed the end of an unlock window, lock again.
    static func relockIfExpired() {
        let shared = SharedStore.shared
        if let until = shared.unlockUntil, until <= Date() {
            relock()
        } else if !shared.isUnlocked {
            applyShields()
        }
    }
}
