import Foundation
import ApplicationServices

final class EventTapManager {
	private static let syntheticUserData: Int64 = 0x4D_46 // "MF"

	private var eventTap: CFMachPort?
	private var runLoopSource: CFRunLoopSource?
	private var swallowNextLeftMouseUp = false

	var triggerProvider: () -> TriggerModifier

	init(triggerProvider: @escaping () -> TriggerModifier) {
		self.triggerProvider = triggerProvider
	}

	var isRunning: Bool { eventTap != nil }

	func start() {
		guard eventTap == nil else { return }

		let mask = (1 << CGEventType.leftMouseDown.rawValue) |
			(1 << CGEventType.leftMouseUp.rawValue) |
			(1 << CGEventType.tapDisabledByTimeout.rawValue) |
			(1 << CGEventType.tapDisabledByUserInput.rawValue)

		let callback: CGEventTapCallBack = { proxy, type, event, userInfo in
			let manager = Unmanaged<EventTapManager>.fromOpaque(userInfo!).takeUnretainedValue()
			return manager.handleEvent(proxy: proxy, type: type, event: event)
		}

		let refcon = Unmanaged.passUnretained(self).toOpaque()
		guard let tap = CGEvent.tapCreate(
			tap: .cgSessionEventTap,
			place: .headInsertEventTap,
			options: .defaultTap,
			eventsOfInterest: CGEventMask(mask),
			callback: callback,
			userInfo: refcon
		) else {
			return
		}

		eventTap = tap
		runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
		if let runLoopSource {
			CFRunLoopAddSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
		}
		CGEvent.tapEnable(tap: tap, enable: true)
	}

	func stop() {
		guard let tap = eventTap else { return }
		CGEvent.tapEnable(tap: tap, enable: false)
		if let runLoopSource {
			CFRunLoopRemoveSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
		}
		self.runLoopSource = nil
		self.eventTap = nil
		swallowNextLeftMouseUp = false
	}

	private func handleEvent(proxy: CGEventTapProxy, type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
		if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
			if let tap = eventTap {
				CGEvent.tapEnable(tap: tap, enable: true)
			}
			return Unmanaged.passRetained(event)
		}

		let userData = event.getIntegerValueField(.eventSourceUserData)
		if userData == Self.syntheticUserData {
			return Unmanaged.passRetained(event)
		}

		switch type {
		case .leftMouseDown:
			let trigger = triggerProvider()
			let flags = event.flags

			if trigger.matches(flags) {
				swallowNextLeftMouseUp = true
				postMiddleClick(at: event.location)
				return nil
			}
			return Unmanaged.passRetained(event)

		case .leftMouseUp:
			if swallowNextLeftMouseUp {
				swallowNextLeftMouseUp = false
				return nil
			}
			return Unmanaged.passRetained(event)

		default:
			return Unmanaged.passRetained(event)
		}
	}

	private func postMiddleClick(at point: CGPoint) {
		guard let source = CGEventSource(stateID: .hidSystemState) else { return }
		source.userData = Self.syntheticUserData

		guard
			let down = CGEvent(
				mouseEventSource: source,
				mouseType: .otherMouseDown,
				mouseCursorPosition: point,
				mouseButton: .center
			),
			let up = CGEvent(
				mouseEventSource: source,
				mouseType: .otherMouseUp,
				mouseCursorPosition: point,
				mouseButton: .center
			)
		else {
			return
		}

		down.setIntegerValueField(.mouseEventButtonNumber, value: 2)
		up.setIntegerValueField(.mouseEventButtonNumber, value: 2)
		down.flags = []
		up.flags = []

		down.post(tap: .cghidEventTap)
		up.post(tap: .cghidEventTap)
	}
}
