// swift-tools-version: 6.0
// OddPoolCore: pure domain and conversion engine. Foundation only (agents.md §5).

import PackageDescription

let package = Package(
    name: "OddPoolCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(name: "OddPoolCore", targets: ["OddPoolCore"])
    ],
    targets: [
        .target(
            name: "OddPoolCore",
            exclude: ["context.md"]
        ),
        .testTarget(
            name: "OddPoolCoreTests",
            dependencies: ["OddPoolCore"],
            exclude: ["context.md"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
