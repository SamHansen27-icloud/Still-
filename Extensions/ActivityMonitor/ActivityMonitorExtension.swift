import DeviceActivity
import ManagedSettings

/// Runs in the background when an unlock window ends and puts the pause screens back.
class ActivityMonitorExtension: DeviceActivityMonitor {
    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        guard activity == .unlockWindow else { return }
        SharedStore.shared.unlockUntil = nil
        ShieldController.applyShields()
    }
}
