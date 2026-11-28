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
