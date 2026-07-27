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
            resources: [
                .process("Resources/projects.json"),
                // Copied verbatim (not processed) so the directory structure
                // survives and lookups can be scoped to the subdirectory.
                .copy("Resources/Posters"),
            ]
        ),
        .testTarget(
            name: "ArtStoriesKitTests",
            dependencies: ["ArtStoriesKit"]
        ),
    ]
)
