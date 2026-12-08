import AppKit
import ApplicationServices
import Carbon.HIToolbox
import Foundation

enum MonitorStartResult: Equatable {
    case active
    case needsAccessibility
    case failed(String)
}

@MainActor
final class EventMonitor {
    private var globalFlagsMonitor: Any?
    private var globalKeyMonitor: Any?
    private var isTriggerHeld = false
    private var selectedSlot: Int?

    private let overlayController: OverlayController
    private let pasteService = PasteService()

    init(overlayController: OverlayController) {
        self.overlayController = overlayController
        overlayController.onSelectionChange = { [weak self] slot in
            self?.selectedSlot = slot
        }
    }

    func start() -> MonitorStartResult {
        stop()

        guard AXIsProcessTrusted() else {
            return .needsAccessibility
        }

        let binding = TriggerConfigurationStore.shared.binding

        if binding.isModifierHold {
            globalFlagsMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.flagsChanged]) { [weak self] event in
                Task { @MainActor in
                    self?.handleModifierFlagsChanged(event)
                }
            }
            guard globalFlagsMonitor != nil else {
                return .failed(
                    "Could not install global key monitor. Enable Accessibility for Quickly, then quit and reopen."
                )
            }
        } else {
            let mask: NSEvent.EventTypeMask = [.keyDown, .keyUp]
            globalKeyMonitor = NSEvent.addGlobalMonitorForEvents(matching: mask) { [weak self] event in
                Task { @MainActor in
                    self?.handleKeyEvent(event)
                }
            }
            guard globalKeyMonitor != nil else {
                return .failed(
                    "Could not install global key monitor. Enable Accessibility for Quickly, then quit and reopen."
                )
            }
        }

        return .active
    }

    func stop() {
        if let globalFlagsMonitor {
            NSEvent.removeMonitor(globalFlagsMonitor)
            self.globalFlagsMonitor = nil
        }
        if let globalKeyMonitor {
            NSEvent.removeMonitor(globalKeyMonitor)
            self.globalKeyMonitor = nil
        }
        isTriggerHeld = false
        selectedSlot = nil
        overlayController.dismiss()
    }

    private func arm() {
        guard !isTriggerHeld else { return }
        isTriggerHeld = true
        selectedSlot = nil
        overlayController.show(atScreenPoint: NSEvent.mouseLocation)
    }

    private func disarm() {
        guard isTriggerHeld else { return }
        isTriggerHeld = false
        let slot = selectedSlot
        overlayController.dismiss()
        if let slot, let text = SlotConfigurationStore.shared.pasteValue(forSlot: slot) {
            pasteService.paste(text: text)
        }
        selectedSlot = nil
    }

    private func handleModifierFlagsChanged(_ event: NSEvent) {
        let binding = TriggerConfigurationStore.shared.binding
        guard binding.isModifierHold, event.keyCode == binding.keyCode else { return }
        guard let flag = binding.heldModifierFlag() else { return }

        if event.modifierFlags.contains(flag) {
            arm()
        } else {
            disarm()
        }
    }

    private func handleKeyEvent(_ event: NSEvent) {
        let store = TriggerConfigurationStore.shared
        let binding = store.binding
        guard !binding.isModifierHold else { return }

        switch event.type {
        case .keyDown:
            guard event.keyCode == binding.keyCode, store.matchesModifiers(of: event) else { return }
            arm()
        case .keyUp:
            guard event.keyCode == binding.keyCode, isTriggerHeld else { return }
            disarm()
        default:
            break
        }
    }
}