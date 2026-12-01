import Foundation

/// Values you change before release. See README "Before your first release".
enum Config {
    /// Must match the subscription product IDs you create in App Store Connect.
    static let yearlyProductID = "still.pro.yearly"
    static let monthlyProductID = "still.pro.monthly"
    static var productIDs: [String] { [yearlyProductID, monthlyProductID] }

    /// Your hosted privacy policy (docs/privacy.html on GitHub Pages works).
    static let privacyURL = URL(string: "https://samhansen27-icloud.github.io/Still-/privacy.html")!
    /// Apple's standard license agreement. Fine to keep unless you write your own terms.
    static let termsURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
    /// Support page (docs/index.html on GitHub Pages).
    static let supportURL = URL(string: "https://samhansen27-icloud.github.io/Still-/")!

    /// How many apps the free plan can pause.
    static let freeAppLimit = 1
}
