import Cocoa
import FinderSync

/// FinderSync extension — adds "Convert to Markdown" to the Finder context menu.
///
/// When the user right-clicks one or more supported files, this extension:
///   1. Validates that at least one file has a supported extension.
///   2. Posts all selected files to ConversionQueue as individual jobs.
///   3. Reports results via NotificationManager when the batch completes.
///
/// The extension runs in its own process (sandboxed). It cannot directly call
/// ConversionQueue in the main app process; instead it launches the main app
/// passing job information through the shared App Group container.
///
/// NOTE: For v1 the extension shells into the main app via `NSWorkspace.open(_:options:configuration:)`.
/// A more robust XPC channel can replace this in v1.1 if needed.
class FinderSync: FIFinderSync {

    // MARK: - Supported file extensions

    /// Extensions for which the menu item will be shown.
    ///
    /// Matches the formats listed in the PRD §7.1. The list is intentionally
    /// conservative for v1; new formats can be added without breaking existing behaviour.
    private static let supportedExtensions: Set<String> = [
        "pdf", "docx", "xlsx", "pptx",
        "html", "htm",
        "csv", "txt",
        "jpg", "jpeg", "png", "gif", "tiff", "tif", "bmp", "webp",
        "epub",
    ]

    // MARK: - FIFinderSync lifecycle

    override init() {
        super.init()
        // Watch the entire file system so the menu item appears anywhere in Finder.
        // More restrictive scopes can be set if App Store review requires it.
        FIFinderSyncController.default().directoryURLs = [URL(fileURLWithPath: "/")]
    }

    // MARK: - Context menu

    override func menu(for menuKind: FIMenuKind) -> NSMenu? {
        guard menuKind == .contextualMenuForItems else { return nil }

        let selectedURLs = FIFinderSyncController.default().selectedItemURLs() ?? []
        let eligible = selectedURLs.filter { isSupportedFile($0) }
        guard !eligible.isEmpty else { return nil }

        let menu = NSMenu(title: "")
        let item = NSMenuItem(
            title: "Convert to Markdown",
            action: #selector(convertToMarkdown(_:)),
            keyEquivalent: ""
        )
        item.target = self
        // Attach eligible URLs as represented objects for retrieval in the action
        item.representedObject = eligible
        menu.addItem(item)
        return menu
    }

    @objc private func convertToMarkdown(_ sender: NSMenuItem) {
        guard let urls = sender.representedObject as? [URL], !urls.isEmpty else { return }

        // Encode URLs into the shared App Group container and wake the main app.
        // The main app picks up the pending jobs on its next activation.
        do {
            try PendingJobStore.enqueue(fileURLs: urls)
            wakeMainApp()
        } catch {
            // Surface the encoding error; the main app will handle per-job failures.
            print("[FinderExtension] Failed to enqueue jobs: \(error)")
        }
    }

    // MARK: - Helpers

    private func isSupportedFile(_ url: URL) -> Bool {
        let ext = url.pathExtension.lowercased()
        return Self.supportedExtensions.contains(ext)
    }

    /// Opens the main app so it wakes up and processes the queued jobs.
    private func wakeMainApp() {
        guard let appURL = NSWorkspace.shared.urlForApplication(
            withBundleIdentifier: "com.markdowndrop.app"
        ) else { return }

        NSWorkspace.shared.openApplication(
            at: appURL,
            configuration: NSWorkspace.OpenConfiguration()
        )
    }
}
