import AppKit
import ApplicationServices
import SwiftUI

@main
struct QuicklyApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @ObservedObject private var appState = AppState.shared

    var body: some Scene {
        MenuBarExtra("Quickly", systemImage: appState.isMonitoring ? "point.3.connected.trianglepath.dotted" : "exclamationmark.triangle") {
            if !appState.isMonitoring {
                Text(appState.statusLine)
                    .foregroundStyle(.orange)
                Button("Open Accessibility Settings…") {
                    AppDelegate.fixPermissions()
                }
                Divider()
            }

            Button("Edit Links…") {
                SlotEditorWindowController.shared.show()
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
        eventMonitor?.stop()
    }

    @objc private func applicationDidBecomeActive() {
        reloadMonitorIfNeeded()
    }

    @MainActor
    func reloadMonitor() {
        AppState.shared.refreshTrustSnapshot()
        if eventMonitor == nil {
            eventMonitor = EventMonitor(overlayController: overlayController)
        }
        let result = eventMonitor?.start() ?? .failed("Could not start the keyboard monitor.")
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

    static func fixPermissions() {
        requestAccessibilityPrompt()
        openAccessibilitySettings()
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(400))
            shared?.reloadMonitor()
        }
    }

    static func requestAccessibilityPrompt() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }

    static func openAccessibilitySettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") else {
            return
        }
        NSWorkspace.shared.open(url)
    }
}