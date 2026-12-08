import ApplicationServices
import Foundation

@MainActor
final class AppState: ObservableObject {
    static let shared = AppState()

    @Published var statusLine = "Starting…"
    @Published var bundlePath: String = Bundle.main.bundlePath
    @Published var executablePath: String = ""
    @Published var bundleIdentifier: String = ""
    @Published var accessibilityTrusted = false
    @Published var isMonitoring = false

    func refreshTrustSnapshot() {
        accessibilityTrusted = AXIsProcessTrusted()
        bundlePath = Bundle.main.bundleURL.path
        bundleIdentifier = Bundle.main.bundleIdentifier ?? "(none)"
        executablePath = Bundle.main.executableURL?.path ?? ProcessInfo.processInfo.arguments.first ?? "?"
    }

    func update(monitorResult: MonitorStartResult) {
        refreshTrustSnapshot()
        switch monitorResult {
        case .active:
            isMonitoring = true
            statusLine = "Ready — hold Left ⌥"
        case .needsAccessibility:
            isMonitoring = false
            if accessibilityTrusted {
                statusLine = "macOS reports access OK but monitor failed — try Reload"
            } else {
                statusLine = "Not trusted yet — remove old Quickly entries, add this .app, quit & reopen"
            }
        case .failed(let reason):
            isMonitoring = false
            statusLine = reason
        }
    }
}