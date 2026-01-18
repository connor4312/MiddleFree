import Foundation
import ServiceManagement

@MainActor
enum LaunchAtLogin {
	static var isEnabled: Bool {
		SMAppService.mainApp.status == .enabled
	}

	static func setEnabled(_ enabled: Bool) {
		do {
			if enabled {
				try SMAppService.mainApp.register()
			} else {
				try SMAppService.mainApp.unregister()
			}
		} catch {
			// If this fails (e.g., app not in /Applications or not signed), the UI will refresh back.
		}
	}
}
