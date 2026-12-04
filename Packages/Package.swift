// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Packages",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "PokeAPI", targets: ["PokeAPI"]),
        .library(name: "DesignSystem", targets: ["DesignSystem"]),
        .library(name: "Persistence", targets: ["Persistence"]),
        .library(name: "PokedexFeature", targets: ["PokedexFeature"]),
        .library(name: "DetailFeature", targets: ["DetailFeature"]),
        .library(name: "TeamFeature", targets: ["TeamFeature"]),
    ],
    targets: [
        .target(name: "PokeAPI"),
        .target(name: "DesignSystem"),
        .target(name: "Persistence"),
        .target(
            name: "PokedexFeature",
            dependencies: ["PokeAPI", "DesignSystem"]
        ),
        .target(
            name: "DetailFeature",
            dependencies: ["PokeAPI", "Persistence", "DesignSystem"]
        ),
        .target(
            name: "TeamFeature",
            dependencies: ["PokeAPI", "Persistence", "DesignSystem"]
        ),
        .testTarget(
            name: "PokeAPITests",
            dependencies: ["PokeAPI"]
        ),
    ]
)
