import AppKit
import Foundation
import QuicklyCore

extension RadialGeometry {
    /// Keeps the full panel on the visible area of the screen containing `cursor` (menu bar / dock aware).
    static func clampedPanelFrame(centeringOn cursor: CGPoint, panelSize: CGFloat = panelSize) -> CGRect {
        let screen = NSScreen.screens.first { NSMouseInRect(cursor, $0.frame, false) } ?? NSScreen.main
        let visible = screen?.visibleFrame ?? NSScreen.main?.visibleFrame ?? .zero

        let origin = clampedPanelOrigin(
            cursor: cursor,
            panelSize: panelSize,
            visibleMinX: visible.minX,
            visibleMinY: visible.minY,
            visibleMaxX: visible.maxX,
            visibleMaxY: visible.maxY
        )

        return CGRect(
            origin: origin,
            size: CGSize(width: panelSize, height: panelSize)
        )
    }
}