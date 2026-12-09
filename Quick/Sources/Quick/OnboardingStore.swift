import Foundation

enum OnboardingStore {
    private static let completedKey = "quick.hasCompletedOnboarding"
    private static let legacyCompletedKey = "quickly.hasCompletedOnboarding"

    static var hasCompleted: Bool {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: completedKey) != nil {
            return defaults.bool(forKey: completedKey)
        }
        if defaults.bool(forKey: legacyCompletedKey) {
            defaults.set(true, forKey: completedKey)
            return true
        }
        return false
    }

    static func markCompleted() {
        UserDefaults.standard.set(true, forKey: completedKey)
    }

    static func resetForTesting() {
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: completedKey)
        defaults.removeObject(forKey: legacyCompletedKey)
    }
}