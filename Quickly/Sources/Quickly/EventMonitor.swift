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
    private var isLeftOptionHeld = false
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

        // Global monitors require Accessibility; Input Monitoring can also block on newer macOS.

        globalFlagsMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.flagsChanged]) { [weak self] event in
            Task { @MainActor in
                self?.handleModifierEvent(keyCode: event.keyCode, optionDown: event.modifierFlags.contains(.option))
            }
        }

        guard globalFlagsMonitor != nil else {
            return .failed(
                "Could not install global key monitor. Enable Accessibility for this app, then quit and reopen."
            )
        }

        return .active
    }

    func stop() {
        if let globalFlagsMonitor {
            NSEvent.removeMonitor(globalFlagsMonitor)
            self.globalFlagsMonitor = nil
        }
        isLeftOptionHeld = false
        selectedSlot = nil
        overlayController.dismiss()
    }

    private func handleModifierEvent(keyCode: UInt16, optionDown: Bool) {
        guard keyCode == UInt16(kVK_Option) else { return }

        if optionDown && !isLeftOptionHeld {
            isLeftOptionHeld = true
            selectedSlot = nil
            let loc = NSEvent.mouseLocation
            overlayController.show(atScreenPoint: loc)
        } else if !optionDown && isLeftOptionHeld {
            isLeftOptionHeld = false
            let slot = selectedSlot
            overlayController.dismiss()
            if let slot, let text = SlotConfigurationStore.shared.pasteValue(forSlot: slot) {
                pasteService.paste(text: text)
            }
            selectedSlot = nil
        }
    }
}