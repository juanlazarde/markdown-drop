import Foundation

/// Processes ConversionJobs serially on a dedicated background thread.
///
/// The queue is intentionally serial (not concurrent) to avoid overwhelming the
/// system on large batches while still keeping the main thread free.
///
/// Batch progress notifications are posted after every job completes so the
/// NotificationManager can surface partial-success states to the user.
final class ConversionQueue {

    // MARK: - Shared instance

    static let shared = ConversionQueue()

    // MARK: - Private state

    private let engine = ConversionEngine()
    private let queue = DispatchQueue(label: "com.markdowndrop.conversion", qos: .userInitiated)

    private init() {}

    // MARK: - Public interface

    /// Enqueue a batch of jobs and report aggregate results when all finish.
    ///
    /// - Parameters:
    ///   - jobs: One or more jobs to process.
    ///   - completion: Called on the main thread with a summary of the batch.
    func enqueue(_ jobs: [ConversionJob], completion: @escaping (BatchResult) -> Void) {
        queue.async {
            var successes: [URL] = []
            var failures: [(ConversionJob, Error)] = []

            for job in jobs {
                do {
                    let outputURL = try self.engine.convert(job)
                    successes.append(outputURL)
                } catch {
                    failures.append((job, error))
                }
            }

            let result = BatchResult(successes: successes, failures: failures)

            DispatchQueue.main.async {
                completion(result)
            }
        }
    }

    /// Convenience overload for a single-file conversion.
    func enqueue(_ job: ConversionJob, completion: @escaping (BatchResult) -> Void) {
        enqueue([job], completion: completion)
    }
}

// MARK: - BatchResult

/// Aggregated outcome of one or more conversion jobs.
struct BatchResult {
    let successes: [URL]
    let failures: [(ConversionJob, Error)]

    var totalCount: Int { successes.count + failures.count }
    var succeeded: Bool { failures.isEmpty }
    var partialSuccess: Bool { !successes.isEmpty && !failures.isEmpty }
    var totalFailure: Bool { successes.isEmpty && !failures.isEmpty }

    /// Errors suitable for writing to a log file (no file contents included).
    var logLines: [String] {
        failures.map { job, error in
            let source: String
            switch job.source {
            case .file(let url): source = url.lastPathComponent
            case .url(let url): source = url.absoluteString
            }
            return "[\(source)] \(error.localizedDescription)"
        }
    }
}
