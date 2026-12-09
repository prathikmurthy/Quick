import AppKit
import QuickCore

enum SlotEditorLayout {
    static let idealWindowContentSize = NSSize(width: 1240, height: 900)

    /// Updated when Edit Links opens so the window fits below the menu bar on the current screen.
    static var windowSize: NSSize = idealWindowContentSize

    static let contentPadding: CGFloat = 32
    static let ringColumnWidth: CGFloat = 520
    static let columnSpacing: CGFloat = 44
    /// Scales the radial preview in Edit Links without changing the live overlay size.
    static let ringPreviewScale: CGFloat = 1.28

    static var contentSize: CGSize {
        CGSize(
            width: windowSize.width - contentPadding * 2,
            height: windowSize.height - contentPadding * 2
        )
    }

    static var ringPreviewFrame: CGFloat {
        RadialGeometry.panelSize * ringPreviewScale
    }
}