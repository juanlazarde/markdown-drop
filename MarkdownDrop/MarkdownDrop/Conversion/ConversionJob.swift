import Foundation

/// The source of a single conversion request.
enum ConversionSource {
    /// A local file path selected by the user in Finder.
    case file(URL)
    /// A public URL shared from the browser (Safari, etc.).
    case url(URL)
}

/// The outcome of a completed conversion attempt.
enum ConversionResult {
    case success(outputURL: URL)
    case failure(Error)
}

/// A discrete unit of work: one source item → one Markdown file.
///
/// Jobs are value types created by the extensions and consumed by ConversionQueue.
/// Each job is independent; batch processing is just N jobs queued together.
struct ConversionJob: Identifiable {
    let id: UUID
    let source: ConversionSource

    /// Output directory for the generated Markdown file.
    ///
    /// - File conversions: same directory as the source file.
    /// - URL conversions: ~/Downloads.
    var outputDirectory: URL {
        switch source {
        case .file(let url):
            return url.deletingLastPathComponent()
        case .url:
            return FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask)[0]
        }
    }

    /// Preferred base name for the output file (without extension).
    ///
    /// - File: strips the source extension (e.g. "report.pdf" → "report").
    /// - URL: uses the last path component of the URL, falling back to "webpage".
    var preferredBaseName: String {
        switch source {
        case .file(let url):
            return url.deletingPathExtension().lastPathComponent
        case .url(let url):
            let last = url.lastPathComponent
            return last.isEmpty ? "webpage" : last
        }
    }

    init(source: ConversionSource) {
        self.id = UUID()
        self.source = source
    }
}
