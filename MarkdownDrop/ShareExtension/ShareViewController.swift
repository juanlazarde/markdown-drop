import AppKit
import UniformTypeIdentifiers

/// Share extension entry point — accepts a single public URL from Safari or any app
/// that exposes the system Share sheet, then hands it off to the main app for conversion.
///
/// The extension itself does not run markitdown. It:
///   1. Extracts the URL from the NSExtensionItem.
///   2. Writes it to the shared PendingJobStore.
///   3. Wakes the main app.
///   4. Calls extensionContext.completeRequest so the share sheet dismisses promptly.
///
/// All error handling is silent from the user's perspective here — failures will appear
/// as notifications from the main app once it tries to convert the URL.
class ShareViewController: NSViewController {

    // MARK: - Lifecycle

    override func loadView() {
        // Minimal view — the share sheet dismisses immediately after we enqueue the job.
        self.view = NSView(frame: NSRect(x: 0, y: 0, width: 0, height: 0))
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        processSharedItems()
    }

    // MARK: - Processing

    private func processSharedItems() {
        guard let items = extensionContext?.inputItems as? [NSExtensionItem] else {
            cancel()
            return
        }

        // Walk all attachments looking for a URL
        for item in items {
            for attachment in (item.attachments ?? []) {
                if attachment.hasItemConformingToTypeIdentifier(UTType.url.identifier) {
                    attachment.loadItem(forTypeIdentifier: UTType.url.identifier) { [weak self] data, error in
                        guard let self else { return }

                        if let url = data as? URL {
                            self.enqueue(url)
                        } else {
                            self.cancel()
                        }
                    }
                    return
                }
            }
        }

        cancel()
    }

    private func enqueue(_ url: URL) {
        do {
            try PendingJobStore.enqueue(webURL: url)
            wakeMainApp()
        } catch {
            print("[ShareExtension] Failed to enqueue URL: \(error)")
        }

        extensionContext?.completeRequest(returningItems: nil)
    }

    private func cancel() {
        extensionContext?.cancelRequest(
            withError: NSError(
                domain: NSCocoaErrorDomain,
                code: NSUserCancelledError
            )
        )
    }

    // MARK: - Wake main app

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
