import AppKit
import ApplicationServices
import SwiftUI

@main
struct QuicklyApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @ObservedObject private var appState = AppState.shared

    var body: some Scene {
        MenuBarExtra("Quickly", systemImage: appState.isMonitoring ? "point.3.connected.trianglepath.dotted" : "exclamationmark.triangle") {
            Text(appState.statusLine)
                .foregroundStyle(appState.isMonitoring ? Color.secondary : Color.orange)
            Text("Accessibility: \(appState.accessibilityTrusted ? "trusted" : "not trusted")")
                .font(.caption)
                .foregroundStyle(appState.accessibilityTrusted ? Color.green : Color.orange)
            Text(appState.bundleIdentifier)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(appState.bundlePath)
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .textSelection(.enabled)
            Button("Edit Links…") {
                SlotEditorWindowController.shared.show()
            }
            Divider()
            Button("Test ring at cursor (3s)") {
                Task { @MainActor in
                    AppDelegate.shared?.showTestRing()
                }
            }
            Button("Request Accessibility prompt again") {
                AppDelegate.requestAccessibilityPrompt()
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(500))
                    AppDelegate.shared?.reloadMonitor()
                }
            }
            Button("Reload permissions & monitor") {
                Task { @MainActor in
                    AppDelegate.shared?.reloadMonitor()
                }
            }
            Button("Open Accessibility Settings…") {
                AppDelegate.openAccessibilitySettings()
            }
            Button("Open Input Monitoring Settings…") {
                AppDelegate.openInputMonitoringSettings()
            }
            Divider()
            Button("Quit Quickly") {
                NSApp.terminate(nil)
            }
            .keyboardShortcut("q")
        }
        .menuBarExtraStyle(.menu)
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    static weak var shared: AppDelegate?

    private let overlayController = OverlayController()
    private var eventMonitor: EventMonitor?
    private var permissionPollTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        AppDelegate.shared = self
        NSApp.setActivationPolicy(.accessory)
        requestAccessibilityIfNeeded()
        Task { @MainActor in
            AppState.shared.refreshTrustSnapshot()
            reloadMonitor()
            await SiteIconCache.shared.prefetch(urls: SlotConfigurationStore.shared.iconURLs)
        }

        permissionPollTimer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.reloadMonitorIfNeeded()
            }
        }

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(applicationDidBecomeActive),
            name: NSApplication.didBecomeActiveNotification,
            object: nil
        )
    }

    func applicationWillTerminate(_ notification: Notification) {
        permissionPollTimer?.invalidate()
        Task { @MainActor in
            eventMonitor?.stop()
        }
    }

    @objc private func applicationDidBecomeActive() {
        Task { @MainActor in
            reloadMonitorIfNeeded()
        }
    }

    @MainActor
    func showTestRing() {
        overlayController.show(atScreenPoint: NSEvent.mouseLocation)
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
            self?.overlayController.dismiss()
        }
    }

    @MainActor
    func reloadMonitor() {
        AppState.shared.refreshTrustSnapshot()
        if eventMonitor == nil {
            eventMonitor = EventMonitor(overlayController: overlayController)
        }
        let result = eventMonitor?.start() ?? .failed("Monitor failed to initialize.")
        AppState.shared.update(monitorResult: result)
    }

    @MainActor
    private func reloadMonitorIfNeeded() {
        AppState.shared.refreshTrustSnapshot()
        let trusted = AppState.shared.accessibilityTrusted
        let monitoring = AppState.shared.isMonitoring
        if trusted && !monitoring {
            reloadMonitor()
        } else if !trusted && monitoring {
            eventMonitor?.stop()
            AppState.shared.update(monitorResult: .needsAccessibility)
        }
    }

    private func requestAccessibilityIfNeeded() {
        Self.requestAccessibilityPrompt()
    }

    static func requestAccessibilityPrompt() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }

    static func openAccessibilitySettings() {
        openPrivacyPane("Privacy_Accessibility")
    }

    static func openInputMonitoringSettings() {
        openPrivacyPane("Privacy_ListenEvent")
    }

    private static func openPrivacyPane(_ anchor: String) {
        let urlString = "x-apple.systempreferences:com.apple.preference.security?\(anchor)"
        guard let url = URL(string: urlString) else { return }
        NSWorkspace.shared.open(url)
    }
}