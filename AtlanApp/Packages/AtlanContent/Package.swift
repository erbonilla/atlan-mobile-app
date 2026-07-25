// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AtlanContent",
    platforms: [.iOS(.v18), .macOS(.v15), .watchOS(.v11)],
    products: [
        .library(name: "AtlanContent", targets: ["AtlanContent"])
    ],
    targets: [
        .target(name: "AtlanContent", swiftSettings: [.swiftLanguageMode(.v6)])
    ]
)
