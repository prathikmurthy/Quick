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
        let screen = WindowPlacement.screenForNewWindow()
        let styleMask: NSWindow.StyleMask = [.titled, .closable]
        let contentSize = WindowPlacement.contentSize(
            fitting: NSSize(width: 520, height: 420),
            styleMask: styleMask,
            on: screen
        )

        if window == nil {
            let root = OnboardingView { [weak self] in
                self?.window?.close()
            }
            let hosting = NSHostingView(rootView: root)
            let window = NSWindow(
                contentRect: NSRect(origin: .zero, size: contentSize),
                styleMask: styleMask,
                backing: .buffered,
                defer: false
            )
            window.title = "Quick Setup"
            window.contentView = hosting
            window.isReleasedWhenClosed = false
            window.delegate = self
            self.window = window
        }

        window?.setContentSize(contentSize)

        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)

        if let window {
            WindowPlacement.placeWithinVisibleFrame(window, preferScreen: screen)
            Task { @MainActor in
                WindowPlacement.placeWithinVisibleFrame(window)
            }
        }
    }

    func windowWillClose(_ notification: Notification) {
        if !SlotEditorWindowController.shared.isVisible {
            NSApp.setActivationPolicy(.accessory)
        }
    }
}