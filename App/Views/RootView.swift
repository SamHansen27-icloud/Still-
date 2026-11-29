import SwiftUI

struct RootView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var router: Router

    var body: some View {
        Group {
            if model.onboarded {
                MainTabs()
            } else {
                OnboardingView()
            }
        }
        .fullScreenCover(item: $router.sheet) { sheet in
            switch sheet {
            case .pray: PrayView()
            case .paywall: PaywallView()
            case .devotional: DevotionalView(unlockAfter: false)
            }
        }
    }
}

struct MainTabs: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Today", systemImage: "sun.horizon.fill") }
            JournalView()
                .tabItem { Label("Journal", systemImage: "book.closed.fill") }
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
        }
        .toolbarBackground(Theme.night, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
    }
}
