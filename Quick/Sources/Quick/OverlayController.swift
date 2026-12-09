import AppKit
import QuickCore
import SwiftUI

@MainActor
final class OverlayController: NSObject {
    var onSelectionChange: ((Int?) -> Void)?

    private var panel: NSPanel?
    private var hostingView: NSHostingView<RadialMenuView>?
    private var viewModel = RadialMenuViewModel()
    private var mouseMonitor: Any?
    private var panelFrameInScreen: CGRect = .zero
    /// Panel coordinates where the pointer was when the overlay opened.
    private var gestureAnchorInPanel: CGPoint?

    func show(atScreenPoint screenPoint: CGPoint) {
        dismiss()

        let size = RadialGeometry.panelSize
        viewModel = RadialMenuViewModel()
        viewModel.appearanceProgress = 0
        viewModel.selectedSlot = nil

        panelFrameInScreen = RadialGeometry.clampedPanelFrame(centeringOn: screenPoint, panelSize: size)

        let content = RadialMenuView(
            viewModel: viewModel,
            slots: SlotConfigurationStore.shared.radialSlots
        )
        let hosting = NSHostingView(rootView: content)
        hosting.frame = CGRect(origin: .zero, size: CGSize(width: size, height: size))
        hosting.wantsLayer = true
        hosting.layer?.backgroundColor = NSColor.clear.cgColor
        hosting.layer?.isOpaque = false

        let panel = NSPanel(
            contentRect: panelFrameInScreen,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        panel.ignoresMouseEvents = true
        panel.contentView = hosting

        self.panel = panel
        self.hostingView = hosting

        panel.orderFrontRegardless()
        gestureAnchorInPanel = pointerInPanelCoordinates(fromScreen: screenPoint)
            ?? CGPoint(x: size / 2, y: size / 2)
        updateSelection(at: screenPoint)

        viewModel.appearanceProgress = 1

        mouseMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.mouseMoved]) { [weak self] _ in
            self?.updateSelectionFromMouse()
        }
    }

    func dismiss() {
        if let mouseMonitor {
            NSEvent.removeMonitor(mouseMonitor)
            self.mouseMonitor = nil
        }
        viewModel.appearanceProgress = 0
        panel?.orderOut(nil)
        panel = nil
        hostingView = nil
        gestureAnchorInPanel = nil
    }

    private func updateSelectionFromMouse() {
        let mouse = NSEvent.mouseLocation
        updateSelection(at: mouse)
    }

    private func updateSelection(at screenPoint: CGPoint) {
        let size = RadialGeometry.panelSize
        let pointerInPanel = pointerInPanelCoordinates(fromScreen: screenPoint) ?? {
            let center = CGPoint(x: panelFrameInScreen.midX, y: panelFrameInScreen.midY)
            return CGPoint(
                x: size / 2 + (screenPoint.x - center.x),
                y: size / 2 - (screenPoint.y - center.y)
            )
        }()
        let panelCenter = CGPoint(x: size / 2, y: size / 2)
        let anchor = gestureAnchorInPanel ?? panelCenter
        let slot = RadialGeometry.slot(
            pointer: pointerInPanel,
            panelCenter: panelCenter,
            previous: viewModel.selectedSlot,
            gestureAnchor: anchor
        )
        if slot != viewModel.selectedSlot {
            if slot != nil {
                NSHapticFeedbackManager.defaultPerformer.perform(
                    .alignment,
                    performanceTime: .now
                )
            }
            viewModel.selectedSlot = slot
            onSelectionChange?(slot)
        }
    }

    /// SwiftUI panel space (origin top-leading), via AppKit conversion when the overlay is on screen.
    private func pointerInPanelCoordinates(fromScreen screenPoint: CGPoint) -> CGPoint? {
        guard let panel, let contentView = panel.contentView else { return nil }
        let windowPoint = panel.convertPoint(fromScreen: screenPoint)
        let local = contentView.convert(windowPoint, from: nil)
        return CGPoint(x: local.x, y: local.y)
    }
}