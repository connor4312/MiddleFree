import Foundation
import ApplicationServices

enum TriggerModifier: String, CaseIterable, Identifiable {
	case command
	case option
	case control
	case shift
	case fn

	var id: String { rawValue }

	var displayName: String {
		switch self {
		case .command: return "⌘ Command + Click"
		case .option: return "⌥ Option + Click"
		case .control: return "⌃ Control + Click"
		case .shift: return "⇧ Shift + Click"
		case .fn: return "Fn + Click"
		}
	}

	var requiredFlags: CGEventFlags {
		switch self {
		case .command: return [.maskCommand]
		case .option: return [.maskAlternate]
		case .control: return [.maskControl]
		case .shift: return [.maskShift]
		case .fn: return [.maskSecondaryFn]
		}
	}

	func matches(_ flags: CGEventFlags) -> Bool {
		flags.contains(requiredFlags)
	}
}
