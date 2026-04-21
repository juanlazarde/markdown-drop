import Foundation
import UserNotifications

/// Posts macOS user notifications for conversion outcomes.
///
/// Notification copy follows the PRD exactly:
///   - Single success  → "report.md created"
///   - Batch success   → "5 files converted to Markdown"
///   - Partial success → "3 of 5 files converted. 2 failed. Click to view details."
///   - Total failure   → "Conversion failed. Click to view details."
enum NotificationManager {

    // MARK: - Public interface

    /// Post the appropriate notification for a completed batch and write an error log if needed.
    static func notify(result: BatchResult, sourceURLs: [URL]) {
        let (title, body) = content(for: result)

        post(title: title, body: body)

        // Write error log for any failures
        if !result.failures.isEmpty {
            FileNaming.writeErrorLog(lines: result.logLines, sourceURLs: sourceURLs)
        }
    }

    // MARK: - Private helpers

    private static func content(for result: BatchResult) -> (title: String, body: String?) {
        switch (result.successes.count, result.failures.count) {

        case (1, 0):
            // Single success: name the file
            let name = result.successes[0].lastPathComponent
            return ("Markdown Drop", "\(name) created")

        case (let s, 0) where s > 1:
            // All succeeded in a batch
            return ("Markdown Drop", "\(s) files converted to Markdown")

        case (let s, let f) where s > 0 && f > 0:
            // Partial success
            return ("Markdown Drop", "\(s) of \(s + f) files converted. \(f) failed. Click to view details.")

        default:
            // Total failure
            return ("Markdown Drop", "Conversion failed. Click to view details.")
        }
    }

    private static func post(title: String, body: String?) {
        let content = UNMutableNotificationContent()
        content.title = title
        if let body { content.body = body }
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil   // deliver immediately
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error {
                print("[MarkdownDrop] Notification error: \(error)")
            }
        }
    }
}
