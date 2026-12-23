import SwiftUI
import UIKit
import FamilyControls
import ManagedSettings

struct HomeView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var purchases: Purchases
    @EnvironmentObject private var router: Router

    @State private var showPicker = false
    @State private var draft = FamilyActivitySelection()
    @State private var limitHit = false
    @Environment(\.openURL) private var openURL

    var body: some View {
        NavigationStack {
            ZStack {
                GroundBackground()
                ScrollView {
                    VStack(spacing: 20) {
                        greeting
                        if !model.authorized { screenTimeWarning } else if !model.notificationsAllowed { notificationWarning }
                        streakCard
                        statusCard
                        statsRow
                        if purchases.isPro { devotionalCard }
                        appsCard
                        if !purchases.isPro { upgradeCard }
                    }
                    .padding(20)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .familyActivityPicker(isPresented: $showPicker, selection: $draft)
        .onChange(of: showPicker) { _, open in
            if !open {
                if !model.save(selection: draft, isPro: purchases.isPro) {
                    router.sheet = .paywall
                }
            }
        }
    }

    private var greeting: some View {
        VStack(alignment: .leading, spacing: 4) {
            Eyebrow(text: Date().formatted(.dateTime.weekday(.wide).month().day()))
            Text(greetingText).font(Theme.display(38))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var greetingText: String {
        let h = Calendar.current.component(.hour, from: Date())
        return h < 12 ? "Good morning" : h < 18 ? "Good afternoon" : "Good evening"
    }

    // MARK: Permission warnings

    private var screenTimeWarning: some View {
        PanelCard {
            VStack(alignment: .leading, spacing: 10) {
                Label("Screen Time access is off", systemImage: "exclamationmark.triangle.fill")
                    .font(.headline).foregroundStyle(Theme.gold)
                Text("Still can't pause your apps without it. Allow access, then choose your apps again.")
                    .foregroundStyle(Theme.textDim)
                Button("Allow access") {
                    Task {
                        if await model.requestScreenTimeAccess() { ShieldController.applyShields() }
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
            }
        }
    }

    private var notificationWarning: some View {
        PanelCard {
            VStack(alignment: .leading, spacing: 10) {
                Label("Notifications are off", systemImage: "bell.slash.fill")
                    .font(.headline).foregroundStyle(Theme.gold)
                Text("“Pray to unlock” on the pause screen works by sending you a notification. Turn notifications on, or open Still and tap “Pray to unlock” here.")
                    .foregroundStyle(Theme.textDim)
                Button("Open Settings") { openURL(URL(string: UIApplication.openSettingsURLString)!) }
                    .buttonStyle(SecondaryButtonStyle())
            }
        }
    }

    // MARK: Lock status

    private var statusCard: some View {
        TimelineView(.periodic(from: .now, by: 30)) { _ in
            PanelCard {
                VStack(alignment: .leading, spacing: 14) {
                    if !model.blockingEnabled {
                        Label("Pausing is turned off", systemImage: "pause.circle")
                            .font(.headline)
                        Text("Turn it back on in Settings when you're ready.").foregroundStyle(Theme.textDim)
                    } else if model.isUnlocked, let until = model.unlockUntil {
                        Label("Apps open until \(until.formatted(date: .omitted, time: .shortened))", systemImage: "lock.open.fill")
                            .font(.headline)
                        Text("They'll pause again automatically.").foregroundStyle(Theme.textDim)
                        Button("Pause them now") { model.lockNow() }.buttonStyle(SecondaryButtonStyle())
                    } else {
                        Label("Your apps are paused", systemImage: "lock.fill").font(.headline)
                        Text("Take a moment with God to open them for \(model.unlockMinutes) minutes.")
                            .foregroundStyle(Theme.textDim)
                        Button("Pray to unlock") { router.sheet = .pray }.buttonStyle(PrimaryButtonStyle())
                    }
                }
            }
        }
    }

    // MARK: Streak

    /// This week's window: one pane for each day, lit on the days they prayed.
    private var streakCard: some View {
        let lit = model.litPanes
        return HStack(spacing: 22) {
            GlassWindow(lit: lit, height: 230)
            VStack(alignment: .leading, spacing: 4) {
                Text("\(model.streak)")
                    .font(Theme.display(72)).foregroundStyle(Theme.gold)
                    .contentTransition(.numericText())
                    .lineLimit(1).minimumScaleFactor(0.5)
                Text(model.streak == 1 ? "day putting God first" : "days putting God first")
                    .font(.headline)
                Text(paneText(lit.count))
                    .font(.subheadline).foregroundStyle(Theme.textDim)
                    .padding(.top, 6)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
        .id(model.statsVersion)
    }

    private func paneText(_ count: Int) -> String {
        switch count {
        case 0: return "Pray today to light this week's first pane"
        case StainedGlass.paneCount: return "This week's window is complete"
        default: return "\(count) of \(StainedGlass.paneCount) panes lit this week"
        }
    }

    private var statsRow: some View {
        HStack(alignment: .top, spacing: 14) {
            stat("\(model.pausesThisWeek)", "pauses this week", Theme.gold)
            stat("\(model.prayersThisWeek)", "prayers this week", Theme.sky)
            stat("\(model.skipCount)", "times you chose not to scroll", Theme.rose)
        }
        .id(model.statsVersion)
    }

    private func stat(_ value: String, _ label: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value).font(Theme.display(30)).foregroundStyle(color)
            Text(label).font(.footnote).foregroundStyle(Theme.textDim).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .combine)
    }

    // MARK: Devotional

    private var devotionalCard: some View {
        Button { router.sheet = .devotional } label: {
            PanelCard {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Eyebrow(text: "Morning devotional")
                        Text(model.devotionalDoneToday ? "Done for today. Read it again?" : "Two minutes with God")
                            .font(.headline).foregroundStyle(Theme.text)
                    }
                    Spacer()
                    Image(systemName: model.devotionalDoneToday ? "checkmark.circle.fill" : "sunrise.fill")
                        .font(.title2).foregroundStyle(Theme.gold)
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: Apps

    private var appsCard: some View {
        PanelCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Eyebrow(text: "Paused apps")
                    Spacer()
                    Button("Edit") {
                        draft = model.selection
                        showPicker = true
                    }
                    .font(.subheadline.weight(.semibold))
                }
                if model.selectionCount == 0 {
                    Text("No apps chosen yet.").foregroundStyle(Theme.textDim)
                } else {
                    ForEach(Array(model.selection.applicationTokens), id: \.self) { token in
                        Label(token).labelStyle(.titleAndIcon)
                    }
                    ForEach(Array(model.selection.categoryTokens), id: \.self) { token in
                        Label(token).labelStyle(.titleAndIcon)
                    }
                    ForEach(Array(model.selection.webDomainTokens), id: \.self) { token in
                        Label(token).labelStyle(.titleAndIcon)
                    }
                }
            }
        }
    }

    private var upgradeCard: some View {
        Button { router.sheet = .paywall } label: {
            PanelCard {
                HStack(spacing: 12) {
                    Image(systemName: "sparkles").font(.title2).foregroundStyle(Theme.gold)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Still Pro").font(.headline).foregroundStyle(Theme.text)
                        Text("Pause every app, verses by topic, journal and morning lock.")
                            .font(.subheadline).foregroundStyle(Theme.textDim)
                            .multilineTextAlignment(.leading)
                    }
                    Spacer()
                    Image(systemName: "chevron.right").foregroundStyle(Theme.textDim)
                }
            }
        }
        .buttonStyle(.plain)
    }
}
