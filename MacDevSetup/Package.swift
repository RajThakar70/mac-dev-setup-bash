// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MacDevSetup",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "DesignSystem", targets: ["DesignSystem"]),
        .library(name: "Catalog", targets: ["Catalog"]),
    ],
    targets: [
        .target(name: "DesignSystem", path: "DesignSystem",
                resources: [.process("Colors.xcassets"), .process("ProductIcons.xcassets")]),
        .target(name: "Catalog", path: "Catalog", resources: [.process("catalog.json")]),
        .testTarget(name: "DesignSystemTests", dependencies: ["DesignSystem"], path: "Tests"),
        .testTarget(name: "CatalogTests", dependencies: ["Catalog", "DesignSystem"], path: "CatalogTests"),
    ]
)
