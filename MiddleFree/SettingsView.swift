import SwiftUI

struct SettingsView: View {
	@ObservedObject var settings: AppSettings

	var body: some View {
		Form {
			Toggle("Enabled", isOn: $settings.isEnabled)
			Picker("Trigger", selection: $settings.triggerModifier) {
				ForEach(TriggerModifier.allCases) { modifier in
					Text(modifier.displayName).tag(modifier)
				}
			}
			Text("MiddleFree translates the selected modifier + left click into a middle click.")
				.font(.footnote)
				.foregroundStyle(.secondary)
			Text("Note: Fn detection can be unreliable depending on hardware/OS.")
				.font(.footnote)
				.foregroundStyle(.secondary)
		}
		.padding(12)
		.frame(width: 420)
	}
}
