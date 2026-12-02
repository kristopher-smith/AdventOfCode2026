import Foundation

public struct LoadedInput: Sendable {
    public let text: String
    public let url: URL
    public let isSample: Bool

    public init(text: String, url: URL, isSample: Bool) {
        self.text = text
        self.url = url
        self.isSample = isSample
    }
}

public enum Inputs {
    /// Find the package root.
    ///
    /// Order: `AOC_ROOT`, the source file's directory, the current directory,
    /// then the running executable. The source-file walk keeps tests and
    /// `swift run` working regardless of where the process was launched.
    public static func repoRoot(startingAt file: String = #filePath) -> URL {
        if let override = ProcessInfo.processInfo.environment["AOC_ROOT"], !override.isEmpty {
            return URL(fileURLWithPath: override, isDirectory: true).standardizedFileURL
        }

        let fileManager = FileManager.default
        var starts: [URL] = [
            URL(fileURLWithPath: file).deletingLastPathComponent(),
            URL(fileURLWithPath: fileManager.currentDirectoryPath, isDirectory: true),
        ]

        if let executable = Bundle.main.executableURL {
            starts.append(executable.deletingLastPathComponent())
        }

        for start in starts {
            var directory = start.standardizedFileURL
            while true {
                if fileManager.fileExists(
                    atPath: directory.appendingPathComponent("Package.swift").path
                ) {
                    return directory
                }

                let parent = directory.deletingLastPathComponent()
                if parent.path == directory.path {
                    break
                }
                directory = parent
            }
        }

        return URL(fileURLWithPath: fileManager.currentDirectoryPath, isDirectory: true)
            .standardizedFileURL
    }

    public static func sampleURL(day: Int, root: URL? = nil) -> URL {
        let root = root ?? repoRoot()
        return root
            .appendingPathComponent("Inputs", isDirectory: true)
            .appendingPathComponent(fileName(day: day, sample: true))
    }

    public static func inputURL(day: Int, root: URL? = nil) -> URL {
        let root = root ?? repoRoot()
        return root
            .appendingPathComponent("Inputs", isDirectory: true)
            .appendingPathComponent(fileName(day: day, sample: false))
    }

    /// Load a day's input.
    ///
    /// With `sample: false`, a missing or empty real input falls back to the
    /// sample file and the result is marked `isSample`. A missing sample is an
    /// error. With `sample: true`, only the sample is considered.
    public static func load(day: Int, sample: Bool, root: URL? = nil) throws -> LoadedInput {
        let root = root ?? repoRoot()
        let fileManager = FileManager.default

        if sample {
            let url = sampleURL(day: day, root: root)
            guard fileManager.fileExists(atPath: url.path) else {
                throw AoCError.missingInput(day: day, sample: true)
            }
            return try read(url, isSample: true)
        }

        let input = inputURL(day: day, root: root)
        if isNonEmptyFile(input) {
            return try read(input, isSample: false)
        }

        let sampleInput = sampleURL(day: day, root: root)
        guard fileManager.fileExists(atPath: sampleInput.path) else {
            throw AoCError.missingInput(day: day, sample: false)
        }
        return try read(sampleInput, isSample: true)
    }

    private static func read(_ url: URL, isSample: Bool) throws -> LoadedInput {
        let text = try String(contentsOf: url, encoding: .utf8)
        return LoadedInput(text: text, url: url, isSample: isSample)
    }

    private static func isNonEmptyFile(_ url: URL) -> Bool {
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: url.path),
              let size = attributes[.size] as? NSNumber
        else {
            return false
        }
        return size.intValue > 0
    }

    private static func fileName(day: Int, sample: Bool) -> String {
        let suffix = sample ? ".sample.txt" : ".txt"
        return String(format: "day%02d%@", day, suffix)
    }
}
