// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AtlanDesign",
    // macOS/watchOS are declared so the package can be type-checked on a machine
    // without Xcode. No source file may import UIKit unconditionally — guard
    // with `#if canImport(UIKit)`.
    platforms: [.iOS(.v18), .macOS(.v15), .watchOS(.v11)],
    products: [
        // Pure rules — palette, contrast engine, geometry floors, voice ratios.
        // No UI framework. Buildable and testable on any toolchain.
        .library(name: "AtlanFoundation", targets: ["AtlanFoundation"]),
        // SwiftUI layer. Requires a full Xcode toolchain (SwiftUI macro plugins).
        .library(name: "AtlanDesign", targets: ["AtlanDesign"]),
        // Dependency-free audit of the measurable design rules. Runs on any
        // toolchain — including CLT-only machines, where Swift Testing's macro
        // plugins are unavailable. Also regenerates the contrast doc table.
        .executable(name: "atlan-audit", targets: ["atlan-audit"]),
    ],
    targets: [
        .target(
            name: "AtlanFoundation",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .target(
            name: "AtlanDesign",
            dependencies: ["AtlanFoundation"],
            // No resources yet. Re-add `resources: [.process("Resources")]`
            // when the Phosphor glyph set is vendored — an EMPTY resource
            // bundle fails codesign with "bundle format unrecognized".
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .executableTarget(
            name: "atlan-audit",
            dependencies: ["AtlanFoundation"],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        // Requires Xcode (Swift Testing macro plugins). Same assertions as
        // atlan-audit, in the idiomatic form for CI.
        .testTarget(
            name: "AtlanFoundationTests",
            dependencies: ["AtlanFoundation"],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
