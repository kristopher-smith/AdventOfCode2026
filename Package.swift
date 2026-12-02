// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AdventOfCode2026",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "AoCCore", targets: ["AoCCore"]),
        .executable(name: "aoc", targets: ["aoc"]),
    ],
    targets: [
        .target(
            name: "AoCCore",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .executableTarget(
            name: "aoc",
            dependencies: ["AoCCore"],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "AoCCoreTests",
            dependencies: ["AoCCore"],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
