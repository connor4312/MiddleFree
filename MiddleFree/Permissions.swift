import AppKit
import ApplicationServices

enum Permissions {
	static func isAccessibilityTrusted() -> Bool {
		AXIsProcessTrusted()
	}

	@discardableResult
	static func requestAccessibilityPrompt() -> Bool {
		let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
		let options = [key: true] as CFDictionary
		return AXIsProcessTrustedWithOptions(options)
	}

	static func openAccessibilitySettings() {
		guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") else {
			return
		}
		NSWorkspace.shared.open(url)
	}
}
