import SwiftUI

struct SlotEditorView: View {
    @ObservedObject private var store = SlotConfigurationStore.shared
    @State private var selectedSlot = 0
    @StateObject private var previewModel = RadialMenuViewModel()

    var body: some View {
        HStack(alignment: .top, spacing: 28) {
            ringColumn
            editorColumn
        }
        .padding(24)
        .frame(minWidth: 760, minHeight: 560)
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
        VStack(spacing: 12) {
            Text("Radial slots")
                .font(.headline)
            Text("Click a wedge to edit it")
                .font(.caption)
                .foregroundStyle(.secondary)

            RadialMenuView(
                viewModel: previewModel,
                slots: store.radialSlots,
                centerCaption: "Pick a slot"
            )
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
        VStack(alignment: .leading, spacing: 16) {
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
                Text("URL to paste")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField("https://…", text: store.bindingURL(for: selectedSlot))
                    .textFieldStyle(.roundedBorder)
                    .textContentType(.URL)
                    .font(.system(.body, design: .monospaced))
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
                Text("Leave empty to use the favicon from the paste URL’s domain.")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }

            if record.isEmpty && record.trimmedLabel.isEmpty {
                Label("Empty slot — nothing to paste here", systemImage: "circle.dashed")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else if let snippet = SlotConfigurationStore.snippet(from: record) {
                HStack(spacing: 10) {
                    SiteIconView(snippet: snippet, diameter: 36, iconPadding: 5)
                    Text(snippet.label)
                        .font(.subheadline)
                }
            } else if !record.trimmedLabel.isEmpty {
                Label("Add a URL to enable paste for “\(record.trimmedLabel)”", systemImage: "exclamationmark.circle")
                    .font(.caption)
                    .foregroundStyle(.orange)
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
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func syncPreviewSelection() {
        previewModel.selectedSlot = selectedSlot
    }

    private func selectSlot(at point: CGPoint) {
        let size = RadialGeometry.panelSize
        let center = CGPoint(x: size / 2, y: size / 2)
        if let slot = RadialGeometry.slot(pointer: point, panelCenter: center, previous: nil) {
            selectedSlot = slot
        }
    }
}