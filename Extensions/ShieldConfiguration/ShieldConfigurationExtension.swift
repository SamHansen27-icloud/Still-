import ManagedSettings
import ManagedSettingsUI
import UIKit

/// Draws the pause screen people see when they open a paused app: the stained glass window, a Bible verse and a "Pray to unlock" button.
class ShieldConfigurationExtension: ShieldConfigurationDataSource {
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        make(name: application.localizedDisplayName)
    }

    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        make(name: application.localizedDisplayName)
    }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        make(name: webDomain.domain)
    }

    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
        make(name: webDomain.domain)
    }

    private func make(name: String?) -> ShieldConfiguration {
        let verse = VerseLibrary.verseForNow()
        let title = "Take a breath first"
        return ShieldConfiguration(
            backgroundBlurStyle: .systemUltraThinMaterialDark,
            backgroundColor: StainedGlass.ground,
            icon: StainedGlass.image(height: 120),
            title: ShieldConfiguration.Label(text: title, color: .white),
            subtitle: ShieldConfiguration.Label(
                text: "“\(verse.text)”\n\(verse.reference)",
                color: UIColor(red: 0.80, green: 0.88, blue: 0.87, alpha: 1)
            ),
            primaryButtonLabel: ShieldConfiguration.Label(text: "Pray to unlock", color: StainedGlass.goldInk),
            primaryButtonBackgroundColor: StainedGlass.gold,
            secondaryButtonLabel: ShieldConfiguration.Label(text: "Not now", color: .white)
        )
    }
}
