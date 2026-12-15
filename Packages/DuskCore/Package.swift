// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "DuskCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "DuskCore", targets: ["DuskCore"]),
    ],
    targets: [
        .target(
            name: "DuskCore",
            resources: [.copy("Context/o200k_base.tiktoken")],
            swiftSettings: [.enableExperimentalFeature("StrictConcurrency")]
        ),
        .testTarget(name: "DuskCoreTests", dependencies: ["DuskCore"]),
    ]
)
