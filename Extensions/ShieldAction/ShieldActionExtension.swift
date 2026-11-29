import ManagedSettings
import UserNotifications

/// Handles the buttons on the pause screen.
/// iOS doesn't let a pause screen open another app directly, so "Pray to unlock" sends a notification
/// that opens Still on the prayer screen.
class ShieldActionExtension: ShieldActionDelegate {
    override func handle(action: ShieldAction, for application: ApplicationToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        respond(to: action, completionHandler: completionHandler)
    }

    override func handle(action: ShieldAction, for webDomain: WebDomainToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        respond(to: action, completionHandler: completionHandler)
    }

    override func handle(action: ShieldAction, for category: ActivityCategoryToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        respond(to: action, completionHandler: completionHandler)
    }

    private func respond(to action: ShieldAction, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        SharedStore.shared.recordPause()

        switch action {
        case .primaryButtonPressed:
            let content = UNMutableNotificationContent()
            content.title = "Tap here to pray"
            content.body = "Take a moment with God, then your apps will open."
            content.sound = .default
            content.userInfo = ["route": "pray"]
            let request = UNNotificationRequest(identifier: "still.pray", content: content, trigger: nil)
            UNUserNotificationCenter.current().add(request) { _ in
                completionHandler(.defer)
            }
        case .secondaryButtonPressed:
            SharedStore.shared.recordSkip()
            completionHandler(.close)
        @unknown default:
            completionHandler(.close)
        }
    }
}
