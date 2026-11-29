import SwiftUI
import UserNotifications

@main
struct StillApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var model = AppModel()
    @StateObject private var purchases = Purchases()
    @StateObject private var journal = JournalStore()
    @StateObject private var router = Router.shared
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(model)
                .environmentObject(purchases)
                .environmentObject(journal)
                .environmentObject(router)
                .preferredColorScheme(.dark)
                .tint(Theme.dawn)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                model.sync()
                Task { await purchases.refresh() }
            }
        }
    }
}

/// Which full-screen sheet is showing.
enum AppSheet: String, Identifiable {
    case pray, paywall, devotional
    var id: String { rawValue }
}

@MainActor
final class Router: ObservableObject {
    static let shared = Router()
    @Published var sheet: AppSheet?
}

final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    /// Tapping the "Tap here to pray" notification opens the prayer screen.
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        if response.notification.request.content.userInfo["route"] as? String == "pray" {
            Task { @MainActor in Router.shared.sheet = .pray }
        }
        completionHandler()
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }
}
