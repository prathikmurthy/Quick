import ApplicationServices
import Foundation

@MainActor
final class AppState: ObservableObject {
    static let shared = AppState()

    @Published var statusLine = "Starting…"
    @Published var accessibilityTrusted = false
    @Published var isMonitoring = false

    func refreshTrustSnapshot() {
        accessibilityTrusted = AXIsProcessTrusted()
    }

    func update(monitorResult: MonitorStartResult) {
        refreshTrustSnapshot()
        switch monitorResult {
        case .active:
            isMonitoring = true
            refreshReadyHint()
        case .needsAccessibility:
            isMonitoring = false
            statusLine = accessibilityTrusted
                ? "Could not start — quit Quickly, reopen, and try again."
                : "Turn on Accessibility for Quickly to use the radial menu."
        case .failed(let reason):
            isMonitoring = false
            if TriggerConfigurationStore.shared.warnings.isEmpty {
                statusLine = reason
            } else {
                statusLine = "\(reason) \(TriggerConfigurationStore.shared.warnings.first ?? "")"
            }
        }
    }

    func refreshReadyHint() {
        if isMonitoring {
            statusLine = TriggerConfigurationStore.shared.readyHint
        }
    }
}