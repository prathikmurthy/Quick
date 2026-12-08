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
        .frame(minWidth: 760, minHeight: 520)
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
                Text("Label")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField("LinkedIn", text: store.bindingLabel(for: selectedSlot))
                    .textFieldStyle(.roundedBorder)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("URL")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField("https://…", text: store.bindingURL(for: selectedSlot))
                    .textFieldStyle(.roundedBorder)
                    .textContentType(.URL)
                    .font(.system(.body, design: .monospaced))
            }

            if record.isEmpty {
                Label("Empty slot — nothing to paste here", systemImage: "circle.dashed")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else if let snippet = SlotConfigurationStore.snippet(from: record) {
                HStack(spacing: 10) {
                    SiteIconView(snippet: snippet, diameter: 32, iconPadding: 5)
                    Text(snippet.label)
                        .font(.subheadline)
                }
            }

            HStack {
                Button("Clear slot") {
                    store.clearSlot(selectedSlot)
                }
                .disabled(record.isEmpty)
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