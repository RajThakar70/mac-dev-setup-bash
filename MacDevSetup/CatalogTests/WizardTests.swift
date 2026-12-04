import XCTest
@testable import Catalog

final class WizardTests: XCTestCase {
    func make() throws -> Wizard { Wizard(catalog: try Catalog.load()) }

    func testNavigationStaysInRange() throws {
        var wizard = try make()
        XCTAssertEqual(wizard.page, .prepare)
        wizard.back()
        XCTAssertEqual(wizard.page, .prepare)
        for _ in 0..<20 { wizard.next() }
        XCTAssertEqual(wizard.page, .review)
        XCTAssertEqual(Wizard.Page.allCases.count, 7)
    }

    func testShellIsSingleChoiceAndSwapsFeatures() throws {
        var wizard = try make()
        wizard.go(to: .shell)
        wizard.toggle("bash")
        XCTAssertTrue(wizard.isOn("bash", on: .shell))
        XCTAssertFalse(wizard.isOn("zsh", on: .shell))
        XCTAssertEqual(wizard.step(for: .features)?.id, "features-bash")
        XCTAssertEqual(wizard.commands(for: .features),
                       ["DEFAULT_SHELL=bash ./.dots --only=bash --only=bash-completion@2 bash"])
    }

    func testNothingPickedMeansNoCommand() throws {
        var wizard = try make()
        wizard.go(to: .datastores)
        XCTAssertEqual(wizard.commands(for: .datastores), [])  // a bare step would install everything
        wizard.toggle("redis")
        XCTAssertEqual(wizard.commands(for: .datastores), ["./.dots --only=redis datastores"])
    }

    func testSectionNamesAreQuoted() throws {
        XCTAssertEqual(Wizard.argument("Dock, Dashboard, and hot corners"), "--only='Dock, Dashboard, and hot corners'")
        XCTAssertEqual(Wizard.argument("it's"), #"--only='it'\''s'"#)
    }

    func testScriptsAcceptEveryCommand() throws {
        let repo = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("../..")
        for shell in ["zsh", "bash"] {
            var wizard = try make()
            wizard.go(to: .shell)
            wizard.toggle(shell)
            for page in Wizard.Page.allCases where page != .shell {
                guard let step = wizard.step(for: page) else { continue }
                wizard.go(to: page)
                for item in step.items where !wizard.isOn(item.id, on: page) { wizard.toggle(item.id) }
            }
            XCTAssertFalse(wizard.allCommands.isEmpty)
            for command in wizard.allCommands {
                let process = Process()
                process.executableURL = URL(fileURLWithPath: "/bin/bash")
                process.arguments = ["-c", command.replacingOccurrences(of: "./.dots", with: "./.dots --dry-run")]
                process.currentDirectoryURL = repo.standardizedFileURL
                process.standardOutput = FileHandle.nullDevice
                process.standardError = FileHandle.nullDevice
                try process.run()
                process.waitUntilExit()
                XCTAssertEqual(process.terminationStatus, 0, command)
            }
        }
    }

    // MARK: setting values

    func setting(_ id: String, _ w: Wizard) -> Catalog.Setting {
        w.catalog.steps.flatMap(\.items).flatMap { $0.settings ?? [] }.first { $0.id == id }!
    }

    func macosEnv(_ w: Wizard) -> [String: String] { w.environment(on: .macos) }

    func testChangedValueReachesCommand() throws {
        var w = try make()
        w.go(to: .macos)
        w.set(setting("OSX_DOCK_AUTOHIDE", w), to: "false")
        XCTAssertTrue(w.commands(for: .macos)[0].hasPrefix("OSX_DOCK_AUTOHIDE=false ./.dots"))
    }

    func testDefaultValueRemovesOverride() throws {
        var w = try make()
        w.go(to: .macos)
        let before = w.commands(for: .macos)
        let s = setting("OSX_DOCK_AUTOHIDE", w)
        w.set(s, to: "false")
        w.set(s, to: "true")
        XCTAssertEqual(w.commands(for: .macos), before)
        XCTAssertEqual(w.value(s), "true")
    }

    func testExcludedSettingSendsSkip() throws {
        var w = try make()
        w.go(to: .macos)
        let s = setting("OSX_DOCK_AUTOHIDE", w)
        w.include(s, false)
        XCTAssertEqual(macosEnv(w)["OSX_DOCK_AUTOHIDE"], "skip")
        XCTAssertFalse(w.isIncluded(s))
        w.include(s, true)
        XCTAssertNil(macosEnv(w)["OSX_DOCK_AUTOHIDE"])
    }

    func testSectionOffSendsNothing() throws {
        var w = try make()
        w.go(to: .macos)
        w.set(setting("OSX_DOCK_AUTOHIDE", w), to: "false")
        w.toggle("Dock, Dashboard, and hot corners")
        XCTAssertNil(macosEnv(w)["OSX_DOCK_AUTOHIDE"])
    }

    func testIntegerSliderValue() throws {
        var w = try make()
        w.go(to: .macos)
        w.set(setting("OSX_KEY_REPEAT", w), to: "2.0")
        XCTAssertEqual(macosEnv(w)["OSX_KEY_REPEAT"], "2")
        w.set(setting("OSX_KEY_REPEAT", w), to: "1.0")
        XCTAssertNil(macosEnv(w)["OSX_KEY_REPEAT"])
    }

    func testTextValueIsQuoted() throws {
        var w = try make()
        w.go(to: .macos)
        w.set(setting("OSX_SCREENSHOT_DIR", w), to: "~/My Shots")
        XCTAssertTrue(w.commands(for: .macos)[0].contains("OSX_SCREENSHOT_DIR='~/My Shots'"))
    }

    func testEnvOrderIsSorted() throws {
        var w = try make()
        w.go(to: .macos)
        w.set(setting("OSX_SCREENSHOT_DIR", w), to: "/x")
        w.set(setting("OSX_DOCK_AUTOHIDE", w), to: "false")
        XCTAssertTrue(w.commands(for: .macos)[0].hasPrefix("OSX_DOCK_AUTOHIDE=false OSX_SCREENSHOT_DIR=/x ./.dots"))
    }

    func testActionSettingsNeverStoreAValue() throws {
        var w = try make()
        let action = w.catalog.steps.flatMap(\.items).flatMap { $0.settings ?? [] }.first { $0.kind == .action }!
        w.go(to: .macos)
        w.set(action, to: "x")
        XCTAssertNil(macosEnv(w)[action.id])
        w.include(action, false)
        XCTAssertEqual(macosEnv(w)[action.id], "skip")
    }
}
