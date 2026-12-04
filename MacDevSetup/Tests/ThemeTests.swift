import SwiftUI
import XCTest
@testable import DesignSystem

/// Checks the built asset catalog against design/tokens.json, and writes the preview
/// to $PREVIEW_PNG when set.
final class ThemeTests: XCTestCase {
    struct Tokens: Decodable {
        struct Colors: Decodable { let tokens: [Token] }
        struct Token: Decodable { let name: String; let value: [String: String] }
        let color: Colors
    }

    func testEveryColourMatchesTokensInBothAppearances() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("../../design/tokens.json")
        let tokens = try JSONDecoder().decode(Tokens.self, from: Data(contentsOf: url)).color.tokens
        let colors = Dictionary(uniqueKeysWithValues: Color.ds.all.map { ($0.name, $0.color) })
        XCTAssertEqual(colors.count, tokens.count)

        for (key, scheme) in [("light", ColorScheme.light), ("dark", .dark)] {
            var environment = EnvironmentValues()
            environment.colorScheme = scheme
            for token in tokens {
                let c = try XCTUnwrap(colors[token.name], token.name).resolve(in: environment)
                let hex = String(format: "#%02x%02x%02x", Int((c.red * 255).rounded()),
                                 Int((c.green * 255).rounded()), Int((c.blue * 255).rounded()))
                XCTAssertEqual(hex, token.value[key]?.lowercased(), "\(token.name) \(key)")
            }
        }
    }

    private func loadTokens() throws -> [String: [String: String]] {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("../../design/tokens.json")
        let tokens = try JSONDecoder().decode(Tokens.self, from: Data(contentsOf: url)).color.tokens
        return Dictionary(uniqueKeysWithValues: tokens.map { ($0.name, $0.value) })
    }

    func testDarkOnly() throws {
        for (name, value) in try loadTokens() { XCTAssertEqual(value["light"], value["dark"], name) }
    }

    func testEmberTokens() throws {
        let tokens = try loadTokens()
        XCTAssertEqual(tokens["accent"]?["dark"], "#f97316")
        XCTAssertEqual(tokens["accent-end"]?["dark"], "#ec4899")
        XCTAssertNotNil(tokens["glow"])
        let warning = try XCTUnwrap(tokens["warning"]?["dark"])
        let rgb = [1, 3, 5].map { Int(warning.dropFirst($0).prefix(2), radix: 16)! }
        XCTAssertTrue(rgb[0] >= 0xe0 && rgb[1] >= 0xc0 && rgb[2] < 0x60, warning)
    }

    func testEveryStatusHasSymbolAndLabel() {
        for status in DSStatus.allCases {
            XCTAssertNotNil(NSImage(systemSymbolName: status.symbol, accessibilityDescription: nil), status.symbol)
            XCTAssertFalse(status.label.isEmpty)
        }
    }

    @MainActor
    func testWritePreviewImage() throws {
        guard let path = ProcessInfo.processInfo.environment["PREVIEW_PNG"] else {
            throw XCTSkip("set PREVIEW_PNG to write the preview")
        }
        let renderer = ImageRenderer(content: ThemePreview())
        renderer.scale = 2
        let image = try XCTUnwrap(renderer.cgImage)
        let png = try XCTUnwrap(NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]))
        try png.write(to: URL(fileURLWithPath: path))
    }
}
