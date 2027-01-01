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
        .library(name: "Linear", targets: ["Linear"])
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
        .package(url: "https://github.com/rule-codes/index", branch: "main"),
        .package(url: "https://github.com/rule-codes/finite", branch: "main", traits: ["Tagged"]),
        .package(url: "https://github.com/rule-codes/numeric", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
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
                .product(name: "Index", package: "index"),
                .product(name: "Finite", package: "finite"),
            ],
            path: "Sources/Linear"
        ),
        .testTarget(
            name: "Linear Tests",
            dependencies: [
                .target(name: "Linear"),
                .product(name: "Trigonometry", package: "trigonometry"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Numeric", package: "numeric"),
                .product(name: "Scale", package: "scale"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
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
