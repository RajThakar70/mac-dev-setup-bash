// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MacDevSetup",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "DesignSystem", targets: ["DesignSystem"]),
        .library(name: "Catalog", targets: ["Catalog"]),
        .executable(name: "MacDevSetupApp", targets: ["MacDevSetupApp"]),
    ],
    dependencies: [
        .package(url: "https://github.com/sparkle-project/Sparkle", exact: "2.10.1"),
    ],
    targets: [
        .target(name: "DesignSystem", path: "DesignSystem",
                resources: [.process("Colors.xcassets"), .process("ProductIcons.xcassets")]),
        .target(name: "Catalog", path: "Catalog", resources: [.process("catalog.json")]),
        .target(name: "Engine", dependencies: ["Catalog"], path: "Engine"),
        .testTarget(name: "EngineTests", dependencies: ["Engine", "Catalog"], path: "EngineTests"),
        .target(name: "WizardUI", dependencies: ["Catalog", "DesignSystem", "Engine"], path: "WizardUI"),
        .executableTarget(name: "MacDevSetupApp",
                          dependencies: ["WizardUI", "Catalog", "Engine", .product(name: "Sparkle", package: "Sparkle")],
                          path: "App"),
        .testTarget(name: "DesignSystemTests", dependencies: ["DesignSystem", "Catalog", "WizardUI", "Engine"], path: "Tests"),
        .testTarget(name: "CatalogTests", dependencies: ["Catalog", "DesignSystem"], path: "CatalogTests"),
    ]
)
