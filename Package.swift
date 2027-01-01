// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "sharefit",
    platforms: [.macOS(.v13)],
    products: [.executable(name: "sharefit", targets: ["sharefit"])],
    targets: [
        // Objective-C wrapper around Apple's private virtual display classes.
        .target(name: "VirtualDisplay", linkerSettings: [.linkedFramework("CoreGraphics")]),
        // Pure logic: no displays, processes or files, so it can be unit tested anywhere.
        .target(name: "SharefitCore"),
        .executableTarget(name: "sharefit", dependencies: ["SharefitCore", "VirtualDisplay"]),
        .testTarget(name: "SharefitCoreTests", dependencies: ["SharefitCore"]),
    ]
)
