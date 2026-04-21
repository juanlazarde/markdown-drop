import AppKit
import UserNotifications

/// Central coordinator for the Markdown Drop agent process.
///
/// Responsibilities:
/// - Request notification permissions on launch
/// - Show the onboarding wizard on first run
/// - Provide a shared ConversionQueue accessible to both extensions via App Groups
class AppDelegate: NSObject, NSApplicationDelegate {

    // MARK: - Lifecycle

    func applicationDidFinishLaunching(_ notification: Notification) {
        requestNotificationPermission()

        if isFirstLaunch {
            showOnboarding()
        }
    }

    // MARK: - Notifications

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, error in
            if let error {
                print("[MarkdownDrop] Notification permission error: \(error)")
            }
        }
    }

    // MARK: - Onboarding

    private var onboardingWindow: NSWindow?

    private var isFirstLaunch: Bool {
        // UserDefaults key written after onboarding completes
        !UserDefaults.standard.bool(forKey: "onboardingCompleted")
    }

    func showOnboarding() {
        let view = OnboardingView {
            // Completion callback: mark onboarding done and close the window
            UserDefaults.standard.set(true, forKey: "onboardingCompleted")
            self.onboardingWindow?.close()
        }

        let controller = NSHostingController(rootView: view)
        let window = NSWindow(contentViewController: controller)
        window.title = "Welcome to Markdown Drop"
        window.setContentSize(NSSize(width: 540, height: 420))
        window.styleMask = [.titled, .closable]
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        onboardingWindow = window
    }
}
