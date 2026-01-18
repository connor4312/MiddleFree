import Foundation

@MainActor
final class AppSettings: ObservableObject {
	private enum Keys {
		static let modifier = "triggerModifier"
		static let enabled = "enabled"
	}

	@Published var triggerModifier: TriggerModifier {
		didSet {
			UserDefaults.standard.set(triggerModifier.rawValue, forKey: Keys.modifier)
		}
	}

	@Published var isEnabled: Bool {
		didSet {
			UserDefaults.standard.set(isEnabled, forKey: Keys.enabled)
		}
	}

	init() {
		let raw = UserDefaults.standard.string(forKey: Keys.modifier)
		self.triggerModifier = TriggerModifier(rawValue: raw ?? "") ?? .command
		if UserDefaults.standard.object(forKey: Keys.enabled) == nil {
			self.isEnabled = true
			UserDefaults.standard.set(true, forKey: Keys.enabled)
		} else {
			self.isEnabled = UserDefaults.standard.bool(forKey: Keys.enabled)
		}
	}
}
