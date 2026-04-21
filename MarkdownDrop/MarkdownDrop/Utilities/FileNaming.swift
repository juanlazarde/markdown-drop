import Foundation

/// Helpers for generating output file paths that never collide with existing files.
enum FileNaming {

    /// Returns a URL that does not exist on disk.
    ///
    /// If `<directory>/<baseName>.<ext>` is free it is returned as-is.
    /// Otherwise tries `<baseName>-1.<ext>`, `<baseName>-2.<ext>`, … until a free slot is found.
    ///
    /// Example:
    ///   - "report" → "report.md"
    ///   - "report" (exists) → "report-1.md"
    ///   - "report", "report-1" (both exist) → "report-2.md"
    static func nonCollidingURL(directory: URL, baseName: String, extension ext: String) -> URL {
        let fm = FileManager.default

        // Candidate without a numeric suffix
        let base = directory.appendingPathComponent(baseName).appendingPathExtension(ext)
        if !fm.fileExists(atPath: base.path) {
            return base
        }

        // Increment suffix until we find a free slot
        var counter = 1
        while true {
            let candidate = directory
                .appendingPathComponent("\(baseName)-\(counter)")
                .appendingPathExtension(ext)
            if !fm.fileExists(atPath: candidate.path) {
                return candidate
            }
            counter += 1
        }
    }

    /// Writes an error log beside the converted files, or to ~/Downloads/Markdown Drop Logs/.
    ///
    /// - Parameters:
    ///   - lines: One log entry per failed job.
    ///   - sourceURLs: All source file URLs from the batch (used to determine log location).
    static func writeErrorLog(lines: [String], sourceURLs: [URL]) {
        guard !lines.isEmpty else { return }

        let logDirectory: URL
        let fm = FileManager.default

        // If all sources share a single parent directory, log there; otherwise use Downloads
        let parents = Set(sourceURLs.map { $0.deletingLastPathComponent().standardizedFileURL })
        if parents.count == 1, let sharedParent = parents.first {
            logDirectory = sharedParent
        } else {
            let downloads = fm.urls(for: .downloadsDirectory, in: .userDomainMask)[0]
            logDirectory = downloads.appendingPathComponent("Markdown Drop Logs")
        }

        do {
            try fm.createDirectory(at: logDirectory, withIntermediateDirectories: true)
            let logURL = nonCollidingURL(directory: logDirectory, baseName: "markdowndrop-errors", extension: "log")
            let content = lines.joined(separator: "\n") + "\n"
            try content.write(to: logURL, atomically: true, encoding: .utf8)
        } catch {
            print("[MarkdownDrop] Could not write error log: \(error)")
        }
    }
}
