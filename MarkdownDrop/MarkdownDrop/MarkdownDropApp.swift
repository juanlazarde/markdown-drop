import SwiftUI

@main
struct MarkdownDropApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // No main window — the app lives in the menu bar and as a background agent.
        // The onboarding window is presented imperatively by AppDelegate on first launch.
        Settings {
            EmptyView()
        }
    }
}
