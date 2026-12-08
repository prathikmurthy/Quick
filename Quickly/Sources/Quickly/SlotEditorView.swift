import QuicklyCore
import SwiftUI

struct SlotEditorView: View {
    @ObservedObject private var store = SlotConfigurationStore.shared
    @State private var selectedSlot = 0
    @StateObject private var previewModel = RadialMenuViewModel()

    var body: some View {
        HStack(alignment: .top, spacing: 36) {
            ringColumn
                .frame(width: 400)
            editorColumn
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(28)
        .frame(width: 944, height: 684)
        .onAppear {
            previewModel.appearanceProgress = 1
            syncPreviewSelection()
        }
        .onChange(of: selectedSlot) { _, _ in
            syncPreviewSelection()
        }
        .onChange(of: store.slots) { _, _ in
            syncPreviewSelection()
        }
    }

    private var ringColumn: some View {
        VStack(spacing: 14) {
            Text("Radial slots")
                .font(.title3.weight(.semibold))
            Text("Click a wedge to edit it")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            RadialMenuView(
                viewModel: previewModel,
                slots: store.radialSlots,
                centerCaption: "Pick a slot"
            )
            .scaleEffect(1.08)
            .frame(width: RadialGeometry.panelSize * 1.08, height: RadialGeometry.panelSize * 1.08)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0, coordinateSpace: .local)
                    .onEnded { value in
                        selectSlot(at: value.location)
                    }
            )
        }
    }

    private var editorColumn: some View {
        VStack(alignment: .leading, spacing: 20) {
            TriggerSettingsSection()

            Divider()

            Text("Slot \(selectedSlot + 1) of \(RadialLayout.slotCount)")
                .font(.title3.weight(.semibold))

            let record = store.slots[selectedSlot]

            VStack(alignment: .leading, spacing: 8) {
                Text("Title")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField("LinkedIn", text: store.bindingLabel(for: selectedSlot))
                    .textFieldStyle(.roundedBorder)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Text to paste")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField("https://… or plain text", text: store.bindingPasteValue(for: selectedSlot))
                    .textFieldStyle(.roundedBorder)
                    .font(.system(.body, design: .monospaced))
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Accent color")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                HStack(spacing: 12) {
                    ColorPicker("", selection: store.bindingAccentColor(for: selectedSlot), supportsOpacity: false)
                        .labelsHidden()
                        .frame(width: 44, height: 28)
                    Text(record.trimmedAccentHex.isEmpty ? "Default ring highlight" : "#\(record.trimmedAccentHex)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Button("Reset") {
                        store.updateSlotAccent(for: selectedSlot, hex: "")
                    }
                    .disabled(record.trimmedAccentHex.isEmpty)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Icon image URL")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField("Optional — PNG/JPG/ICO URL", text: store.bindingIconURL(for: selectedSlot))
                    .textFieldStyle(.roundedBorder)
                    .textContentType(.URL)
                    .font(.system(.body, design: .monospaced))
                HStack {
                    Button("Use site favicon") {
                        store.resetIconToSiteDefault(for: selectedSlot)
                    }
                    .disabled(record.trimmedIconURL.isEmpty)
                }
                Text("For links, leave empty to use the site favicon. Plain text uses a built-in icon unless you set one.")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }

            if record.isEmpty {
                Label("Empty slot — nothing to paste here", systemImage: "circle.dashed")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else if let snippet = SlotConfigurationStore.snippet(from: record) {
                HStack(spacing: 10) {
                    SiteIconView(snippet: snippet, diameter: 36, iconPadding: 5)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(snippet.label)
                            .font(.subheadline)
                        Text(snippet.pasteValue)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            }

            HStack {
                Button("Clear slot") {
                    store.clearSlot(selectedSlot)
                }
                .disabled(record.isEmpty && record.trimmedLabel.isEmpty && record.trimmedIconURL.isEmpty)
                Spacer()
            }

            Spacer()

            Text("Changes save automatically.")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
    }

    private func syncPreviewSelection() {
        previewModel.selectedSlot = selectedSlot
    }

    private func selectSlot(at point: CGPoint) {
        let scale: CGFloat = 1.08
        let size = RadialGeometry.panelSize
        let scaledSize = size * scale
        let origin = CGPoint(
            x: (scaledSize - size) / 2,
            y: (scaledSize - size) / 2
        )
        let pointer = CGPoint(
            x: (point.x - origin.x) / scale,
            y: (point.y - origin.y) / scale
        )
        let center = CGPoint(x: size / 2, y: size / 2)
        if let slot = RadialGeometry.slot(pointer: pointer, panelCenter: center, previous: nil) {
            selectedSlot = slot
        }
    }
}