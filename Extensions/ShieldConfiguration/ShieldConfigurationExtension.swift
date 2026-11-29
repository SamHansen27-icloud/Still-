import ManagedSettings
import ManagedSettingsUI
import UIKit

/// Draws the pause screen people see when they open a paused app: a Bible verse and a "Pray to unlock" button.
class ShieldConfigurationExtension: ShieldConfigurationDataSource {
    private let night = UIColor(red: 0.078, green: 0.102, blue: 0.200, alpha: 1)
    private let dawn = UIColor(red: 0.914, green: 0.714, blue: 0.373, alpha: 1)
    private let dawnInk = UIColor(red: 0.106, green: 0.086, blue: 0.031, alpha: 1)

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
        let title = name.map { "\($0) is paused" } ?? "Paused for a moment"
        let icon = UIImage(systemName: "hands.sparkles.fill")?
            .withTintColor(dawn, renderingMode: .alwaysOriginal)

        return ShieldConfiguration(
            backgroundBlurStyle: .systemUltraThinMaterialDark,
            backgroundColor: night,
            icon: icon,
            title: ShieldConfiguration.Label(text: title, color: .white),
            subtitle: ShieldConfiguration.Label(
                text: "“\(verse.text)”\n\(verse.reference)",
                color: UIColor(white: 0.88, alpha: 1)
            ),
            primaryButtonLabel: ShieldConfiguration.Label(text: "Pray to unlock", color: dawnInk),
            primaryButtonBackgroundColor: dawn,
            secondaryButtonLabel: ShieldConfiguration.Label(text: "Not now", color: .white)
        )
    }
}
