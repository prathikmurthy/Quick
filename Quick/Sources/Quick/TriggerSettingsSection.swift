import AppKit
import SwiftUI

struct TriggerSettingsSection: View {
    @ObservedObject private var triggerStore = TriggerConfigurationStore.shared
    @State private var isRecording = false
    @State private var localMonitor: Any?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Trigger")
                .font(.headline)

            Text("Hold this shortcut to open the radial menu.")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                Text(TriggerConfigurationStore.displayName(for: triggerStore.binding))
                    .font(.system(.body, design: .monospaced))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.primary.opacity(0.06))
                    .clipShape(RoundedRectangle(cornerRadius: 6))

                Button(isRecording ? "Cancel" : "Change…") {
                    if isRecording {
                        stopRecording()
                    } else {
                        startRecording()
                    }
                }
                .frame(width: 92, alignment: .leading)

                Button("Reset") {
                    triggerStore.resetToDefault()
                }
                .disabled(triggerStore.binding == .defaultLeftOption)
            }

            if isRecording {
                Text(recordingHint)
                    .font(.caption)
                    .foregroundStyle(.orange)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if !triggerStore.warnings.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(triggerStore.warnings, id: \.self) { warning in
                        Label(warning, systemImage: "exclamationmark.triangle.fill")
                            .font(.caption)
                            .foregroundStyle(.orange)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 2)
            }
        }
        .onDisappear {
            stopRecording()
        }
    }

    private var recordingHint: String {
        if isRecording {
            return "Press the key or combo you want to hold, or click Cancel."
        }
        return "Press the key or combo you want to hold (e.g. Left ⌥, ⌘⇧K)."
    }

    private func startRecording() {
        stopRecording()
        isRecording = true
        NSApp.activate(ignoringOtherApps: true)

        localMonitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .flagsChanged]) { event in
            guard isRecording else { return event }

            if event.type == .flagsChanged,
               TriggerConfigurationStore.isModifierKeyCode(event.keyCode),
               let captured = Self.capturedModifierPress(from: event) {
                applyCaptured(captured)
                return nil
            }

            if event.type == .keyDown {
                let captured = TriggerConfigurationStore.capture(from: event)
                applyCaptured(captured)
                return nil
            }

            return event
        }
    }

    private func applyCaptured(_ binding: TriggerBinding) {
        triggerStore.update(binding)
        stopRecording()
    }

    private func stopRecording() {
        isRecording = false
        if let localMonitor {
            NSEvent.removeMonitor(localMonitor)
            self.localMonitor = nil
        }
    }

    private static func capturedModifierPress(from event: NSEvent) -> TriggerBinding? {
        let binding = TriggerBinding(keyCode: event.keyCode, modifierFlags: 0, isModifierHold: true)
        guard let flag = binding.heldModifierFlag(), event.modifierFlags.contains(flag) else { return nil }
        return binding
    }
}