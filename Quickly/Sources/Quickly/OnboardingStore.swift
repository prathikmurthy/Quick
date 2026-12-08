import Foundation

enum OnboardingStore {
    private static let completedKey = "quickly.hasCompletedOnboarding"

    static var hasCompleted: Bool {
        UserDefaults.standard.bool(forKey: completedKey)
    }

    static func markCompleted() {
        UserDefaults.standard.set(true, forKey: completedKey)
    }

    static func resetForTesting() {
        UserDefaults.standard.removeObject(forKey: completedKey)
    }
}