import AppKit
import SwiftUI

@MainActor
final class SlotEditorWindowController: NSObject, NSWindowDelegate {
    static let shared = SlotEditorWindowController()

    private var window: NSWindow?

    func show() {
        if window == nil {
            let hosting = NSHostingView(rootView: SlotEditorView())
            let frame = NSRect(x: 0, y: 0, width: 800, height: 560)
            let window = NSWindow(
                contentRect: frame,
                styleMask: [.titled, .closable, .miniaturizable, .resizable],
                backing: .buffered,
                defer: false
            )
            window.title = "Edit Links"
            window.contentView = hosting
            window.center()
            window.isReleasedWhenClosed = false
            window.delegate = self
            window.minSize = NSSize(width: 720, height: 480)
            self.window = window
        }

        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }

    func windowWillClose(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }
}