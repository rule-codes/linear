// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "linear",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Linear", targets: ["Linear"]),
        .library(name: "Linear Standard Library Integration", targets: ["Linear Standard Library Integration"]),
        .library(name: "Linear Foundation Library Integration", targets: ["Linear Foundation Library Integration"]),
        .library(name: "Linear Test Support", targets: ["Linear Test Support"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/vector", branch: "main"),
        .package(url: "https://github.com/rule-codes/matrix", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/space",
            branch: "main",
            traits: ["Scale"]
        ),
        .package(
            url: "https://github.com/rule-codes/angle",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/scale",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/trigonometry",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
    ],
    targets: [
        .target(
            name: "Linear",
            dependencies: [
                .product(name: "Space", package: "space"),
                .product(name: "Vector", package: "vector"),
                .product(name: "Matrix", package: "matrix"),
                .product(name: "Angle", package: "angle"),
                .product(name: "Scale", package: "scale"),
                .product(name: "Trigonometry", package: "trigonometry"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Sources/Linear"
        ),
        .target(
            name: "Linear Standard Library Integration",
            dependencies: [
                .target(name: "Linear")
            ],
            path: "Sources/Linear Standard Library Integration"
        ),
        .target(
            name: "Linear Foundation Library Integration",
            dependencies: [
                .target(name: "Linear"),
                .target(name: "Linear Standard Library Integration"),
            ],
            path: "Sources/Linear Foundation Library Integration"
        ),
        .target(
            name: "Linear Test Support",
            dependencies: [
                .target(name: "Linear"),
                .product(name: "Tagged Test Support", package: "tagged"),
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Linear Tests",
            dependencies: [
                .target(name: "Linear"),
                .product(name: "Trigonometry", package: "trigonometry"),
                .product(name: "Tagged", package: "tagged"),
                .target(name: "Linear Test Support"),
                .target(name: "Linear Standard Library Integration"),
                .target(name: "Linear Foundation Library Integration"),
            ],
            path: "Tests/Linear Tests"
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
