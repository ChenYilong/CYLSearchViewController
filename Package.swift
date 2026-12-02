// swift-tools-version:5.9
// Swift Package Manager manifest of the iOS core (CYLSearchBar). The CocoaPods podspec stays the main distribution; see
// README.md, "Swift Package Manager" for the limits.

import PackageDescription

// Every dependency is pinned by `revision:` as the Podfile pins it by `:commit`, because none of them has a release tag that
// carries the changes this core needs. A package that depends on a revision can itself be required only by `branch:` or
// `revision:`; the app requires CYLTabBarController at the same revision (SwiftPM allows one revision per package).
let package = Package(
    name: "CYLSearchViewController",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v15),
    ],
    products: [
        .library(name: "CYLSearchViewController", targets: ["CYLSearchViewController"]),
    ],
    dependencies: [
        .package(url: "https://github.com/ChenYilong/CollectionViewClassifyMenu.git", revision: "f92e79e1f2917b294e83c6a8ffc38eebb52a487f"),
        .package(url: "https://github.com/ChenYilong/CYLTabBarController.git", revision: "09e923ae40b684ad41b21622d07c9f3ace01a705"),
        // Its Package.swift is on the branch feat/spm-core (pull request 43, not merged); the CocoaPods Podfile pins 97b6093b on
        // its master. Move this revision to its master once the pull request is merged.
        .package(url: "https://github.com/ChenYilong/CYLTableViewPlaceHolder.git", revision: "b485f23c06809f18920a2a1015b753c78fc61ea7"),
        .package(url: "https://github.com/ChenYilong/CYLDeallocBlockExecutor.git", revision: "d8d1470a39b78c24d7ecfd068d1457730ecfa833"),
    ],
    targets: [
        .target(
            name: "CYLSearchViewController",
            dependencies: [
                .product(name: "CollectionViewClassifyMenu", package: "CollectionViewClassifyMenu"),
                .product(name: "CYLAnimatedItem", package: "CYLTabBarController"),
                .product(name: "CYLBadge", package: "CYLTabBarController"),
                .product(name: "CYLTableViewPlaceHolder", package: "CYLTableViewPlaceHolder"),
                .product(name: "CYLDeallocBlockExecutor", package: "CYLDeallocBlockExecutor"),
            ],
            // The sources and the resource bundle sit in different folders (the podspec's layout), so the target is the
            // repository root with the sources and the resources named; everything else is excluded.
            path: ".",
            exclude: [
                "Pods", "CrossPlatform", "android", "harmonyos", "docs", "build", "scripts", "CYLSearchExample",
                "CYLSearchExampleTests", "CYLSearchExample.xcodeproj", "CYLSearchExample.xcworkspace",
                "CYLSearchViewController", "Examples", "Podfile", "Podfile.lock", "CYLSearchViewController.podspec",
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
    ]
)
