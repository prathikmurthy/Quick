import AppKit
import Foundation

enum UpdateChecker {
    private static let releasesURL = URL(string: "https://api.github.com/repos/prathikmurthy/Quickly/releases/latest")!

    private struct ReleasePayload: Decodable {
        let tagName: String
        let htmlURL: String

        enum CodingKeys: String, CodingKey {
            case tagName = "tag_name"
            case htmlURL = "html_url"
        }
    }

    enum Outcome {
        case upToDate
        case updateAvailable(version: String, url: URL)
        case requestFailed(String)
    }

    static func fetchOutcome() async -> Outcome {
        do {
            var request = URLRequest(url: releasesURL)
            request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
            request.setValue("Quickly/\(AppVersion.short)", forHTTPHeaderField: "User-Agent")

            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                return .requestFailed("Unexpected response.")
            }
            guard (200 ... 299).contains(http.statusCode) else {
                return .requestFailed("GitHub returned status \(http.statusCode).")
            }

            let release = try JSONDecoder().decode(ReleasePayload.self, from: data)
            let latest = Semver.parse(release.tagName)
            let current = Semver.parse(AppVersion.short)

            guard let latest, let current else {
                return .requestFailed("Could not parse version numbers.")
            }

            if Semver.isOrdered(latest, lessThanOrEqualTo: current) {
                return .upToDate
            }
            guard let url = URL(string: release.htmlURL) else {
                return .requestFailed("Invalid release URL.")
            }
            return .updateAvailable(version: release.tagName, url: url)
        } catch {
            return .requestFailed(error.localizedDescription)
        }
    }

    @MainActor
    static func checkAndPresent() {
        Task {
            NSApp.activate(ignoringOtherApps: true)
            let outcome = await fetchOutcome()
            present(outcome)
        }
    }

    @MainActor
    private static func present(_ outcome: Outcome) {
        let alert = NSAlert()
        alert.alertStyle = .informational

        switch outcome {
        case .upToDate:
            alert.messageText = "You’re up to date"
            alert.informativeText = "Quickly \(AppVersion.display) is the latest release."
            alert.addButton(withTitle: "OK")
        case .updateAvailable(let version, let url):
            alert.messageText = "Update available"
            alert.informativeText = "Quickly \(AppVersion.short) → \(version). Open the release page to download?"
            alert.addButton(withTitle: "Download")
            alert.addButton(withTitle: "Later")
            let response = alert.runModal()
            if response == .alertFirstButtonReturn {
                NSWorkspace.shared.open(url)
            }
        case .requestFailed(let message):
            alert.alertStyle = .warning
            alert.messageText = "Couldn’t check for updates"
            alert.informativeText = message
            alert.addButton(withTitle: "OK")
        }

        if case .upToDate = outcome {
            alert.runModal()
        } else if case .requestFailed = outcome {
            alert.runModal()
        }
    }
}

private enum Semver {
    static func parse(_ raw: String) -> [Int]? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let core = trimmed.hasPrefix("v") ? String(trimmed.dropFirst()) : trimmed
        let parts = core.split(separator: ".", omittingEmptySubsequences: false)
        guard !parts.isEmpty else { return nil }
        var numbers: [Int] = []
        for part in parts {
            let digits = part.prefix(while: \.isNumber)
            guard let value = Int(digits) else { return nil }
            numbers.append(value)
        }
        return numbers
    }

    static func isOrdered(_ lhs: [Int], lessThanOrEqualTo rhs: [Int]) -> Bool {
        let count = max(lhs.count, rhs.count)
        for index in 0 ..< count {
            let left = index < lhs.count ? lhs[index] : 0
            let right = index < rhs.count ? rhs[index] : 0
            if left < right { return true }
            if left > right { return false }
        }
        return true
    }
}