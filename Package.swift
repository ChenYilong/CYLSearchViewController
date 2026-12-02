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
        .package(url: "https://github.com/ChenYilong/CollectionViewClassifyMenu.git", revision: "747505230a167bdfca41f4c6a4c78cdd9f553cd4"),
        .package(url: "https://github.com/ChenYilong/CYLTabBarController.git", revision: "09e923ae40b684ad41b21622d07c9f3ace01a705"),
        // Its Package.swift is on the branch feat/spm-core (pull request 43, not merged); the CocoaPods Podfile pins 3c196dd9 on
        // its master. Move this revision to its master once the pull request is merged.
        .package(url: "https://github.com/ChenYilong/CYLTableViewPlaceHolder.git", revision: "db7098f2fba5d4ab8bf39a2c3c8ac20d47d84dd5"),
        .package(url: "https://github.com/ChenYilong/CYLDeallocBlockExecutor.git", revision: "eab21d10f8e80ccee67e6e74271cd5bc6ff9a50e"),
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
