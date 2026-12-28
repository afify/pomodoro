// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Pomo",
    platforms: [.macOS(.v26)],
    targets: [
        .target(name: "PomoCore"),
        .executableTarget(name: "Pomo", dependencies: ["PomoCore"]),
        .testTarget(name: "PomoCoreTests", dependencies: ["PomoCore"]),
    ]
)
