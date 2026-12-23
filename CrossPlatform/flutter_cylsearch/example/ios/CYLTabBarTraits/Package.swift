// swift-tools-version: 6.1
//
// Flutter cannot pass traits to a plugin's dependency, and Swift Package Manager enables the union of the traits every
// dependent asks for: this package only asks the tab bar mirror for the Rive and SVGA players (CYLTabBarController,
// docs/Flutter-Component.md, step 3). The Runner target depends on it. Built with Flutter 3.50.4 for the
// simulator SDK (2026-12-23), not launched.
import PackageDescription

let package = Package(
    name: "CYLTabBarTraits",
    platforms: [.iOS("15.0")],
    products: [.library(name: "CYLTabBarTraits", targets: ["CYLTabBarTraits"])],
    dependencies: [
        .package(url: "https://github.com/ChenYilong/CYLTabBarController-Swift.git", from: "1.100.6",
                 traits: [.defaults, "Rive", "SVGA"])
    ],
    targets: [
        .target(name: "CYLTabBarTraits",
                dependencies: [.product(name: "CYLTabBarController", package: "CYLTabBarController-Swift")])
    ]
)
