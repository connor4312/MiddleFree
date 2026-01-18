import AppKit
import Combine
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
	let settings = AppSettings()
	private let eventTapManager: EventTapManager
	private var statusItem: NSStatusItem?

	private var triggerMenuItems: [TriggerModifier: NSMenuItem] = [:]
	private var enabledMenuItem: NSMenuItem?
	private var launchAtLoginMenuItem: NSMenuItem?

	override init() {
		eventTapManager = EventTapManager(triggerProvider: { [weak settings] in
			settings?.triggerModifier ?? .command
		})
		super.init()
	}

	func applicationDidFinishLaunching(_ notification: Notification) {
		NSApp.setActivationPolicy(.accessory)
		setupStatusItem()

		Permissions.requestAccessibilityPrompt()
		syncRunningState()

		settings.objectWillChange.sink { [weak self] _ in
			self?.syncRunningState()
			self?.refreshMenuState()
		}
		.store(in: &cancellables)
	}

	private var cancellables: Set<AnyCancellable> = []
}

@MainActor
private extension AppDelegate {
	func setupStatusItem() {
		let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
		if let button = item.button {
			button.image = NSImage(systemSymbolName: "circle.grid.3x3.fill", accessibilityDescription: "MiddleFree")
			button.imagePosition = .imageOnly
		}

		let menu = NSMenu()

		let enabled = NSMenuItem(title: "Enabled", action: #selector(toggleEnabled), keyEquivalent: "e")
		enabled.target = self
		menu.addItem(enabled)
		enabledMenuItem = enabled

		let launchAtLogin = NSMenuItem(title: "Launch at Login", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
		launchAtLogin.target = self
		menu.addItem(launchAtLogin)
		launchAtLoginMenuItem = launchAtLogin

		menu.addItem(.separator())

		let triggerRoot = NSMenuItem(title: "Trigger", action: nil, keyEquivalent: "")
		let triggerSubmenu = NSMenu(title: "Trigger")
		for modifier in TriggerModifier.allCases {
			let item = NSMenuItem(title: modifier.displayName, action: #selector(selectTrigger(_:)), keyEquivalent: "")
			item.target = self
			item.representedObject = modifier.rawValue
			triggerSubmenu.addItem(item)
			triggerMenuItems[modifier] = item
		}
		triggerRoot.submenu = triggerSubmenu
		menu.addItem(triggerRoot)

		menu.addItem(.separator())

		let permissions = NSMenuItem(title: "Grant Accessibility Permission…", action: #selector(openAccessibilitySettings), keyEquivalent: "")
		permissions.target = self
		menu.addItem(permissions)

		let settingsItem = NSMenuItem(title: "Settings…", action: #selector(openSettings), keyEquivalent: ",")
		settingsItem.target = self
		menu.addItem(settingsItem)

		menu.addItem(.separator())

		let quit = NSMenuItem(title: "Quit MiddleFree", action: #selector(quitApp), keyEquivalent: "q")
		quit.target = self
		menu.addItem(quit)

		item.menu = menu
		statusItem = item

		refreshMenuState()
	}

	func syncRunningState() {
		if !settings.isEnabled {
			eventTapManager.stop()
			return
		}

		guard Permissions.isAccessibilityTrusted() else {
			eventTapManager.stop()
			return
		}

		eventTapManager.start()
	}

	func refreshMenuState() {
		enabledMenuItem?.state = settings.isEnabled ? .on : .off
		launchAtLoginMenuItem?.state = LaunchAtLogin.isEnabled ? .on : .off
		for (modifier, item) in triggerMenuItems {
			item.state = (modifier == settings.triggerModifier) ? .on : .off
		}
	}

	@objc func toggleEnabled() {
		settings.isEnabled.toggle()
	}

	@objc func toggleLaunchAtLogin() {
		LaunchAtLogin.setEnabled(!LaunchAtLogin.isEnabled)
		refreshMenuState()
	}

	@objc func selectTrigger(_ sender: NSMenuItem) {
		guard let raw = sender.representedObject as? String,
			  let modifier = TriggerModifier(rawValue: raw) else {
			return
		}
		settings.triggerModifier = modifier
	}

	@objc func openAccessibilitySettings() {
		Permissions.openAccessibilitySettings()
	}

	@objc func openSettings() {
		NSApp.activate(ignoringOtherApps: true)
		if !NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil) {
			_ = NSApp.sendAction(Selector(("showPreferencesWindow:")), to: nil, from: nil)
		}
	}

	@objc func quitApp() {
		NSApp.terminate(nil)
	}
}
