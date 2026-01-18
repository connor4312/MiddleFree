import SwiftUI

@main
struct MiddleFreeApp: App {
	@NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

	var body: some Scene {
		Settings {
			SettingsView(settings: appDelegate.settings)
		}
	}
}
