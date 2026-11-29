import SwiftUI
import FamilyControls

struct OnboardingView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var purchases: Purchases

    @State private var step = 0
    @State private var showPicker = false
    @State private var draft = FamilyActivitySelection()
    @State private var accessDenied = false
    @State private var limitHit = false
    @State private var showPaywall = false

    var body: some View {
        ZStack {
            SkyBackground(glow: 0.35 + Double(step) * 0.08)
            VStack(spacing: 0) {
                progress
                Spacer(minLength: 16)
                Group {
                    switch step {
                    case 0: welcome
                    case 1: howItWorks
                    case 2: screenTime
                    case 3: chooseApps
                    default: notifications
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .trailing)))
                Spacer(minLength: 16)
            }
            .padding(24)
            .animation(.easeInOut(duration: 0.3), value: step)
        }
        .familyActivityPicker(isPresented: $showPicker, selection: $draft)
        .onChange(of: showPicker) { _, open in
            if !open {
                limitHit = !model.save(selection: draft, isPro: purchases.isPro)
                if limitHit { draft = model.selection }
            }
        }
        .fullScreenCover(isPresented: $showPaywall, onDismiss: finish) {
            PaywallView(fromOnboarding: true)
        }
    }

    private var progress: some View {
        HStack(spacing: 6) {
            ForEach(0..<5) { i in
                Capsule().fill(i <= step ? Theme.dawn : Theme.glassLine).frame(height: 4)
            }
        }
        .accessibilityHidden(true)
    }

    // MARK: Steps

    private var welcome: some View {
        VStack(spacing: 28) {
            Image(systemName: "hands.sparkles.fill").font(.system(size: 44)).foregroundStyle(Theme.dawn)
            Text("Pray before\nyou scroll").font(Theme.serif(44)).multilineTextAlignment(.center)
            Text("Still pauses the apps that pull you away and gives you a moment with God first.")
                .font(.title3).foregroundStyle(Theme.starDim).multilineTextAlignment(.center)
            VerseView(verse: VerseLibrary.all[0], size: 22).padding(.top, 8)
            Spacer().frame(height: 8)
            Button("Get started") { step = 1 }.buttonStyle(PrimaryButtonStyle())
        }
    }

    private var howItWorks: some View {
        VStack(alignment: .leading, spacing: 26) {
            Text("How it works").font(Theme.serif(38))
            row("hand.raised.fill", "You open TikTok or Instagram", "Still shows a short verse instead.")
            row("text.bubble.fill", "You take a moment to pray", "Say Amen, or write a one-line prayer.")
            row("lock.open.fill", "Your apps open", "For 15 minutes, then they pause again.")
            row("flame.fill", "Build a streak", "Watch your time with God grow day by day.")
            Button("Continue") { step = 2 }.buttonStyle(PrimaryButtonStyle()).padding(.top, 8)
        }
    }

    private var screenTime: some View {
        VStack(spacing: 24) {
            Image(systemName: "hourglass").font(.system(size: 44)).foregroundStyle(Theme.dawn)
            Text("Allow Screen Time access").font(Theme.serif(36)).multilineTextAlignment(.center)
            Text("Still uses Apple's Screen Time to pause the apps you choose. Your activity stays on your iPhone. We never see which apps you use.")
                .foregroundStyle(Theme.starDim).multilineTextAlignment(.center)
            if accessDenied {
                Text("Access wasn't allowed. Tap the button again, and choose Continue when iOS asks. If you use Screen Time with a passcode, you may need to enter it.")
                    .font(.footnote).foregroundStyle(Theme.dawn).multilineTextAlignment(.center)
            }
            Button(model.authorized ? "Continue" : "Allow access") {
                Task {
                    var granted = model.authorized
                    if !granted { granted = await model.requestScreenTimeAccess() }
                    if granted {
                        accessDenied = false
                        step = 3
                    } else {
                        accessDenied = true
                    }
                }
            }
            .buttonStyle(PrimaryButtonStyle())
        }
    }

    private var chooseApps: some View {
        VStack(spacing: 24) {
            Image(systemName: "apps.iphone").font(.system(size: 44)).foregroundStyle(Theme.dawn)
            Text("Which apps pull you away?").font(Theme.serif(36)).multilineTextAlignment(.center)
            Text(model.selectionCount == 0
                 ? "Pick the apps you want to pause. Most people start with TikTok, Instagram or YouTube."
                 : "\(model.selectionCount) selected. You can change this any time in Settings.")
                .foregroundStyle(Theme.starDim).multilineTextAlignment(.center)
            if limitHit {
                Text("The free plan pauses \(Config.freeAppLimit) app. Upgrade to pause as many as you like.")
                    .font(.footnote).foregroundStyle(Theme.dawn).multilineTextAlignment(.center)
            }
            Button(model.selectionCount == 0 ? "Choose apps" : "Change apps") {
                draft = model.selection
                showPicker = true
            }
            .buttonStyle(GlassButtonStyle())
            Button("Continue") { step = 4 }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(model.selectionCount == 0)
                .opacity(model.selectionCount == 0 ? 0.5 : 1)
        }
    }

    private var notifications: some View {
        VStack(spacing: 24) {
            Image(systemName: "bell.badge.fill").font(.system(size: 44)).foregroundStyle(Theme.dawn)
            Text("One more thing").font(Theme.serif(36)).multilineTextAlignment(.center)
            Text("When you tap “Pray to unlock”, Still sends a notification that opens the prayer screen. Please allow notifications so it can reach you.")
                .foregroundStyle(Theme.starDim).multilineTextAlignment(.center)
            Button("Allow notifications") {
                Task {
                    await model.requestNotifications()
                    if purchases.isPro { finish() } else { showPaywall = true }
                }
            }
            .buttonStyle(PrimaryButtonStyle())
        }
    }

    private func row(_ icon: String, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon).font(.title3).foregroundStyle(Theme.dawn).frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline)
                Text(detail).foregroundStyle(Theme.starDim)
            }
        }
    }

    private func finish() {
        model.onboarded = true
        ShieldController.applyShields()
    }
}
