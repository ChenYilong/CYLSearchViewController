// swift-tools-version:6.1
// Swift Package Manager manifest of the iOS core (CYLSearchBar). The iOS example and CI use this manifest; releases also ship the CocoaPods podspec. See
// README.md, "Swift Package Manager" for the limits.

import PackageDescription

// Every dependency is the newest published release of its thin source mirror (owner, 2026-12-03: no commit references): the mirrors
// CollectionViewClassifyMenu-Swift, CYLTabBarController-Swift, CYLTableViewPlaceHolder-Swift and CYLDeallocBlockExecutor-Swift, a few
// megabytes in all instead of the main repositories (261 MB, 291 MB, 1.1 GB). `from:` is SwiftPM's "newest compatible release"; each
// mirror names the tab bar mirror as `from: "1.100.1"` or newer and the Dealloc mirror as `from: "1.4.0"`, so the graph holds one package of each. The tab
// bar is used with `traits: []` because this core uses no animation engine (tools version 6.1 is needed for that; the sources stay in the
// Swift 5 language mode).
let package = Package(
    name: "CYLSearchViewController",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v15),
    ],
    products: [
        .library(name: "CYLSearchViewController", targets: ["CYLSearchViewController"]),
        // The BottomSearchBar style: the core plus CYLTabBarController. A product, not a trait: any consumer can select it.
        .library(name: "CYLBottomSearchBar", targets: ["CYLBottomSearchBar"]),
    ],
    dependencies: [
        .package(url: "https://github.com/ChenYilong/CollectionViewClassifyMenu-Swift.git", from: "1.0.1"),
        .package(url: "https://github.com/ChenYilong/CYLTabBarController-Swift.git", from: "1.100.2", traits: []),
        .package(url: "https://github.com/ChenYilong/CYLTableViewPlaceHolder-Swift.git", from: "2.0.4"),
        .package(url: "https://github.com/ChenYilong/CYLDeallocBlockExecutor-Swift.git", from: "1.4.0"),
    ],
    targets: [
        .target(
            name: "CYLSearchViewController",
            dependencies: [
                .product(name: "CollectionViewClassifyMenu", package: "CollectionViewClassifyMenu-Swift"),
                .product(name: "CYLAnimatedItem", package: "CYLTabBarController-Swift"),
                .product(name: "CYLBadge", package: "CYLTabBarController-Swift"),
                .product(name: "CYLTableViewPlaceHolder", package: "CYLTableViewPlaceHolder-Swift"),
                .product(name: "CYLDeallocBlockExecutor", package: "CYLDeallocBlockExecutor-Swift"),
            ],
            // The sources and the resource bundle sit in different folders (the podspec's layout), so the target is the
            // repository root with the sources and the resources named; everything else is excluded.
            path: ".",
            exclude: [
                "Sources/CYLBottomSearchBar", "CrossPlatform", "android", "harmonyos", "docs", "build", "scripts", "CYLSearchExample",
                "CYLSearchExampleTests", "CYLSearchExample.xcodeproj",
                "CYLSearchViewController", "Examples", "CYLSearchViewController.podspec",
                "CYLSearchViewController.base", "Resources/instructions.md", "Resources/Resources.base",
                "Sources/CYLSearchBar/instructions.md", "release-ram.ps1", "LICENSE", "README.md", "CHANGELOG.md",
                "AGENTS.md", "CLAUDE.md", "instructions.md", "release-ram.sh",
            ],
            sources: ["Sources/CYLSearchBar"],
            resources: [.copy("Resources/CYLSearchViewController.bundle")],
            linkerSettings: [
                .linkedFramework("UIKit"),
                .linkedLibrary("sqlite3"),
            ]
        ),
        .target(
            name: "CYLBottomSearchBar",
            dependencies: [
                "CYLSearchViewController",
                .product(name: "CYLTabBarController", package: "CYLTabBarController-Swift"),
                .product(name: "CYLUtilsKit", package: "CYLTabBarController-Swift"),
            ],
            path: "Sources/CYLBottomSearchBar"
        ),
    ],
    swiftLanguageModes: [.v5]
)
