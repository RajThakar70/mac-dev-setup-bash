import XCTest
@testable import DesignSystem

final class ProductIconTests: XCTestCase {
    func testInstalledAppWinsThenBundledMarkThenSymbol() {
        guard case .installed = ProductArtwork.resolve(bundleID: "com.apple.Terminal", asset: "iterm2") else {
            return XCTFail("installed app icon should win")
        }
        XCTAssertEqual(ProductArtwork.resolve(bundleID: "example.not.installed", asset: "iterm2"), .bundled("iterm2"))
        XCTAssertEqual(ProductArtwork.resolve(bundleID: nil, asset: "no-such-mark"), .symbol)
        XCTAssertEqual(ProductArtwork.resolve(bundleID: nil, asset: nil), .symbol)
    }
}
