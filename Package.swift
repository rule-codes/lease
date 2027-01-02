// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "lease",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Lease", targets: ["Lease"]),
        .library(name: "Lease Test Support", targets: ["Lease Test Support"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/sql", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-9075-3", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/time", branch: "main"),
        .package(url: "https://github.com/rule-codes/sqlite", branch: "main", traits: ["SQL"]),
        .package(url: "https://github.com/rule-codes/postgresql", branch: "main", traits: ["Socket"]),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Lease",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Macros", package: "sql"),
                .product(name: "ISO 9075-3", package: "iso-9075-3"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .target(
            name: "Lease Test Support",
            dependencies: [
                .target(name: "Lease"),
                .product(name: "SQL Test Support", package: "sql"),
            ]
        ),
        .testTarget(
            name: "Lease Tests",
            dependencies: [
                .target(name: "Lease"),
                .target(name: "Lease Test Support"),
                .product(name: "SQL Test Support", package: "sql"),
                .product(name: "ISO 9075-3", package: "iso-9075-3"),
                .product(name: "SQLite", package: "sqlite"),
                .product(name: "SQLite SQL", package: "sqlite"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "Lease Live Tests",
            dependencies: [
                .target(name: "Lease"),
                .target(name: "Lease Test Support"),
                .product(name: "PostgreSQL", package: "postgresql"),
                .product(name: "PostgreSQL SQL", package: "postgresql"),
                .product(name: "PostgreSQL Test Support", package: "postgresql"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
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
