// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ReactionCore",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [.library(name: "ReactionCore", targets: ["ReactionCore"])],
    targets: [
        .target(name: "ReactionCore"),
        .testTarget(name: "ReactionCoreTests", dependencies: ["ReactionCore"]),
    ]
)
