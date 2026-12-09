import QuickCore
import SwiftUI

struct SlotEditorView: View {
    @ObservedObject private var store = SlotConfigurationStore.shared
    @State private var selectedSlot = 0
    @StateObject private var previewModel = RadialMenuViewModel()

    var body: some View {
        HStack(alignment: .top, spacing: SlotEditorLayout.columnSpacing) {
            ringColumn
                .frame(width: SlotEditorLayout.ringColumnWidth)
                .frame(maxHeight: .infinity)
            editorColumn
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .padding(SlotEditorLayout.contentPadding)
        .frame(width: SlotEditorLayout.contentSize.width, height: SlotEditorLayout.contentSize.height)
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
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            VStack(spacing: 18) {
                Text("Radial slots")
                    .font(.title2.weight(.semibold))
                Text("Click a wedge to edit it")
                    .font(.body)
                    .foregroundStyle(.secondary)

                RadialMenuView(
                    viewModel: previewModel,
                    slots: store.radialSlots,
                    centerCaption: "Pick a slot"
                )
                .scaleEffect(SlotEditorLayout.ringPreviewScale)
                .frame(
                    width: SlotEditorLayout.ringPreviewFrame,
                    height: SlotEditorLayout.ringPreviewFrame
                )
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0, coordinateSpace: .local)
                        .onEnded { value in
                            selectSlot(at: value.location)
                        }
                )
            }
            Spacer(minLength: 0)
        }
    }

    private var editorColumn: some View {
        VStack(alignment: .leading, spacing: 22) {
            TriggerSettingsSection()

            Divider()

            Text("Slot \(selectedSlot + 1) of \(RadialLayout.slotCount)")
                .font(.title2.weight(.semibold))

            let record = store.slots[selectedSlot]

            VStack(alignment: .leading, spacing: 10) {
                Text("Title")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                TextField("LinkedIn", text: store.bindingLabel(for: selectedSlot))
                    .textFieldStyle(.roundedBorder)
                    .controlSize(.large)
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("Text to paste")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                TextField("https://… or plain text", text: store.bindingPasteValue(for: selectedSlot))
                    .textFieldStyle(.roundedBorder)
                    .font(.system(.body, design: .monospaced))
                    .controlSize(.large)
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("Accent color")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                HStack(spacing: 12) {
                    ColorPicker("", selection: store.bindingAccentColor(for: selectedSlot), supportsOpacity: false)
                        .labelsHidden()
                        .frame(width: 52, height: 32)
                    Text(record.trimmedAccentHex.isEmpty ? "Default ring highlight" : "#\(record.trimmedAccentHex)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Button("Reset") {
                        store.updateSlotAccent(for: selectedSlot, hex: "")
                    }
                    .disabled(record.trimmedAccentHex.isEmpty)
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("Icon image URL")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                TextField("Optional — PNG/JPG/ICO URL", text: store.bindingIconURL(for: selectedSlot))
                    .textFieldStyle(.roundedBorder)
                    .textContentType(.URL)
                    .font(.system(.body, design: .monospaced))
                    .controlSize(.large)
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
                    SiteIconView(snippet: snippet, diameter: 44, iconPadding: 6)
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
        let scale = SlotEditorLayout.ringPreviewScale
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