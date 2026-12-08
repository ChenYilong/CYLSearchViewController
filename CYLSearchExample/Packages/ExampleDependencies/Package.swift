// swift-tools-version:6.1
// The iOS example's own package: it turns on the traits an Xcode project's package reference cannot name. The core asks for the tab bar with
// `traits: []`, so without this the Lottie engine was missing from test builds (docs/instructions/example-demos.md).
import PackageDescription

let package = Package(
    name: "ExampleDependencies",
    platforms: [.iOS(.v15)],
    products: [.library(name: "ExampleDependencies", targets: ["ExampleDependencies"])],
    dependencies: [
        .package(url: "https://github.com/ChenYilong/CYLTabBarController-Swift.git", from: "1.100.6", traits: ["Lottie", "Rive", "SVGA"]),
    ],
    targets: [
        .target(name: "ExampleDependencies", dependencies: [.product(name: "CYLTabBarController", package: "CYLTabBarController-Swift")]),
    ]
)
