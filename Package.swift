// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "Timing",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "Timing", targets: ["Timing"]),
        .executable(name: "TimingCoreTests", targets: ["TimingCoreTests"])
    ],
    targets: [
        .target(name: "TimingCore"),
        .executableTarget(name: "Timing", dependencies: ["TimingCore"]),
        .executableTarget(
            name: "TimingCoreTests",
            dependencies: ["TimingCore"],
            path: "Tests/TimingCoreTests"
        )
    ]
)
