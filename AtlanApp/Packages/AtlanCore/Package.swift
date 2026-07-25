// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AtlanCore",
    platforms: [.iOS(.v18), .macOS(.v15), .watchOS(.v11)],
    products: [
        .library(name: "AtlanCore", targets: ["AtlanCore"])
    ],
    targets: [
        .target(name: "AtlanCore", swiftSettings: [.swiftLanguageMode(.v6)]),
        .testTarget(
            name: "AtlanCoreTests",
            dependencies: ["AtlanCore"],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
