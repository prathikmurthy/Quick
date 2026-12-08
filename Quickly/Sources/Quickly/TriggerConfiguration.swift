import AppKit
import Carbon.HIToolbox
import Foundation

struct TriggerBinding: Codable, Equatable {
    var keyCode: UInt16
    var modifierFlags: UInt
    var isModifierHold: Bool

    static let defaultLeftOption = TriggerBinding(
        keyCode: UInt16(kVK_Option),
        modifierFlags: 0,
        isModifierHold: true
    )

    func heldModifierFlag() -> NSEvent.ModifierFlags? {
        switch keyCode {
        case UInt16(kVK_Option), UInt16(kVK_RightOption):
            return .option
        case UInt16(kVK_Command), UInt16(kVK_RightCommand):
            return .command
        case UInt16(kVK_Control), UInt16(kVK_RightControl):
            return .control
        case UInt16(kVK_Shift), UInt16(kVK_RightShift):
            return .shift
        case UInt16(kVK_CapsLock):
            return .capsLock
        case UInt16(kVK_Function):
            return .function
        default:
            return nil
        }
    }
}

extension Notification.Name {
    static let quicklyTriggerDidChange = Notification.Name("quicklyTriggerDidChange")
}

@MainActor
final class TriggerConfigurationStore: ObservableObject {
    static let shared = TriggerConfigurationStore()

    @Published private(set) var binding: TriggerBinding
    @Published private(set) var warnings: [String] = []

    private let fileURL: URL

    init() {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = support.appendingPathComponent("Quickly", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        fileURL = dir.appendingPathComponent("trigger.json")

        if let data = try? Data(contentsOf: fileURL),
           let decoded = try? JSONDecoder().decode(TriggerBinding.self, from: data) {
            binding = decoded
        } else {
            binding = .defaultLeftOption
            save()
        }
        refreshWarnings()
    }

    var readyHint: String {
        "Ready — hold \(Self.displayName(for: binding))"
    }

    func update(_ newBinding: TriggerBinding) {
        binding = newBinding
        refreshWarnings()
        save()
        NotificationCenter.default.post(name: .quicklyTriggerDidChange, object: nil)
    }

    func refreshWarnings() {
        warnings = TriggerValidator.warnings(for: binding)
    }

    func resetToDefault() {
        update(.defaultLeftOption)
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(binding) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }

    static func displayName(for binding: TriggerBinding) -> String {
        if binding.isModifierHold {
            return modifierKeyName(binding.keyCode)
        }
        let mods = modifierSymbols(NSEvent.ModifierFlags(rawValue: binding.modifierFlags))
        let key = keyName(binding.keyCode)
        if mods.isEmpty { return key }
        return mods + key
    }

    static func capture(from event: NSEvent) -> TriggerBinding {
        let keyCode = event.keyCode
        if isModifierKeyCode(keyCode) {
            return TriggerBinding(keyCode: keyCode, modifierFlags: 0, isModifierHold: true)
        }
        let flags = event.modifierFlags.intersection(Self.relevantModifiers).rawValue
        return TriggerBinding(keyCode: keyCode, modifierFlags: flags, isModifierHold: false)
    }

    static let relevantModifiers: NSEvent.ModifierFlags = [.command, .shift, .option, .control]

    func matchesModifiers(of event: NSEvent) -> Bool {
        let required = NSEvent.ModifierFlags(rawValue: binding.modifierFlags)
        let actual = event.modifierFlags.intersection(Self.relevantModifiers)
        return actual == required
    }

    static func isModifierKeyCode(_ code: UInt16) -> Bool {
        switch Int(code) {
        case kVK_Option, kVK_RightOption, kVK_Command, kVK_RightCommand,
             kVK_Control, kVK_RightControl, kVK_Shift, kVK_RightShift,
             kVK_CapsLock, kVK_Function:
            return true
        default:
            return false
        }
    }

    private static func modifierSymbols(_ flags: NSEvent.ModifierFlags) -> String {
        var s = ""
        if flags.contains(.control) { s += "⌃" }
        if flags.contains(.option) { s += "⌥" }
        if flags.contains(.shift) { s += "⇧" }
        if flags.contains(.command) { s += "⌘" }
        return s
    }

    private static func modifierKeyName(_ code: UInt16) -> String {
        switch Int(code) {
        case kVK_Option: return "Left ⌥"
        case kVK_RightOption: return "Right ⌥"
        case kVK_Command: return "Left ⌘"
        case kVK_RightCommand: return "Right ⌘"
        case kVK_Control: return "Left ⌃"
        case kVK_RightControl: return "Right ⌃"
        case kVK_Shift: return "Left ⇧"
        case kVK_RightShift: return "Right ⇧"
        case kVK_Function: return "Fn"
        case kVK_CapsLock: return "Caps Lock"
        default: return "Key \(code)"
        }
    }

    private static func keyName(_ code: UInt16) -> String {
        switch Int(code) {
        case kVK_ANSI_A: return "A"
        case kVK_ANSI_B: return "B"
        case kVK_ANSI_C: return "C"
        case kVK_ANSI_D: return "D"
        case kVK_ANSI_E: return "E"
        case kVK_ANSI_F: return "F"
        case kVK_ANSI_G: return "G"
        case kVK_ANSI_H: return "H"
        case kVK_ANSI_I: return "I"
        case kVK_ANSI_J: return "J"
        case kVK_ANSI_K: return "K"
        case kVK_ANSI_L: return "L"
        case kVK_ANSI_M: return "M"
        case kVK_ANSI_N: return "N"
        case kVK_ANSI_O: return "O"
        case kVK_ANSI_P: return "P"
        case kVK_ANSI_Q: return "Q"
        case kVK_ANSI_R: return "R"
        case kVK_ANSI_S: return "S"
        case kVK_ANSI_T: return "T"
        case kVK_ANSI_U: return "U"
        case kVK_ANSI_V: return "V"
        case kVK_ANSI_W: return "W"
        case kVK_ANSI_X: return "X"
        case kVK_ANSI_Y: return "Y"
        case kVK_ANSI_Z: return "Z"
        case kVK_Space: return "Space"
        case kVK_Tab: return "Tab"
        case kVK_Return: return "Return"
        case kVK_Escape: return "Esc"
        default: return "Key \(code)"
        }
    }
}