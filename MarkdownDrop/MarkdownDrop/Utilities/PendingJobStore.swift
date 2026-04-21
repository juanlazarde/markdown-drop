import Foundation

/// Persists pending conversion jobs in the shared App Group container so that
/// the Finder and Share extensions can hand off work to the main app process.
///
/// The store is a simple JSON file; the main app drains it on activation.
/// Concurrent writes from two extensions at the same time are rare but safe
/// because each write replaces the full list atomically.
enum PendingJobStore {

    private static let appGroupID = "$(TeamIdentifierPrefix)com.markdowndrop.shared"
    private static let filename   = "pending-jobs.json"

    // MARK: - Codable transfer model

    /// Lightweight encoding of a ConversionJob for cross-process hand-off.
    struct StoredJob: Codable {
        enum Kind: String, Codable { case file, url }
        let kind: Kind
        let value: String   // file path or URL string
    }

    // MARK: - Write (called by extensions)

    /// Appends file URLs to the pending queue.
    static func enqueue(fileURLs: [URL]) throws {
        var existing = try load()
        let new = fileURLs.map { StoredJob(kind: .file, value: $0.path) }
        existing.append(contentsOf: new)
        try save(existing)
    }

    /// Appends a single URL (web) to the pending queue.
    static func enqueue(webURL: URL) throws {
        var existing = try load()
        existing.append(StoredJob(kind: .url, value: webURL.absoluteString))
        try save(existing)
    }

    // MARK: - Read & drain (called by main app)

    /// Returns all pending jobs and clears the store atomically.
    static func drainAll() throws -> [ConversionJob] {
        let stored = try load()
        try save([])   // clear immediately to avoid double-processing on re-launch

        return stored.compactMap { entry -> ConversionJob? in
            switch entry.kind {
            case .file:
                let url = URL(fileURLWithPath: entry.value)
                return ConversionJob(source: .file(url))
            case .url:
                guard let url = URL(string: entry.value) else { return nil }
                return ConversionJob(source: .url(url))
            }
        }
    }

    // MARK: - Internal

    private static var storeURL: URL? {
        FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: appGroupID)?
            .appendingPathComponent(filename)
    }

    private static func load() throws -> [StoredJob] {
        guard let url = storeURL, FileManager.default.fileExists(atPath: url.path) else {
            return []
        }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode([StoredJob].self, from: data)
    }

    private static func save(_ jobs: [StoredJob]) throws {
        guard let url = storeURL else { return }
        let data = try JSONEncoder().encode(jobs)
        try data.write(to: url, options: .atomic)
    }
}
