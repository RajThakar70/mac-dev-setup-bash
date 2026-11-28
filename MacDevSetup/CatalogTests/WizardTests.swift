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
}
