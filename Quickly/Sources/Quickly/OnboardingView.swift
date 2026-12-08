import SwiftUI

struct OnboardingView: View {
    @State private var step = 0

    var onFinish: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Welcome to Quickly")
                .font(.largeTitle.weight(.bold))

            Group {
                switch step {
                case 0:
                    stepAccessibility
                case 1:
                    stepTrigger
                default:
                    stepDone
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

            HStack {
                if step > 0 {
                    Button("Back") { step -= 1 }
                }
                Spacer()
                if step < 2 {
                    Button(step == 0 ? "Continue" : "Continue") {
                        step += 1
                    }
                    .keyboardShortcut(.defaultAction)
                } else {
                    Button("Get Started") {
                        OnboardingStore.markCompleted()
                        onFinish()
                    }
                    .keyboardShortcut(.defaultAction)
                }
            }
        }
        .padding(32)
        .frame(width: 520, height: 420)
    }

    private var stepAccessibility: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("1. Allow Accessibility")
                .font(.title2.weight(.semibold))
            Text("Quickly needs Accessibility to detect your hold shortcut and paste into the field you’re typing in.")
                .foregroundStyle(.secondary)
            Button("Open Accessibility Settings…") {
                AppDelegate.fixPermissions()
            }
            Text("Enable Quickly in the list, then quit and reopen the app if macOS doesn’t apply it immediately.")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
    }

    private var stepTrigger: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("2. Choose your trigger")
                .font(.title2.weight(.semibold))
            Text("Hold this shortcut anywhere to open the link ring.")
                .foregroundStyle(.secondary)
            TriggerSettingsSection()
        }
    }

    private var stepDone: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("3. You’re set")
                .font(.title2.weight(.semibold))
            Text("Hold your shortcut and aim at a wedge to paste. Customize slots anytime from the menu bar → Edit Links.")
                .foregroundStyle(.secondary)
            Button("Open Edit Links…") {
                SlotEditorWindowController.shared.show()
            }
        }
    }
}