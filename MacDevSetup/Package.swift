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
    targets: [
        .target(name: "DesignSystem", path: "DesignSystem",
                resources: [.process("Colors.xcassets"), .process("ProductIcons.xcassets")]),
        .target(name: "Catalog", path: "Catalog", resources: [.process("catalog.json")]),
        .target(name: "WizardUI", dependencies: ["Catalog", "DesignSystem"], path: "WizardUI"),
        .executableTarget(name: "MacDevSetupApp", dependencies: ["WizardUI", "Catalog"], path: "App"),
        .testTarget(name: "DesignSystemTests", dependencies: ["DesignSystem", "Catalog", "WizardUI"], path: "Tests"),
        .testTarget(name: "CatalogTests", dependencies: ["Catalog", "DesignSystem"], path: "CatalogTests"),
    ]
)
