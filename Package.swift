// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "sweep",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Sweep", targets: ["Sweep"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/coder", branch: "main", traits: ["Macros"]),
        .package(url: "https://github.com/rule-codes/either", branch: "main"),
        .package(url: "https://github.com/rule-codes/git", branch: "main", traits: ["JSON"]),
        .package(url: "https://github.com/rule-codes/json", branch: "main", traits: ["Macros"]),
        .package(url: "https://github.com/rule-codes/map", branch: "main"),
        .package(url: "https://github.com/rule-codes/nist-fips-180", branch: "main"),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
        .package(url: "https://github.com/rule-codes/version", branch: "main"),
    ],
    targets: [
        .target(
            name: "Sweep",
            dependencies: [
                .product(name: "Byte", package: "byte"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Coder Macros", package: "coder"),
                .product(name: "Either", package: "either"),
                .product(name: "Git", package: "git"),
                .product(name: "Git Hosting", package: "git"),
                .product(name: "Git JSON", package: "git"),
                .product(name: "JSON", package: "json"),
                .product(name: "JSON Macros", package: "json"),
                .product(name: "Map", package: "map"),
                .product(name: "NIST FIPS 180", package: "nist-fips-180"),
                .product(name: "Product Macro", package: "product"),
                .product(name: "Version", package: "version"),
            ]
        ),
        .testTarget(
            name: "Sweep Tests",
            dependencies: [
                .target(name: "Sweep"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Either", package: "either"),
                .product(name: "Git", package: "git"),
                .product(name: "Git Hosting", package: "git"),
                .product(name: "JSON", package: "json"),
                .product(name: "NIST FIPS 180", package: "nist-fips-180"),
                .product(name: "Version", package: "version"),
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
