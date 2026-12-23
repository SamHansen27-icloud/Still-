import SwiftUI
import FamilyControls
import StoreKit

struct SettingsView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var purchases: Purchases
    @EnvironmentObject private var router: Router

    @State private var showPicker = false
    @State private var draft = FamilyActivitySelection()
    @State private var showManage = false

    private let durations = [15, 30, 60]

    var body: some View {
        NavigationStack {
            Form {
                Group {
                    Section {
                        Toggle("Pause my apps", isOn: $model.blockingEnabled)
                        Button {
                            draft = model.selection
                            showPicker = true
                        } label: {
                            HStack {
                                Text("Choose apps").foregroundStyle(Theme.text)
                                Spacer()
                                Text("\(model.selectionCount) selected").foregroundStyle(Theme.textDim)
                            }
                        }
                        Picker("Open apps for", selection: unlockBinding) {
                            ForEach(durations, id: \.self) { m in
                                Text(m == 60 ? "1 hour" : "\(m) minutes").tag(m)
                            }
                        }
                    } header: {
                        Text("Pausing")
                    } footer: {
                        Text(purchases.isPro ? "After you pray, your apps open for this long." : "Free plan: 1 app, 15 minutes. Pro unlocks more apps and longer times.")
                    }

                    Section {
                        Toggle("Morning lock", isOn: morningBinding)
                        if model.morningLockEnabled {
                            DatePicker("Until", selection: $model.morningLockTime, displayedComponents: .hourAndMinute)
                        }
                    } header: {
                        Text("Mornings")
                    } footer: {
                        Text("Before this time, your first unlock of the day starts with a 2-minute devotional.")
                    }

                    Section("Still Pro") {
                        if purchases.isPro {
                            Label("You have Still Pro. Thank you!", systemImage: "checkmark.seal.fill")
                            Button("Manage subscription") { showManage = true }
                        } else {
                            Button("Upgrade to Still Pro") { router.sheet = .paywall }
                        }
                        Button("Restore purchases") { Task { await purchases.restore() } }
                    }

                    Section("About") {
                        Link("Privacy policy", destination: Config.privacyURL)
                        Link("Terms of use", destination: Config.termsURL)
                        Link("Help and support", destination: Config.supportURL)
                        HStack {
                            Text("Version")
                            Spacer()
                            Text(appVersion).foregroundStyle(Theme.textDim)
                        }
                        Text("Scripture quotations are from the King James Version.")
                            .font(.footnote).foregroundStyle(Theme.textDim)
                    }
                }
                .listRowBackground(Theme.panel)
            }
            .scrollContentBackground(.hidden)
            .background(GroundBackground())
            .navigationTitle("Settings")
            .toolbarBackground(Theme.ground, for: .navigationBar)
        }
        .familyActivityPicker(isPresented: $showPicker, selection: $draft)
        .onChange(of: showPicker) { _, open in
            if !open, !model.save(selection: draft, isPro: purchases.isPro) {
                router.sheet = .paywall
            }
        }
        .manageSubscriptionsSheet(isPresented: $showManage)
        .alert("Something went wrong", isPresented: errorBinding) {
            Button("OK", role: .cancel) { purchases.errorMessage = nil }
        } message: {
            Text(purchases.errorMessage ?? "")
        }
    }

    private var unlockBinding: Binding<Int> {
        Binding(
            get: { model.unlockMinutes },
            set: { newValue in
                if newValue > 15 && !purchases.isPro { router.sheet = .paywall } else { model.unlockMinutes = newValue }
            }
        )
    }

    private var morningBinding: Binding<Bool> {
        Binding(
            get: { model.morningLockEnabled },
            set: { on in
                if on && !purchases.isPro { router.sheet = .paywall } else { model.morningLockEnabled = on }
            }
        )
    }

    private var errorBinding: Binding<Bool> {
        Binding(get: { purchases.errorMessage != nil }, set: { if !$0 { purchases.errorMessage = nil } })
    }

    private var appVersion: String {
        let v = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        let b = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        return "\(v) (\(b))"
    }
}
