import Foundation

/// Values you change before release. See README "Before your first release".
enum Config {
    /// Must match the subscription product IDs you create in App Store Connect.
    static let yearlyProductID = "still.pro.yearly"
    static let monthlyProductID = "still.pro.monthly"
    static var productIDs: [String] { [yearlyProductID, monthlyProductID] }

    /// Your hosted privacy policy (docs/privacy.html on GitHub Pages works).
    static let privacyURL = URL(string: "https://YOUR-GITHUB-USERNAME.github.io/still/privacy.html")!
    /// Apple's standard license agreement. Fine to keep unless you write your own terms.
    static let termsURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
    /// Where people can reach you for help.
    static let supportEmail = "support@example.com"

    /// How many apps the free plan can pause.
    static let freeAppLimit = 1
}
