// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "pitch",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [.library(name: "Pitch", targets: ["Pitch"])],
    dependencies: [
        .package(url: "https://github.com/rule-codes/frequency", branch: "main"),
        .package(url: "https://github.com/rule-codes/integer", branch: "main"),
        .package(url: "https://github.com/rule-codes/numeric", branch: "main"),
    ],
    targets: [
        .target(
            name: "Pitch",
            dependencies: [
                .product(name: "Frequency", package: "frequency"),
                .product(name: "Integer", package: "integer"),
                .product(name: "Numeric", package: "numeric"),
            ]
        ),
        .testTarget(
            name: "Pitch Tests",
            dependencies: [
                .target(name: "Pitch")
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
