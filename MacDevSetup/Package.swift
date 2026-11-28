// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MacDevSetup",
    platforms: [.macOS(.v14)],
    products: [.library(name: "DesignSystem", targets: ["DesignSystem"])],
    targets: [
        .target(name: "DesignSystem", path: "DesignSystem", resources: [.process("Colors.xcassets")]),
        .testTarget(name: "DesignSystemTests", dependencies: ["DesignSystem"], path: "Tests"),
    ]
)
