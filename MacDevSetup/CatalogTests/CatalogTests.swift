import AppKit
import XCTest
import DesignSystem
@testable import Catalog

/// The catalog must only offer what the setup scripts accept.
final class CatalogTests: XCTestCase {
    let repo = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("../..")

    func text(_ path: String) throws -> String {
        try String(contentsOf: repo.appendingPathComponent(path), encoding: .utf8)
    }

    func testStepsAndUniqueItems() throws {
        let steps = try Catalog.load().steps
        XCTAssertEqual(steps.map(\.id), ["prepare", "shell", "features-zsh", "features-bash", "tools", "macos", "datastores"])
        for step in steps {
            XCTAssertFalse(step.items.isEmpty, step.id)
            XCTAssertEqual(Set(step.items.map(\.id)).count, step.items.count, step.id)
        }
    }

    func testToolsGroupsInOrder() throws {
        let tools = try XCTUnwrap(Catalog.load().steps.first { $0.id == "tools" })
        XCTAssertEqual(tools.groups.map(\.name), ["Apps", "AI tools", "Fonts", "Languages", "Command line", "Security and CTF"])
    }

    func testEveryItemHasInfo() throws {
        for item in try Catalog.load().steps.flatMap(\.items) {
            XCTAssertGreaterThanOrEqual(item.info.count, 60, item.id)
            XCTAssertTrue(item.info.hasSuffix("."), item.id)
            XCTAssertNotEqual(item.info, item.summary, item.id)
        }
    }

    func testPackagesAreAcceptedByTheScripts() throws {
        let brewfile = try text("Brewfile"), shell = try text("scripts/shell.sh")
        let install = try text("scripts/install.sh"), macos = try text("scripts/macos.sh")
        for step in try Catalog.load().steps {
            for package in step.items.flatMap(\.packages) {
                let accepted: Bool
                switch step.id {
                case "tools": accepted = brewfile.contains("brew \"\(package)\"") || brewfile.contains("cask \"\(package)\"")
                case "macos": accepted = macos.contains("\n# \(package) ")
                case "features-zsh", "features-bash": accepted = shell.contains(package)
                case "datastores", "prepare": accepted = install.contains(package) || package == "bootstrap"
                default: accepted = ["zsh", "bash"].contains(package)
                }
                XCTAssertTrue(accepted, "\(step.id): \(package)")
            }
        }
    }

    func testIconsExistAndBundlesAreDescribed() throws {
        let catalog = try Catalog.load()
        for item in catalog.steps.flatMap(\.items) {
            XCTAssertNotNil(NSImage(systemSymbolName: item.symbol, accessibilityDescription: nil), item.symbol)
            if let icon = item.icon { XCTAssertNotNil(ProductArtwork.image(icon), icon) }
            if item.packages.count > 1 {
                for package in item.packages { XCTAssertNotNil(catalog.details[package], package) }
            }
        }
    }

    func macosItems() throws -> [Catalog.Item] {
        try XCTUnwrap(Catalog.load().steps.first { $0.id == "macos" }).items
    }

    func testSettingsMatchTheScript() throws {
        let script = try text("scripts/macos.sh")
        let settings = try macosItems().flatMap { $0.settings ?? [] }
        for setting in settings {
            let known = script.contains("${\(setting.id):-") || script.contains("osx_skip \(setting.id)")
            XCTAssertTrue(known, setting.id)
            if setting.kind == .action { XCTAssertFalse(script.contains("${\(setting.id):-"), "\(setting.id) is an action") }
            // The default is the script's own fallback literal (a leading ~ means ${HOME}, which osx_path expands).
            if let value = setting.default, setting.id != "OSX_SCREENSHOT_DIR" {
                XCTAssertTrue(script.contains("${\(setting.id):-\(value)}"), "\(setting.id) default \(value)")
            }
        }
        XCTAssertTrue(script.contains("${OSX_SCREENSHOT_DIR:-${HOME}/Pictures/Screenshots}"))
        let ids = Set(settings.map(\.id))
        let regex = try NSRegularExpression(pattern: "OSX_[A-Z_]+")
        let range = NSRange(script.startIndex..., in: script)
        for match in regex.matches(in: script, range: range) {
            let name = String(script[Range(match.range, in: script)!])
            XCTAssertTrue(ids.contains(name), "script var not in catalog: \(name)")
        }
    }

    func testSettingsAreWellFormed() throws {
        let items = try macosItems()
        let settings = items.flatMap { $0.settings ?? [] }
        XCTAssertEqual(Set(settings.map(\.id)).count, settings.count)
        for item in items { XCTAssertNotNil(item.family, item.id); XCTAssertNotNil(item.settings, item.id) }
        for setting in settings {
            let id = setting.id
            XCTAssertTrue(id.hasPrefix("OSX_"), id)
            XCTAssertGreaterThanOrEqual(setting.info.count, 40, id)
            let values = (setting.options ?? []).map(\.value)
            switch setting.kind {
            case .toggle:
                XCTAssertEqual(values.count, 2, id)
                XCTAssertTrue(values.contains(setting.default ?? ""), id)
            case .choice:
                XCTAssertGreaterThanOrEqual(values.count, 2, id)
                XCTAssertTrue(values.contains(setting.default ?? ""), id)
            case .number:
                let lo = try XCTUnwrap(setting.min, id), hi = try XCTUnwrap(setting.max, id)
                XCTAssertLessThan(lo, hi, id)
                let value = try XCTUnwrap(Double(setting.default ?? ""), id)
                XCTAssertTrue((lo...hi).contains(value), id)
            case .text:
                XCTAssertNotNil(setting.default, id)
            case .action:
                XCTAssertNil(setting.default, id)
            }
        }
    }
}
