import AppKit
import SwiftUI

@MainActor
final class OnboardingWindowController: NSObject, NSWindowDelegate {
    static let shared = OnboardingWindowController()

    private var window: NSWindow?

    func showIfNeeded() {
        guard !OnboardingStore.hasCompleted else { return }
        show()
    }

    func show() {
        if window == nil {
            let root = OnboardingView { [weak self] in
                self?.window?.close()
            }
            let hosting = NSHostingView(rootView: root)
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 520, height: 420),
                styleMask: [.titled, .closable],
                backing: .buffered,
                defer: false
            )
            window.title = "Quickly Setup"
            window.contentView = hosting
            window.center()
            window.isReleasedWhenClosed = false
            window.delegate = self
            self.window = window
        }

        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }

    func windowWillClose(_ notification: Notification) {
        if !SlotEditorWindowController.shared.isVisible {
            NSApp.setActivationPolicy(.accessory)
        }
    }
}