import AppKit
import SwiftUI

@MainActor
final class SlotEditorWindowController: NSObject, NSWindowDelegate {
    static let shared = SlotEditorWindowController()

    private var window: NSWindow?
    private var hostingView: NSHostingView<SlotEditorView>?

    private static let styleMask: NSWindow.StyleMask = [.titled, .closable, .miniaturizable]

    var isVisible: Bool {
        window?.isVisible == true
    }

    func show() {
        let screen = WindowPlacement.screenForNewWindow()
        let contentSize = WindowPlacement.contentSize(
            fitting: SlotEditorLayout.idealWindowContentSize,
            styleMask: Self.styleMask,
            on: screen
        )
        SlotEditorLayout.windowSize = contentSize

        if window == nil {
            let hosting = NSHostingView(rootView: SlotEditorView())
            hosting.autoresizingMask = [.width, .height]
            let window = NSWindow(
                contentRect: NSRect(origin: .zero, size: contentSize),
                styleMask: Self.styleMask,
                backing: .buffered,
                defer: false
            )
            window.title = "Edit Links"
            window.contentView = hosting
            window.isReleasedWhenClosed = false
            window.delegate = self
            self.hostingView = hosting
            self.window = window
        }

        hostingView?.rootView = SlotEditorView()

        guard let window else { return }

        window.minSize = contentSize
        window.maxSize = contentSize
        window.setContentSize(contentSize)

        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)

        WindowPlacement.placeWithinVisibleFrame(window, preferScreen: screen)
        Task { @MainActor in
            WindowPlacement.placeWithinVisibleFrame(window)
        }
    }

    func windowWillClose(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }
}