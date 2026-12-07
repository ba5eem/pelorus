// swift-tools-version: 5.9
// Pelorus by Cyclebyte — Free. No ads. No tracking. Open Source.

import PackageDescription

let package = Package(
    name: "PelorusKit",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "PelorusCore",
            targets: ["PelorusCore"]
        ),
        .library(
            name: "PelorusUI",
            targets: ["PelorusUI"]
        )
    ],
    targets: [
        .target(
            name: "PelorusCore",
            dependencies: []
        ),
        .target(
            name: "PelorusUI",
            dependencies: ["PelorusCore"]
        ),
        .testTarget(
            name: "PelorusCoreTests",
            dependencies: ["PelorusCore"]
        )
    ]
)
