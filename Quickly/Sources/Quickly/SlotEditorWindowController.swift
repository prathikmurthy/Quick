import AppKit
import SwiftUI

@MainActor
final class SlotEditorWindowController: NSObject, NSWindowDelegate {
    static let shared = SlotEditorWindowController()

    private static let windowSize = NSSize(width: 1000, height: 740)

    private var window: NSWindow?

    var isVisible: Bool {
        window?.isVisible == true
    }

    func show() {
        if window == nil {
            let hosting = NSHostingView(rootView: SlotEditorView())
            let frame = NSRect(origin: .zero, size: Self.windowSize)
            let window = NSWindow(
                contentRect: frame,
                styleMask: [.titled, .closable, .miniaturizable],
                backing: .buffered,
                defer: false
            )
            window.title = "Edit Links"
            window.contentView = hosting
            window.center()
            window.isReleasedWhenClosed = false
            window.delegate = self
            window.minSize = Self.windowSize
            window.maxSize = Self.windowSize
            window.setContentSize(Self.windowSize)
            self.window = window
        }

        window?.setContentSize(Self.windowSize)
        window?.minSize = Self.windowSize
        window?.maxSize = Self.windowSize

        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }

    func windowWillClose(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }
}