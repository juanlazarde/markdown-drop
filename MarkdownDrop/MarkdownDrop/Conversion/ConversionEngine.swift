import Foundation

/// Errors surfaced by the conversion engine.
enum ConversionError: LocalizedError {
    case markitdownNotFound
    case conversionFailed(exitCode: Int32, stderr: String)
    case emptyOutput

    var errorDescription: String? {
        switch self {
        case .markitdownNotFound:
            return "The markitdown runtime could not be found in the app bundle."
        case .conversionFailed(let code, let stderr):
            return "markitdown exited with code \(code): \(stderr)"
        case .emptyOutput:
            return "Conversion produced no output."
        }
    }
}

/// Thin wrapper around the bundled `markitdown` CLI.
///
/// The binary is expected at:
///   <App.app>/Contents/Resources/markitdown/markitdown
///
/// Each call is synchronous and blocking — callers must dispatch to a background queue.
struct ConversionEngine {

    // MARK: - Public interface

    /// Convert a single job and return the path of the written Markdown file.
    func convert(_ job: ConversionJob) throws -> URL {
        let markitdown = try locateRuntime()
        let raw = try run(markitdown, arguments: inputArguments(for: job))

        guard !raw.isEmpty else { throw ConversionError.emptyOutput }

        let outputURL = FileNaming.nonCollidingURL(
            directory: job.outputDirectory,
            baseName: job.preferredBaseName,
            extension: "md"
        )

        try raw.write(to: outputURL, atomically: true, encoding: .utf8)
        return outputURL
    }

    // MARK: - Private helpers

    /// Returns the URL of the bundled markitdown executable.
    private func locateRuntime() throws -> URL {
        guard
            let resourcesURL = Bundle.main.resourceURL
        else { throw ConversionError.markitdownNotFound }

        let binary = resourcesURL
            .appendingPathComponent("markitdown")
            .appendingPathComponent("markitdown")

        guard FileManager.default.isExecutableFile(atPath: binary.path) else {
            throw ConversionError.markitdownNotFound
        }

        return binary
    }

    /// Builds the CLI argument list for a given job.
    private func inputArguments(for job: ConversionJob) -> [String] {
        switch job.source {
        case .file(let url):
            return [url.path]
        case .url(let url):
            return [url.absoluteString]
        }
    }

    /// Runs `executable` with `arguments`, captures stdout, and throws on non-zero exit.
    private func run(_ executable: URL, arguments: [String]) throws -> String {
        let process = Process()
        process.executableURL = executable
        process.arguments = arguments

        let stdoutPipe = Pipe()
        let stderrPipe = Pipe()
        process.standardOutput = stdoutPipe
        process.standardError = stderrPipe

        try process.run()
        process.waitUntilExit()

        let stdout = String(data: stdoutPipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
        let stderr = String(data: stderrPipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""

        guard process.terminationStatus == 0 else {
            throw ConversionError.conversionFailed(exitCode: process.terminationStatus, stderr: stderr)
        }

        return stdout
    }
}
