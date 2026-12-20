import XCTest
import Catalog
@testable import Engine

final class EngineTests: XCTestCase {
    let repo = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .appendingPathComponent("../..").standardizedFileURL

    func wizard() throws -> Wizard { Wizard(catalog: try Catalog.load()) }

    func testOneTaskPerItemButMacDefaultsTogether() throws {
        let tasks = InstallTask.list(for: try wizard())
        XCTAssertEqual(tasks.first?.arguments, ["--yes", "bootstrap"])
        XCTAssertTrue(tasks.contains { $0.arguments == ["--yes", "--only=ghostty", "brew"] })
        XCTAssertEqual(tasks.filter { $0.arguments.last == "osx" }.count, 1)
        XCTAssertFalse(tasks.contains { $0.arguments.last == "datastores" })  // none ticked
        XCTAssertEqual(tasks.first { $0.arguments.last == "zsh" }?.environment["DEFAULT_SHELL"], "zsh")
        XCTAssertEqual(Set(tasks.map(\.id)).count, tasks.count)
    }

    func testMacosTaskCarriesOverrides() throws {
        var wizard = try wizard()
        wizard.go(to: .macos)
        let s = wizard.catalog.steps.flatMap(\.items).flatMap { $0.settings ?? [] }.first { $0.id == "OSX_DOCK_AUTOHIDE" }!
        wizard.set(s, to: "false")
        let task = InstallTask.list(for: wizard).first { $0.arguments.last == "osx" }
        XCTAssertEqual(task?.environment["OSX_DOCK_AUTOHIDE"], "false")
    }

    func testHomebrewIsUpdatedOnlyOnce() throws {
        var wizard = try wizard()
        wizard.go(to: .datastores)
        wizard.toggle("redis")
        let brewTasks = InstallTask.list(for: wizard).filter { ["brew", "datastores"].contains($0.arguments.last) }
        XCTAssertEqual(brewTasks.last?.arguments.last, "datastores")
        XCTAssertEqual(brewTasks.map { $0.environment["SKIP_BREW_UPDATE"] },
                       [nil] + Array(repeating: "1", count: brewTasks.count - 1))
    }

    func testScriptsAcceptEveryTask() throws {
        for task in InstallTask.list(for: try wizard()) {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/bin/bash")
            process.arguments = ["./.dots", "--dry-run"] + task.arguments
            process.currentDirectoryURL = repo
            process.standardOutput = FileHandle.nullDevice
            process.standardError = FileHandle.nullDevice
            try process.run()
            process.waitUntilExit()
            XCTAssertEqual(process.terminationStatus, 0, task.title)
        }
    }

    func tasks(_ names: String...) -> [InstallTask] {
        names.map { InstallTask(id: $0, title: $0, arguments: [$0]) }
    }

    @MainActor
    func testAFailureDoesNotStopTheRest() async {
        let installer = Installer(tasks: tasks("a", "b", "c")) { task, output in
            output("ran \(task.id)\n")
            return task.id == "b" ? .failed : .installed
        }
        await installer.run()
        XCTAssertEqual(installer.states, ["a": .installed, "b": .failed, "c": .installed])
        XCTAssertTrue(installer.log.contains("ran c"))
        XCTAssertTrue(installer.isFinished)
    }

    @MainActor
    func testStopLeavesTheRestQueued() async {
        let installer = Installer(tasks: tasks("a", "b")) { _, _ in
            try? await Task.sleep(for: .seconds(30))
            return Task.isCancelled ? .failed : .installed
        }
        installer.start()
        try? await Task.sleep(for: .milliseconds(100))
        installer.stop()
        await installer.wait()
        XCTAssertEqual(installer.states, ["a": .failed, "b": .queued])
        XCTAssertTrue(installer.isFinished)
    }

    @MainActor
    func testTryAgainRunsOnlyTheFailedOnes() async {
        let ran = Collected()
        let installer = Installer(tasks: tasks("a", "b", "c", "d")) { task, output in
            ran.add(task.id)
            output("ran \(task.id)\n")
            if task.id == "c" { return .skipped }
            return ["b", "d"].contains(task.id) && ran.text.count <= 4 ? .failed : .installed
        }
        XCTAssertFalse(installer.canRetry)
        await installer.run()
        XCTAssertTrue(installer.canRetry)
        XCTAssertEqual(installer.summary, "1 installed · 2 failed · 1 skipped")
        let firstLog = installer.log

        installer.retry()
        XCTAssertTrue(Installer.isRunning)
        XCTAssertFalse(installer.isFinished)
        await installer.wait()
        XCTAssertFalse(Installer.isRunning)
        XCTAssertEqual(ran.text, "abcdbd")
        XCTAssertTrue(installer.log.hasPrefix(firstLog))
        XCTAssertEqual(installer.states, ["a": .installed, "b": .installed, "c": .skipped, "d": .installed])
        XCTAssertTrue(installer.isFinished)
        XCTAssertFalse(installer.canRetry)
    }

    @MainActor
    func testTryAgainAfterStopRunsTheRestAndCanRepeat() async {
        let ran = Collected()
        let installer = Installer(tasks: tasks("a", "b")) { task, _ in
            ran.add(task.id)
            if ran.text.count == 1 { try? await Task.sleep(for: .seconds(30)) }
            return ran.text.count < 4 ? .failed : .installed
        }
        installer.start()
        try? await Task.sleep(for: .milliseconds(100))
        installer.retry()  // ignored while running
        installer.stop()
        await installer.wait()
        XCTAssertEqual(installer.summary, "0 installed · 1 failed · 1 queued")
        installer.retry()
        await installer.wait()
        XCTAssertEqual(ran.text, "aab")
        installer.retry()
        await installer.wait()
        XCTAssertEqual(ran.text, "aabab")
        XCTAssertEqual(installer.summary, "2 installed · 0 failed")
    }

    /// The updater reads this to hold a relaunch until the install ends.
    @MainActor
    func testIsRunningTracksInstall() async {
        let installer = Installer(tasks: tasks("a")) { _, _ in
            try? await Task.sleep(for: .milliseconds(300))
            return .installed
        }
        XCTAssertFalse(Installer.isRunning)
        installer.start()
        XCTAssertTrue(Installer.isRunning)
        await installer.wait()
        XCTAssertFalse(Installer.isRunning)
    }

    @MainActor
    func testIsRunningClearsWhenStopped() async {
        let installer = Installer(tasks: tasks("a", "b")) { _, _ in
            try? await Task.sleep(for: .seconds(30))
            return Task.isCancelled ? .failed : .installed
        }
        installer.start()
        XCTAssertTrue(Installer.isRunning)
        installer.stop()
        await installer.wait()
        XCTAssertFalse(Installer.isRunning)
    }

    /// A fake setup folder, so nothing real can run.
    func fakeSetup(_ body: String) throws -> URL {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try "#!/bin/bash\n\(body)\n".write(to: dir.appendingPathComponent(".dots"), atomically: true, encoding: .utf8)
        return dir
    }

    func testScriptRunnerPassesArgumentsEnvironmentAndStatus() async throws {
        let setup = try fakeSetup(#"echo "args=$* ask=$SUDO_ASKPASS shell=$DEFAULT_SHELL"; [ "$2" != boom ]"#)
        let runner = ScriptRunner(setup: setup, askpass: URL(fileURLWithPath: "/tmp/ask"))
        let output = Collected()
        let ok = await runner.run(InstallTask(id: "1", title: "1", arguments: ["--yes", "git"],
                                              environment: ["DEFAULT_SHELL": "zsh"])) { output.add($0) }
        XCTAssertEqual(ok, .installed)
        XCTAssertEqual(output.text, "args=--yes git ask=/tmp/ask shell=zsh\n")
        let failed = await runner.run(InstallTask(id: "2", title: "2", arguments: ["--yes", "boom"])) { _ in }
        XCTAssertEqual(failed, .failed)
    }

    func testScriptRunnerReportsASkip() async throws {
        let runner = ScriptRunner(setup: try fakeSetup("exit 3"), askpass: URL(fileURLWithPath: "/tmp/ask"))
        let result = await runner.run(InstallTask(id: "1", title: "1", arguments: [])) { _ in }
        XCTAssertEqual(result, .skipped)
    }

    /// SIGQUIT is signal 3, which must not read as exit status 3.
    func testScriptKilledBySignalThreeIsAFailure() async throws {
        let runner = ScriptRunner(setup: try fakeSetup("ulimit -c 0; trap - QUIT; kill -QUIT $$; sleep 1"),
                                  askpass: URL(fileURLWithPath: "/tmp/ask"))
        let result = await runner.run(InstallTask(id: "1", title: "1", arguments: [])) { _ in }
        XCTAssertEqual(result, .failed)
    }

    func testCancellingKillsChildProcesses() async throws {
        let setup = try fakeSetup(#"sleep 30 & echo $! > child; wait"#)
        let runner = ScriptRunner(setup: setup, askpass: URL(fileURLWithPath: "/tmp/ask"))
        let work = Task { await runner.run(InstallTask(id: "1", title: "1", arguments: [])) { _ in } }
        try await Task.sleep(for: .seconds(1))
        let pid = try XCTUnwrap(Int32(String(contentsOf: setup.appendingPathComponent("child"), encoding: .utf8)
            .trimmingCharacters(in: .whitespacesAndNewlines)))
        work.cancel()
        let ok = await work.value
        XCTAssertEqual(ok, .failed)
        try await Task.sleep(for: .milliseconds(300))
        XCTAssertNotEqual(kill(pid, 0), 0, "child still running")
    }
}

final class Collected: @unchecked Sendable {
    private let lock = NSLock()
    private var value = ""
    var text: String { lock.withLock { value } }
    func add(_ more: String) { lock.withLock { value += more } }
}
