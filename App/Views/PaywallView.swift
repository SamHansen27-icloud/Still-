import SwiftUI
import StoreKit

struct PaywallView: View {
    var fromOnboarding = false

    @EnvironmentObject private var purchases: Purchases
    @Environment(\.dismiss) private var dismiss
    @State private var selectedID = Config.yearlyProductID

    var body: some View {
        ZStack {
            GroundBackground()
            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button(fromOnboarding ? "Not now" : "Close") { dismiss() }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.textDim)
                }
                ScrollView {
                    VStack(spacing: 22) {
                        Text("Seek first.\nScroll later.")
                            .font(Theme.display(40)).multilineTextAlignment(.center)
                            .padding(.top, 12)
                        VStack(alignment: .leading, spacing: 12) {
                            feature("Pause every app that pulls you away")
                            feature("Verses for anxiety, hope, rest and more")
                            feature("Private prayer journal")
                            feature("Morning lock with a 2-minute devotional")
                            feature("Open apps for 15, 30 or 60 minutes")
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        if purchases.products.isEmpty {
                            ProgressView().padding()
                            if purchases.errorMessage != nil {
                                Button("Try again") { Task { await purchases.load() } }
                                    .buttonStyle(SecondaryButtonStyle())
                            }
                        } else {
                            VStack(spacing: 10) {
                                ForEach(purchases.products, id: \.id) { product in
                                    planRow(product)
                                }
                            }
                        }
                    }
                }
                VStack(spacing: 10) {
                    Button(ctaTitle) { buy() }
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(selectedProduct == nil || purchases.loading)
                    Text(renewalNote)
                        .font(.caption2).foregroundStyle(Theme.textDim).multilineTextAlignment(.center)
                    HStack(spacing: 16) {
                        Button("Restore") { Task { await purchases.restore(); if purchases.isPro { dismiss() } } }
                        Link("Terms", destination: Config.termsURL)
                        Link("Privacy", destination: Config.privacyURL)
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.textDim)
                }
                .padding(.top, 12)
            }
            .padding(22)
            if purchases.loading { ProgressView().controlSize(.large) }
        }
        .alert("Something went wrong", isPresented: errorBinding) {
            Button("OK", role: .cancel) { purchases.errorMessage = nil }
        } message: {
            Text(purchases.errorMessage ?? "")
        }
    }

    private var selectedProduct: Product? { purchases.products.first { $0.id == selectedID } }

    private var ctaTitle: String {
        guard let p = selectedProduct else { return "Continue" }
        if let trial = purchases.trialText(for: p) { return "Start \(trial)" }
        return "Continue · \(Purchases.perPeriod(p))"
    }

    private var renewalNote: String {
        guard let p = selectedProduct else { return "" }
        let price = Purchases.perPeriod(p)
        if let trial = purchases.trialText(for: p) {
            return "\(trial.capitalized), then \(price). Renews automatically until you cancel in Settings › Apple ID › Subscriptions at least 24 hours before renewal."
        }
        return "\(price). Renews automatically until you cancel in Settings › Apple ID › Subscriptions at least 24 hours before renewal."
    }

    private func feature(_ text: String) -> some View {
        Label {
            Text(text)
        } icon: {
            Image(systemName: "checkmark").foregroundStyle(Theme.gold).fontWeight(.bold)
        }
    }

    private func planRow(_ product: Product) -> some View {
        let selected = product.id == selectedID
        let isYearly = product.id == Config.yearlyProductID
        return Button { selectedID = product.id } label: {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(isYearly ? "Yearly" : "Monthly").font(.headline)
                        if isYearly {
                            Text("Best value").font(.caption2.weight(.heavy))
                                .padding(.horizontal, 6).padding(.vertical, 2)
                                .background(Theme.gold, in: RoundedRectangle(cornerRadius: 5))
                                .foregroundStyle(Theme.goldInk)
                        }
                    }
                    Text(purchases.trialText(for: product).map { "\($0.capitalized), then \(Purchases.perPeriod(product))" } ?? Purchases.perPeriod(product))
                        .font(.caption).foregroundStyle(Theme.textDim)
                }
                Spacer()
                // Apple requires the billed amount to be the most prominent price.
                VStack(alignment: .trailing, spacing: 2) {
                    Text(Purchases.perPeriod(product)).font(.headline)
                    if let perMonth = purchases.monthlyEquivalent(for: product) {
                        Text("\(perMonth)/mo").font(.caption2).foregroundStyle(Theme.textDim)
                    }
                }
            }
            .padding(14)
            .background(selected ? Theme.gold.opacity(0.14) : Theme.panel, in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(selected ? Theme.gold : Theme.panelLine, lineWidth: selected ? 2 : 1))
            .foregroundStyle(Theme.text)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var errorBinding: Binding<Bool> {
        Binding(get: { purchases.errorMessage != nil && !purchases.products.isEmpty },
                set: { if !$0 { purchases.errorMessage = nil } })
    }

    private func buy() {
        guard let product = selectedProduct else { return }
        Task {
            if await purchases.purchase(product) { dismiss() }
        }
    }
}
