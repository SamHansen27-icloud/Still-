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
                SkyBackground(glow: 0.3)
                ScrollView {
                    VStack(spacing: 18) {
                        greeting
                        if !model.authorized { screenTimeWarning } else if !model.notificationsAllowed { notificationWarning }
                        statusCard
                        streakCard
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
            Text(greetingText).font(Theme.serif(34))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var greetingText: String {
        let h = Calendar.current.component(.hour, from: Date())
        return h < 12 ? "Good morning" : h < 18 ? "Good afternoon" : "Good evening"
    }

    // MARK: Permission warnings

    private var screenTimeWarning: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Label("Screen Time access is off", systemImage: "exclamationmark.triangle.fill")
                    .font(.headline).foregroundStyle(Theme.dawn)
                Text("Still can't pause your apps without it. Allow access, then choose your apps again.")
                    .foregroundStyle(Theme.starDim)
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
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Label("Notifications are off", systemImage: "bell.slash.fill")
                    .font(.headline).foregroundStyle(Theme.dawn)
                Text("“Pray to unlock” on the pause screen works by sending you a notification. Turn notifications on, or open Still and tap “Pray to unlock” here.")
                    .foregroundStyle(Theme.starDim)
                Button("Open Settings") { openURL(URL(string: UIApplication.openSettingsURLString)!) }
                    .buttonStyle(GlassButtonStyle())
            }
        }
    }

    // MARK: Lock status

    private var statusCard: some View {
        TimelineView(.periodic(from: .now, by: 30)) { _ in
            GlassCard {
                VStack(alignment: .leading, spacing: 14) {
                    if !model.blockingEnabled {
                        Label("Pausing is turned off", systemImage: "pause.circle")
                            .font(.headline)
                        Text("Turn it back on in Settings when you're ready.").foregroundStyle(Theme.starDim)
                    } else if model.isUnlocked, let until = model.unlockUntil {
                        Label("Apps open until \(until.formatted(date: .omitted, time: .shortened))", systemImage: "lock.open.fill")
                            .font(.headline)
                        Text("They'll pause again automatically.").foregroundStyle(Theme.starDim)
                        Button("Pause them now") { model.lockNow() }.buttonStyle(GlassButtonStyle())
                    } else {
                        Label("Your apps are paused", systemImage: "lock.fill").font(.headline)
                        Text("Take a moment with God to open them for \(model.unlockMinutes) minutes.")
                            .foregroundStyle(Theme.starDim)
                        Button("Pray to unlock") { router.sheet = .pray }.buttonStyle(PrimaryButtonStyle())
                    }
                }
            }
        }
    }

    // MARK: Streak

    private var streakCard: some View {
        let days = model.activeDays
        let week = (0..<7).reversed().compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: Date()) }
        return GlassCard {
            VStack(spacing: 14) {
                Text("\(model.streak)")
                    .font(Theme.serif(64)).foregroundStyle(Theme.dawn)
                    .contentTransition(.numericText())
                Eyebrow(text: model.streak == 1 ? "day putting God first" : "days putting God first")
                HStack(spacing: 6) {
                    ForEach(week, id: \.self) { day in
                        let done = days.contains(Day.key(day))
                        VStack(spacing: 4) {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(done ? Theme.dawn : Theme.glass)
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(done ? Theme.dawn : Theme.glassLine))
                                .frame(height: 28)
                            Text(day.formatted(.dateTime.weekday(.narrow)))
                                .font(.caption2).foregroundStyle(Theme.starDim)
                        }
                        .accessibilityLabel("\(day.formatted(.dateTime.weekday(.wide))): \(done ? "prayed" : "no prayer yet")")
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
        .id(model.statsVersion)
    }

    private var statsRow: some View {
        HStack(spacing: 12) {
            stat("\(model.pausesThisWeek)", "pauses this week")
            stat("\(model.prayersThisWeek)", "prayers this week")
            stat("\(model.skipCount)", "times you chose not to scroll")
        }
        .id(model.statsVersion)
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value).font(.title2.weight(.bold)).monospacedDigit()
            Text(label).font(.caption).foregroundStyle(Theme.starDim).fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 92, alignment: .topLeading)
        .background(Theme.glass, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.glassLine))
    }

    // MARK: Devotional

    private var devotionalCard: some View {
        Button { router.sheet = .devotional } label: {
            GlassCard {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Eyebrow(text: "Morning devotional")
                        Text(model.devotionalDoneToday ? "Done for today. Read it again?" : "Two minutes with God")
                            .font(.headline).foregroundStyle(Theme.star)
                    }
                    Spacer()
                    Image(systemName: model.devotionalDoneToday ? "checkmark.circle.fill" : "sunrise.fill")
                        .font(.title2).foregroundStyle(Theme.dawn)
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: Apps

    private var appsCard: some View {
        GlassCard {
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
                    Text("No apps chosen yet.").foregroundStyle(Theme.starDim)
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
            GlassCard {
                HStack(spacing: 12) {
                    Image(systemName: "sparkles").font(.title2).foregroundStyle(Theme.dawn)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Still Pro").font(.headline).foregroundStyle(Theme.star)
                        Text("Pause every app, verses by topic, journal and morning lock.")
                            .font(.subheadline).foregroundStyle(Theme.starDim)
                            .multilineTextAlignment(.leading)
                    }
                    Spacer()
                    Image(systemName: "chevron.right").foregroundStyle(Theme.starDim)
                }
            }
        }
        .buttonStyle(.plain)
    }
}
