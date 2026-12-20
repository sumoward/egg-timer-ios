// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "EggTimerCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "EggTimerCore",
            targets: ["EggTimerCore"]
        )
    ],
    targets: [
        .target(
            name: "EggTimerCore"
        ),
        .testTarget(
            name: "EggTimerCoreTests",
            dependencies: ["EggTimerCore"]
        )
    ]
)
