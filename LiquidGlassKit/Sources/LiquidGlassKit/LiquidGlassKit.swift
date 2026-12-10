// swift-tools-version: 5.9
// The Swift Programming Language
// https://docs.swift.org/swift-book
// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "LiquidGlassKit",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "LiquidGlassKit",
            targets: ["LiquidGlassKit"]
        ),
    ],
    targets: [
        .target(
            name: "LiquidGlassKit",
            dependencies: []
        )
    ]
)
