// swift-tools-version:6.1
// Swift Package Manager manifest of the iOS core (CYLSearchBar). The CocoaPods podspec stays the main distribution; see
// README.md, "Swift Package Manager" for the limits.

import PackageDescription

// ClassifyMenu, the tab bar and CYLTableViewPlaceHolder are pinned by `revision:` as the Podfile pins them by `:commit`,
// because none of them has a release tag that carries the changes this core needs. A package that depends on a revision can itself
// be required only by `branch:` or `revision:`. The tab bar is the source mirror CYLTabBarController-Swift (about 2.7 MB instead of
// the main repository's 291 MB) at 65c6160c, the mirror commit that syncs CYLTabBarController 543073de; ClassifyMenu 1f18889e names the
// same URL and revision (SwiftPM allows one revision per package, and the URL is the identity). `traits: []` because this core uses no
// animation engine (tools version 6.1 is needed for that; the sources stay in the Swift 5 language mode). CYLDeallocBlockExecutor has its
// tag 1.4.0, and the tab bar commit requires it as `from: "1.4.0"`.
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
        .package(url: "https://github.com/ChenYilong/CollectionViewClassifyMenu.git", revision: "1f18889e1a3af59df81a510ef70db8b2bfeab820"),
        .package(url: "https://github.com/ChenYilong/CYLTabBarController-Swift.git", revision: "65c6160c24d3fe58b4c4ba5645d1471832d9eaca", traits: []),
        // Its Package.swift is on the branch feat/spm-core (pull request 43, not merged); the CocoaPods Podfile pins 97b6093b on
        // its master. Move this revision to its master once the pull request is merged. It still names the main tab bar repository
        // (ee8ed370), so a graph holds two tab bar packages until PlaceHolder moves to the mirror (docs/Swift-Package-Manager.md).
        .package(url: "https://github.com/ChenYilong/CYLTableViewPlaceHolder.git", revision: "a1bd423ae5b268a1973f540a36b215ed354bbb17"),
        .package(url: "https://github.com/ChenYilong/CYLDeallocBlockExecutor.git", from: "1.4.0"),
    ],
    targets: [
        .target(
            name: "CYLSearchViewController",
            dependencies: [
                .product(name: "CollectionViewClassifyMenu", package: "CollectionViewClassifyMenu"),
                .product(name: "CYLAnimatedItem", package: "CYLTabBarController-Swift"),
                .product(name: "CYLBadge", package: "CYLTabBarController-Swift"),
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
    ],
    swiftLanguageModes: [.v5]
)
