import AppKit
import SwiftUI

@MainActor
final class OverlayController: NSObject {
    var onSelectionChange: ((Int?) -> Void)?

    private var panel: NSPanel?
    private var hostingView: NSHostingView<RadialMenuView>?
    private var viewModel = RadialMenuViewModel()
    private var mouseMonitor: Any?
    private var panelFrameInScreen: CGRect = .zero

    func show(atScreenPoint screenPoint: CGPoint) {
        dismiss()

        let size = RadialGeometry.panelSize
        viewModel = RadialMenuViewModel()
        viewModel.appearanceProgress = 0
        viewModel.selectedSlot = nil

        let origin = CGPoint(
            x: screenPoint.x - size / 2,
            y: screenPoint.y - size / 2
        )
        panelFrameInScreen = CGRect(origin: origin, size: CGSize(width: size, height: size))

        let content = RadialMenuView(
            viewModel: viewModel,
            slots: SlotConfigurationStore.shared.radialSlots
        )
        let hosting = NSHostingView(rootView: content)
        hosting.frame = CGRect(origin: .zero, size: CGSize(width: size, height: size))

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
    }

    private func updateSelectionFromMouse() {
        let mouse = NSEvent.mouseLocation
        updateSelection(at: mouse)
    }

    private func updateSelection(at screenPoint: CGPoint) {
        let size = RadialGeometry.panelSize
        let center = CGPoint(x: panelFrameInScreen.midX, y: panelFrameInScreen.midY)
        let pointerInPanel = CGPoint(
            x: size / 2 + (screenPoint.x - center.x),
            y: size / 2 - (screenPoint.y - center.y)
        )
        let panelCenter = CGPoint(x: size / 2, y: size / 2)
        let slot = RadialGeometry.slot(
            pointer: pointerInPanel,
            panelCenter: panelCenter,
            previous: viewModel.selectedSlot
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
}