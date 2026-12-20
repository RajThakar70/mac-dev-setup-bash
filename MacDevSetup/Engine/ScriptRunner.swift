import Foundation

/// Runs `.dots` from the setup folder as the current user.
public struct ScriptRunner: Sendable {
    let setup: URL
    let askpass: URL

    public init(setup: URL, askpass: URL) {
        self.setup = setup
        self.askpass = askpass
    }

    public func run(_ task: InstallTask, output: @escaping @Sendable (String) -> Void) async -> Installer.State {
        let process = Process()
        let pipe = Pipe()
        process.executableURL = URL(fileURLWithPath: "/bin/bash")
        process.arguments = [".dots"] + task.arguments
        process.currentDirectoryURL = setup
        process.environment = ProcessInfo.processInfo.environment
            .merging(task.environment) { _, new in new }
            .merging(["SUDO_ASKPASS": askpass.path]) { _, new in new }
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = pipe
        process.standardError = pipe
        pipe.fileHandleForReading.readabilityHandler = { handle in
            let data = handle.availableData
            if !data.isEmpty { output(String(decoding: data, as: UTF8.self)) }
        }
        defer { pipe.fileHandleForReading.readabilityHandler = nil }

        let (exited, signal) = AsyncStream.makeStream(of: Int32.self)
        process.terminationHandler = {
            // A signal number must not read as an exit status.
            signal.yield($0.terminationReason == .exit ? $0.terminationStatus : -1)
            signal.finish()
        }
        do { try process.run() } catch {
            output("Couldn't start: \(error.localizedDescription)\n")
            return .failed
        }
        let pid = process.processIdentifier
        let status = await withTaskCancellationHandler {
            // A separate task, so cancelling still waits for the process to end.
            await Task { () -> Int32 in
                for await status in exited { return status }
                return -1
            }.value
        } onCancel: {
            Self.terminateTree(pid)
        }
        // Not waiting for end-of-file: a background child could hold the pipe open.
        try? await Task.detached { try await Task.sleep(for: .milliseconds(150)) }.value
        if Task.isCancelled { return .failed }
        switch status {
        case 0: return .installed
        case 3: return .skipped  // SKIPPED in lib/common.sh
        default: return .failed
        }
    }

    /// ponytail: processes already running as root (softwareupdate) can't be signalled and finish on their own.
    static func terminateTree(_ pid: Int32) {
        let find = Process()
        let pipe = Pipe()
        find.executableURL = URL(fileURLWithPath: "/usr/bin/pgrep")
        find.arguments = ["-P", String(pid)]
        find.standardOutput = pipe
        let children: [Int32]
        if (try? find.run()) != nil {
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            find.waitUntilExit()
            children = String(decoding: data, as: UTF8.self).split(separator: "\n").compactMap { Int32($0) }
        } else {
            children = []
        }
        kill(pid, SIGTERM)
        children.forEach(terminateTree)
    }
}
