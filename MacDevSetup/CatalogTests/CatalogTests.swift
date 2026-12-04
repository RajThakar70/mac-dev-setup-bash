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
}
