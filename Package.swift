// swift-tools-version: 6.2
import PackageDescription

/// Approachable concurrency: async functions stay on the caller's actor unless marked
/// `@concurrent`, and conformances of main-actor types are inferred as isolated.
let concurrency: [SwiftSetting] = [
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

let package = Package(
    name: "FigmaHelper",
    platforms: [.macOS(.v14)],
    targets: [
        // Domain + data: link parsing, Figma API, rate-limit maths, Core Data history, Keychain.
        // Exposes protocols (NodeDownloading, RequestHistoryRepository, TokenStoring) for injection.
        .target(
            name: "FigmaHelperCore",
            swiftSettings: concurrency
        ),
        // SwiftUI app. Everything is MainActor by default.
        .executableTarget(
            name: "FigmaHelper",
            dependencies: ["FigmaHelperCore"],
            swiftSettings: concurrency + [.defaultIsolation(MainActor.self)]
        ),
        .testTarget(
            name: "FigmaHelperCoreTests",
            dependencies: ["FigmaHelperCore"],
            swiftSettings: concurrency
        ),
        // ViewModel tests with stubbed dependencies.
        .testTarget(
            name: "FigmaHelperTests",
            dependencies: ["FigmaHelper", "FigmaHelperCore"],
            swiftSettings: concurrency + [.defaultIsolation(MainActor.self)]
        ),
    ]
)
