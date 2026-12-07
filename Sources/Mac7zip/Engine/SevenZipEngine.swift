import Foundation

typealias ProgressHandler = (OperationProgress) -> Void

struct ExtractOptions {
    /// Archive-internal paths to extract. `nil` means "everything".
    var items: [String]?
    var destination: URL
    var password: String?
    var overwrite: OverwriteMode = .overwrite
    var pathMode: ExtractPathMode = .fullPaths
    /// "Eliminate duplication of root folder" (`-spe`).
    var eliminateRoot: Bool = false
}

enum SevenZipError: Error, LocalizedError {
    case passwordRequired
    case wrongPassword
    case cancelled
    case notAnArchive(String)
    case failed(code: Int32, message: String)

    var errorDescription: String? {
        switch self {
        case .passwordRequired:
            return L("This archive is encrypted. A password is required.")
        case .wrongPassword:
            return L("Wrong password, or the archive is corrupted.")
        case .cancelled:
            return L("Operation cancelled.")
        case .notAnArchive(let message):
            return message.isEmpty
                ? L("Cannot open the archive. The file may not be an archive or the format is unsupported.")
                : message
        case .failed(let code, let message):
            let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? LF("7-Zip returned an error (code %d).", code) : trimmed
        }
    }
}

/// Thin wrapper around the bundled `7zz` console tool. All heavy lifting
/// (parsing formats, codecs, encryption) is done by the official 7-Zip engine
/// so behaviour matches the Windows build.
final class SevenZipEngine {
    let executable: URL

    init(executable: URL) {
        self.executable = executable
    }

    static func detect() throws -> SevenZipEngine {
        SevenZipEngine(executable: try EngineLocator.requireEngine())
    }

    static var isAvailable: Bool { EngineLocator.engineURL != nil }

    // MARK: - Version

    func version() async -> String? {
        guard let output = try? await ProcessRunner.run(executable: executable, arguments: []) else {
            return nil
        }
        return output.stdout
            .split(separator: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .first { $0.hasPrefix("7-Zip") }
    }

    // MARK: - Listing

    func list(archive: URL, password: String?) async throws -> ArchiveInfo {
        var arguments = ["l", "-slt", "-sccUTF-8", "-bd"]
        if let password, !password.isEmpty { arguments.append("-p" + password) }
        arguments.append(archive.path)

        let output = try await runChecked(arguments, passwordProvided: password != nil)
        if output.exitCode != 0 {
            try throwForExit(output, passwordProvided: password != nil)
        }
        return ArchiveListingParser.parse(output.stdout, url: archive)
    }

    // MARK: - Extract

    func extract(
        archive: URL,
        options: ExtractOptions,
        totalHint: Int?,
        progress: ProgressHandler?
    ) async throws {
        var arguments = ["x", "-y", "-sccUTF-8", "-bb1", "-bsp0", options.overwrite.switchValue]
        if let pathMode = options.pathMode.switchValue { arguments.append(pathMode) }
        arguments.append(contentsOf: options.extraArguments)
        arguments.append("-o" + options.destination.path)
        if let password = options.password, !password.isEmpty { arguments.append("-p" + password) }
        arguments.append(archive.path)
        if let items = options.items { arguments.append(contentsOf: items) }

        let counter = ProgressCounter(title: L("Extracting…"), total: totalHint ?? 0)
        let output = try await ProcessRunner.run(
            executable: executable,
            arguments: arguments,
            onStdoutLine: { line in Self.report(line, counter: counter, progress: progress) }
        )
        if Task.isCancelled { throw SevenZipError.cancelled }
        if output.exitCode != 0 {
            // 7-Zip refuses to recreate a symbolic link whose target passes
            // through another symbolic link ("Dangerous link via another
            // link"). Real macOS app bundles contain such links (for example
            // Sparkle.framework), so recreate the skipped ones ourselves.
            if Self.onlyDangerousLinkErrors(output),
               await repairSkippedSymlinks(archive: archive, options: options) {
                return
            }
            try throwForExit(output, passwordProvided: options.password?.isEmpty == false)
        }
    }

    /// True when every error 7-Zip reported is its "dangerous link" refusal,
    /// i.e. the archive extracted except for a few symbolic links.
    private static func onlyDangerousLinkErrors(_ output: ProcessOutput) -> Bool {
        let errors = output.combined
            .split(separator: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { $0.hasPrefix("ERROR") }
        return !errors.isEmpty && errors.allSatisfy { $0.contains("Dangerous link") }
    }

    /// Recreates the symbolic links that 7-Zip skipped, refusing any link that
    /// would point outside the destination. Returns true when nothing is left
    /// missing, so the extraction can be treated as successful.
    private func repairSkippedSymlinks(
        archive: URL,
        options: ExtractOptions
    ) async -> Bool {
        // Only full-path extraction maps archive paths directly to the disk.
        guard options.pathMode == .fullPaths else { return false }

        var listArguments = ["l", "-slt", "-sccUTF-8", "-bd"]
        if let password = options.password, !password.isEmpty { listArguments.append("-p" + password) }
        listArguments.append(archive.path)
        guard let listing = try? await ProcessRunner.run(executable: executable, arguments: listArguments),
              listing.exitCode == 0 else { return false }

        let destination = options.destination.standardizedFileURL
        let links = Self.symlinkEntries(in: listing.stdout).filter { path in
            guard let items = options.items else { return true }
            return items.contains { path == $0 || path.hasPrefix($0 + "/") }
        }
        guard !links.isEmpty else { return false }

        var pending = 0
        var repaired = 0
        for path in links.sorted(by: { $0.count < $1.count }) {
            let linkURL = destination.appendingPathComponent(path).standardizedFileURL
            guard linkURL.path.hasPrefix(destination.path + "/") else { return false }
            // Already a symbolic link (possibly broken): nothing to do.
            if (try? FileManager.default.destinationOfSymbolicLink(atPath: linkURL.path)) != nil {
                continue
            }
            var isDirectory: ObjCBool = false
            if FileManager.default.fileExists(atPath: linkURL.path, isDirectory: &isDirectory) {
                // 7-Zip leaves an empty placeholder where it refused to create
                // the link. Anything with content is not ours to touch.
                if isDirectory.boolValue {
                    let contents = try? FileManager.default.contentsOfDirectory(atPath: linkURL.path)
                    guard contents?.isEmpty == true else { return false }
                } else {
                    let attributes = try? FileManager.default.attributesOfItem(atPath: linkURL.path)
                    let size = (attributes?[.size] as? NSNumber)?.intValue ?? -1
                    guard size == 0 else { return false }
                }
                do {
                    try FileManager.default.removeItem(at: linkURL)
                } catch {
                    return false
                }
            }

            pending += 1
            guard let target = await symlinkTarget(in: archive, path: path, password: options.password),
                  Self.isSafeSymlink(target: target, linkURL: linkURL, destination: destination) else {
                return false
            }
            do {
                try FileManager.default.createSymbolicLink(
                    atPath: linkURL.path,
                    withDestinationPath: target
                )
                repaired += 1
            } catch {
                return false
            }
        }
        return repaired == pending
    }

    /// Reads the target of a symbolic link entry (`x -so` prints its content).
    private func symlinkTarget(in archive: URL, path: String, password: String?) async -> String? {
        var arguments = ["x", "-so", "-y", "-bd", "-sccUTF-8"]
        if let password, !password.isEmpty { arguments.append("-p" + password) }
        arguments.append(archive.path)
        arguments.append(path)
        guard let output = try? await ProcessRunner.run(executable: executable, arguments: arguments),
              output.exitCode == 0 else { return nil }
        let target = output.stdout.trimmingCharacters(in: .whitespacesAndNewlines)
        return target.isEmpty ? nil : target
    }

    /// Archive-internal paths of the symbolic links in a `-slt` listing.
    private static func symlinkEntries(in listing: String) -> [String] {
        var paths: [String] = []
        var currentPath: String?
        var isLink = false

        func flush() {
            if isLink, let currentPath, !currentPath.isEmpty { paths.append(currentPath) }
            currentPath = nil
            isLink = false
        }

        for raw in listing.split(separator: "\n", omittingEmptySubsequences: false) {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.isEmpty {
                flush()
            } else if line.hasPrefix("Path = ") {
                currentPath = String(line.dropFirst("Path = ".count))
            } else if line.hasPrefix("Attributes = ") {
                let attributes = line.dropFirst("Attributes = ".count).trimmingCharacters(in: .whitespaces)
                isLink = attributes.hasPrefix("l")
            }
        }
        flush()
        return paths
    }

    /// A link is safe when its relative target stays inside the destination,
    /// both lexically and after following links that already exist.
    private static func isSafeSymlink(target: String, linkURL: URL, destination: URL) -> Bool {
        guard !target.isEmpty, !target.hasPrefix("/") else { return false }
        let resolved = URL(
            fileURLWithPath: target,
            relativeTo: linkURL.deletingLastPathComponent()
        ).standardizedFileURL
        let root = destination.standardizedFileURL
        guard resolved.path == root.path || resolved.path.hasPrefix(root.path + "/") else {
            return false
        }
        let realRoot = root.resolvingSymlinksInPath().standardizedFileURL
        let real = resolved.resolvingSymlinksInPath().standardizedFileURL
        return real.path == realRoot.path || real.path.hasPrefix(realRoot.path + "/")
    }

    // MARK: - Create / add

    func create(
        archive: URL,
        sources: [URL],
        options: CreateOptions,
        totalHint: Int?,
        progress: ProgressHandler?
    ) async throws {
        guard !sources.isEmpty else { return }

        let workingDirectory = Self.commonParent(of: sources) ?? sources[0].deletingLastPathComponent()
        let relativeSources = sources.map { Self.relativePath(of: $0, from: workingDirectory) }

        var arguments = ["a", "-y", "-sccUTF-8", "-bb1", "-bsp0", options.format.typeSwitch, options.level.switchValue]
        arguments.append(contentsOf: options.extraArguments)

        if let password = options.password, !password.isEmpty {
            arguments.append("-p" + password)
            if options.encryptFileNames && options.format.supportsEncryptNames {
                arguments.append("-mhe=on")
            }
        }
        if let volume = options.volumeSize?.trimmingCharacters(in: .whitespaces), !volume.isEmpty,
           options.format.supportsMultiVolume {
            arguments.append("-v" + volume)
        }

        arguments.append(archive.path)
        arguments.append(contentsOf: relativeSources)

        let counter = ProgressCounter(title: L("Compressing…"), total: totalHint ?? 0)
        let output = try await ProcessRunner.run(
            executable: executable,
            arguments: arguments,
            currentDirectory: workingDirectory,
            onStdoutLine: { line in Self.report(line, counter: counter, progress: progress, prefixes: ["+", "-"]) }
        )
        if Task.isCancelled { throw SevenZipError.cancelled }
        if output.exitCode != 0 {
            try throwForExit(output, passwordProvided: options.password?.isEmpty == false)
        }
    }

    // MARK: - Test

    @discardableResult
    func test(
        archive: URL,
        password: String?,
        totalHint: Int?,
        progress: ProgressHandler?
    ) async throws -> TestResult {
        var arguments = ["t", "-y", "-sccUTF-8", "-bb1", "-bsp0"]
        if let password, !password.isEmpty { arguments.append("-p" + password) }
        arguments.append(archive.path)

        let counter = ProgressCounter(title: L("Testing…"), total: totalHint ?? 0)
        let output = try await ProcessRunner.run(
            executable: executable,
            arguments: arguments,
            onStdoutLine: { line in Self.report(line, counter: counter, progress: progress) }
        )
        if Task.isCancelled { throw SevenZipError.cancelled }

        let combined = output.combined
        let ok = output.exitCode == 0 && combined.contains("Everything is Ok")
        if !ok {
            try throwForExit(output, passwordProvided: password?.isEmpty == false)
        }
        let summary = Self.summary(from: combined)
        return TestResult(
            ok: ok,
            message: ok ? "Everything is Ok" : Self.tailError(from: combined),
            files: summary.files,
            size: summary.size
        )
    }

    // MARK: - Delete entries

    func delete(archive: URL, items: [String], password: String?) async throws {
        guard !items.isEmpty else { return }
        var arguments = ["d", "-y", "-sccUTF-8", "-bb1", "-bso0"]
        if let password, !password.isEmpty { arguments.append("-p" + password) }
        arguments.append(archive.path)
        arguments.append(contentsOf: items)

        let output = try await runChecked(arguments, passwordProvided: password?.isEmpty == false)
        if output.exitCode != 0 {
            try throwForExit(output, passwordProvided: password?.isEmpty == false)
        }
    }

    // MARK: - Rename inside archive

    /// Renames one or more items inside the archive. 7-Zip's `rn` command takes
    /// a single old/new pair per invocation, so pairs are applied in turn.
    func rename(archive: URL, pairs: [(from: String, to: String)], password: String?) async throws {
        for pair in pairs where pair.from != pair.to {
            var arguments = ["rn", "-y", "-sccUTF-8", "-bso0", "-bsp0"]
            if let password, !password.isEmpty { arguments.append("-p" + password) }
            arguments.append(archive.path)
            arguments.append(pair.from)
            arguments.append(pair.to)
            let output = try await runChecked(arguments, passwordProvided: password?.isEmpty == false)
            if output.exitCode != 0 {
                try throwForExit(output, passwordProvided: password?.isEmpty == false)
            }
        }
    }

    // MARK: - Add items to an existing archive

    /// Adds items (paths relative to `workingDirectory`) to an existing archive
    /// without changing its format or settings. Used for Create Folder/File and
    /// for dropping files into an open archive.
    func addItems(
        archive: URL,
        relativeItems: [String],
        workingDirectory: URL,
        password: String?
    ) async throws {
        guard !relativeItems.isEmpty else { return }
        var arguments = ["a", "-y", "-sccUTF-8", "-bso0", "-bsp0"]
        if let password, !password.isEmpty { arguments.append("-p" + password) }
        arguments.append(archive.path)
        arguments.append(contentsOf: relativeItems)

        let output = try await ProcessRunner.run(
            executable: executable,
            arguments: arguments,
            currentDirectory: workingDirectory
        )
        if Task.isCancelled { throw SevenZipError.cancelled }
        if output.exitCode != 0 {
            try throwForExit(output, passwordProvided: password?.isEmpty == false)
        }
    }

    // MARK: - Checksum

    /// Computes a checksum of a file on disk using 7-Zip's `h` command.
    func checksum(of url: URL, algorithm: String) async throws -> String {
        let arguments = ["h", "-scrc" + algorithm, "-bsp0", url.path]
        let output = try await runChecked(arguments, passwordProvided: true)
        if output.exitCode != 0 {
            try throwForExit(output, passwordProvided: true)
        }
        for raw in output.stdout.split(separator: "\n") {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.lowercased().hasPrefix(algorithm.lowercased() + " for data:") {
                guard let colon = line.lastIndex(of: ":") else { continue }
                return String(line[line.index(after: colon)...]).trimmingCharacters(in: .whitespaces)
            }
        }
        return ""
    }

    // MARK: - Helpers

    @discardableResult
    private func runChecked(_ arguments: [String], passwordProvided: Bool) async throws -> ProcessOutput {
        let output = try await ProcessRunner.run(executable: executable, arguments: arguments)
        if Task.isCancelled { throw SevenZipError.cancelled }
        try detectPasswordProblem(output, passwordProvided: passwordProvided)
        return output
    }

    private static func report(
        _ rawLine: String,
        counter: ProgressCounter,
        progress: ProgressHandler?,
        prefixes: [String] = ["-"]
    ) {
        let line = rawLine.trimmingCharacters(in: .whitespaces)
        for prefix in prefixes where line.hasPrefix(prefix + " ") {
            let name = String(line.dropFirst(prefix.count + 1))
            let processed = counter.increment()
            progress?(OperationProgress(
                title: counter.title,
                detail: name,
                processed: processed,
                total: counter.total
            ))
            return
        }
    }

    private func detectPasswordProblem(_ output: ProcessOutput, passwordProvided: Bool) throws {
        let lower = output.combined.lowercased()
        if lower.contains("wrong password") {
            throw SevenZipError.wrongPassword
        }
        if lower.contains("enter password") || lower.contains("password is required") {
            throw SevenZipError.passwordRequired
        }
        if output.exitCode == 255 && !passwordProvided {
            throw SevenZipError.passwordRequired
        }
    }

    private func throwForExit(_ output: ProcessOutput, passwordProvided: Bool) throws {
        try detectPasswordProblem(output, passwordProvided: passwordProvided)
        if output.exitCode == 0 { return }
        let message = Self.firstErrorLine(from: output.combined) ?? ""
        if output.exitCode == 2 {
            throw SevenZipError.notAnArchive(message)
        }
        throw SevenZipError.failed(code: output.exitCode, message: message)
    }

    private static func firstErrorLine(from text: String) -> String? {
        text.split(separator: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .first { $0.hasPrefix("ERROR") || $0.hasPrefix("Can't open") || $0.hasPrefix("Cannot open") }
    }

    private static func tailError(from text: String) -> String {
        firstErrorLine(from: text) ?? L("The archive has problems.")
    }

    private static func summary(from text: String) -> (files: Int, size: UInt64) {
        var files = 0
        var size: UInt64 = 0
        for raw in text.split(separator: "\n") {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.hasPrefix("Files:") {
                files = Int(line.dropFirst("Files:".count).trimmingCharacters(in: .whitespaces)) ?? files
            } else if line.hasPrefix("Size:") {
                let value = line.dropFirst("Size:".count).trimmingCharacters(in: .whitespaces)
                size = UInt64(value) ?? size
            }
        }
        return (files, size)
    }

    static func commonParent(of urls: [URL]) -> URL? {
        guard var common = urls.first?.deletingLastPathComponent() else { return nil }
        for url in urls.dropFirst() {
            let parent = url.deletingLastPathComponent()
            while !parent.path.hasPrefix(common.path) {
                let next = common.deletingLastPathComponent()
                if next.path == common.path { return common }
                common = next
            }
        }
        return common
    }

    static func relativePath(of url: URL, from base: URL) -> String {
        let basePath = base.path.hasSuffix("/") ? base.path : base.path + "/"
        if url.path.hasPrefix(basePath) {
            return String(url.path.dropFirst(basePath.count))
        }
        return url.lastPathComponent
    }
}

/// Thread-safe counter used to turn "one line per processed file" into progress.
final class ProgressCounter {
    let title: String
    let total: Int
    private var value = 0
    private let lock = NSLock()

    init(title: String, total: Int) {
        self.title = title
        self.total = total
    }

    func increment() -> Int {
        lock.lock()
        defer { lock.unlock() }
        value += 1
        return value
    }
}
