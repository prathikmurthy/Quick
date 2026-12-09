import AppKit

enum WindowPlacement {
    static func screenForNewWindow() -> NSScreen {
        let mouse = NSEvent.mouseLocation
        if let screen = NSScreen.screens.first(where: { NSMouseInRect(mouse, $0.frame, false) }) {
            return screen
        }
        return NSScreen.main ?? NSScreen.screens[0]
    }

    /// Content size clamped so the full window frame (title bar included) fits in the screen’s visible area.
    static func contentSize(
        fitting ideal: NSSize,
        styleMask: NSWindow.StyleMask,
        on screen: NSScreen,
        margin: CGFloat = 10
    ) -> NSSize {
        let visible = screen.visibleFrame
        var content = ideal

        for _ in 0 ..< 8 {
            let frame = NSWindow.frameRect(
                forContentRect: NSRect(origin: .zero, size: content),
                styleMask: styleMask
            )
            let maxFrameW = visible.width - margin * 2
            let maxFrameH = visible.height - margin * 2
            if frame.width <= maxFrameW, frame.height <= maxFrameH {
                return content
            }
            let widthScale = maxFrameW / frame.width
            let heightScale = maxFrameH / frame.height
            let scale = min(widthScale, heightScale, 1)
            content = NSSize(
                width: floor(content.width * scale),
                height: floor(content.height * scale)
            )
        }
        return content
    }

    /// Centers on the visible frame (menu bar and Dock excluded) using the true window frame including title bar.
    static func placeWithinVisibleFrame(_ window: NSWindow, preferScreen: NSScreen? = nil) {
        let screen = preferScreen ?? window.screen ?? screenForNewWindow()
        let visible = screen.visibleFrame

        let content = window.contentLayoutRect.size
        var frame = NSWindow.frameRect(
            forContentRect: NSRect(origin: .zero, size: content),
            styleMask: window.styleMask
        )

        frame.origin.x = visible.origin.x + (visible.width - frame.width) / 2
        frame.origin.y = visible.origin.y + (visible.height - frame.height) / 2

        if frame.maxY > visible.maxY {
            frame.origin.y = visible.maxY - frame.height
        }
        if frame.minY < visible.minY {
            frame.origin.y = visible.minY
        }
        if frame.maxX > visible.maxX {
            frame.origin.x = visible.maxX - frame.width
        }
        if frame.minX < visible.minX {
            frame.origin.x = visible.minX
        }

        window.setFrame(frame, display: true)
    }
}