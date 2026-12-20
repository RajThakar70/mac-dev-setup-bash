import Foundation
import Observation

/// Counts running installs; observable, so SwiftUI views reading `Installer.isRunning` update.
@MainActor @Observable private final class Activity { var running = 0 }

/// Runs tasks one at a time. A failure doesn't stop the rest; stop() does. retry() runs what's left.
@MainActor @Observable public final class Installer {
    public enum State: Sendable, Equatable { case queued, running, installed, skipped, failed }
    /// Runs one task and returns how it ended.
    public typealias Runner = @Sendable (InstallTask, @escaping @Sendable (String) -> Void) async -> State

    public let tasks: [InstallTask]
    public private(set) var states: [String: State]
    public private(set) var log = ""
    public private(set) var isFinished = false
    private let runner: Runner
    private var work: Task<Void, Never>?

    private static let activity = Activity()
    /// True while any installer runs; the updater holds a relaunch until it's false.
    public static var isRunning: Bool { activity.running > 0 }

    public init(tasks: [InstallTask], runner: @escaping Runner) {
        self.tasks = tasks
        self.runner = runner
        states = Dictionary(uniqueKeysWithValues: tasks.map { ($0.id, State.queued) })
    }

    public func count(_ state: State) -> Int { states.values.filter { $0 == state }.count }

    /// Skipped and queued are left out when there are none.
    public var summary: String {
        var parts = ["\(count(.installed)) installed", "\(count(.failed)) failed"]
        if count(.skipped) > 0 { parts.append("\(count(.skipped)) skipped") }
        if count(.queued) > 0 { parts.append("\(count(.queued)) queued") }
        return parts.joined(separator: " · ")
    }

    /// Something failed, or never ran because of stop().
    public var canRetry: Bool { isFinished && count(.failed) + count(.queued) > 0 }

    /// Runs the failed and not-run tasks again, in order; the log continues.
    public func retry() {
        guard canRetry else { return }
        for task in tasks where states[task.id] == .failed { states[task.id] = .queued }
        isFinished = false
        work = nil
        start()
    }

    public func start() {
        guard work == nil else { return }
        Self.activity.running += 1
        work = Task {
            await runAll()
            isFinished = true
            Self.activity.running -= 1
        }
    }

    public func stop() { work?.cancel() }
    public func wait() async { await work?.value }
    public func run() async { start(); await wait() }

    private func runAll() async {
        for task in tasks where states[task.id] == .queued {
            if Task.isCancelled { break }
            states[task.id] = .running
            append("\n==> \(task.title)\n")
            // A stream keeps output in order on its way to the main actor.
            let (stream, continuation) = AsyncStream.makeStream(of: String.self)
            let reader = Task { for await text in stream { append(text) } }
            let result = await runner(task) { continuation.yield($0) }
            continuation.finish()
            await reader.value
            states[task.id] = result
        }
    }

    private func append(_ text: String) {
        log += text.replacingOccurrences(of: "\u{1B}\\[[0-9;]*m", with: "", options: .regularExpression)
        if log.count > 100_000 { log = String(log.suffix(80_000)) }
    }
}
