import AppKit
import Carbon.HIToolbox
import Foundation

enum TriggerValidator {
    static func warnings(for binding: TriggerBinding) -> [String] {
        var messages: [String] = []

        if binding.isModifierHold {
            if binding.keyCode == UInt16(kVK_Option) || binding.keyCode == UInt16(kVK_RightOption) {
                messages.append("Option is used for special characters in some apps when typing quickly.")
            }
        } else {
            let flags = NSEvent.ModifierFlags(rawValue: binding.modifierFlags)
            if flags.intersection(TriggerConfigurationStore.relevantModifiers).isEmpty {
                messages.append("A hold shortcut without modifiers can block normal typing for that key.")
            }
            if flags.contains(.command) {
                messages.append("Command shortcuts may conflict with menu shortcuts in the foreground app.")
            }
            if flags.contains(.control), binding.keyCode == UInt16(kVK_ANSI_C) {
                messages.append("⌃C is commonly used for copy in terminal apps.")
            }
        }

        return messages
    }
}