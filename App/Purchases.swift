import StoreKit

/// Still Pro subscriptions with StoreKit 2 (no third-party service needed).
@MainActor
final class Purchases: ObservableObject {
    @Published private(set) var products: [Product] = []
    @Published private(set) var isPro: Bool = SharedStore.shared.isPro
    @Published private(set) var trialEligible = false
    @Published private(set) var loading = false
    @Published var errorMessage: String?

    private var updatesTask: Task<Void, Never>?

    init() {
        updatesTask = Task { [weak self] in
            for await result in Transaction.updates {
                if case .verified(let transaction) = result {
                    await transaction.finish()
                }
                await self?.refresh()
            }
        }
        Task { await load() }
    }

    deinit { updatesTask?.cancel() }

    var yearly: Product? { products.first { $0.id == Config.yearlyProductID } }
    var monthly: Product? { products.first { $0.id == Config.monthlyProductID } }

    func load() async {
        do {
            let found = try await Product.products(for: Config.productIDs)
            products = Config.productIDs.compactMap { id in found.first { $0.id == id } }
            if let sub = yearly?.subscription, sub.introductoryOffer != nil {
                trialEligible = await sub.isEligibleForIntroOffer
            } else {
                trialEligible = false
            }
        } catch {
            errorMessage = "Couldn't load prices. Check your connection and try again."
        }
        await refresh()
    }

    func refresh() async {
        var pro = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let t) = result, Config.productIDs.contains(t.productID), t.revocationDate == nil {
                pro = true
            }
        }
        isPro = pro
        SharedStore.shared.isPro = pro
    }

    /// Returns true when the purchase went through.
    func purchase(_ product: Product) async -> Bool {
        loading = true
        defer { loading = false }
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    await transaction.finish()
                    await refresh()
                    return isPro
                }
                errorMessage = "Apple couldn't verify this purchase. Please try again."
            case .pending:
                errorMessage = "Your purchase is waiting for approval."
            case .userCancelled:
                break
            @unknown default:
                break
            }
        } catch {
            errorMessage = "The purchase didn't go through. Please try again."
        }
        return false
    }

    func restore() async {
        loading = true
        defer { loading = false }
        do {
            try await AppStore.sync()
            await refresh()
            if !isPro { errorMessage = "No active Still Pro subscription was found for this Apple ID." }
        } catch {
            errorMessage = "Couldn't restore purchases. Please try again."
        }
    }

    // MARK: Display helpers

    func trialText(for product: Product) -> String? {
        guard trialEligible, let offer = product.subscription?.introductoryOffer, offer.paymentMode == .freeTrial else { return nil }
        return "\(Self.describe(offer.period)) free"
    }

    func monthlyEquivalent(for product: Product) -> String? {
        guard product.subscription?.subscriptionPeriod.unit == .year else { return nil }
        return (product.price / 12).formatted(product.priceFormatStyle)
    }

    static func describe(_ period: Product.SubscriptionPeriod) -> String {
        let unit: String
        switch period.unit {
        case .day: unit = "day"
        case .week: unit = "week"
        case .month: unit = "month"
        case .year: unit = "year"
        default: unit = "period"
        }
        return period.value == 1 ? "1 \(unit)" : "\(period.value) \(unit)s"
    }

    static func perPeriod(_ product: Product) -> String {
        guard let period = product.subscription?.subscriptionPeriod else { return product.displayPrice }
        let unit = period.unit == .year ? "year" : period.unit == .month ? "month" : period.unit == .week ? "week" : "day"
        return "\(product.displayPrice)/\(unit)"
    }
}
