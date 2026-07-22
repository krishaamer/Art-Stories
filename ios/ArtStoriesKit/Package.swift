// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ArtStoriesKit",
    defaultLocalization: "en",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        .library(name: "ArtStoriesKit", targets: ["ArtStoriesKit"]),
    ],
    targets: [
        .target(
            name: "ArtStoriesKit",
            resources: [.process("Resources/projects.json")]
        ),
        .testTarget(
            name: "ArtStoriesKitTests",
            dependencies: ["ArtStoriesKit"]
        ),
    ]
)
