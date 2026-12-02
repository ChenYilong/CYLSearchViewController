// swift-tools-version:6.1
// Swift Package Manager manifest of the iOS core (CYLSearchBar). The CocoaPods podspec stays the main distribution; see
// README.md, "Swift Package Manager" for the limits.

import PackageDescription

// ClassifyMenu, the tab bar and CYLTableViewPlaceHolder are pinned by `revision:` as the Podfile pins them by `:commit`, and all three
// by their thin source mirrors (CollectionViewClassifyMenu-Swift 1.0.0, CYLTabBarController-Swift, CYLTableViewPlaceHolder-Swift), not the
// main repositories (261 MB and 1.1 GB for the first and the last). A package that depends on a revision can itself be required only by
// `branch:` or `revision:`. The tab bar is the mirror at 65c6160c (the commit that syncs CYLTabBarController 543073de; tag 1.100.0 is on it);
// the ClassifyMenu and PlaceHolder mirrors name the same URL and revision (SwiftPM allows one revision per package, and the URL is the
// identity). `traits: []` because this core uses no animation engine (tools version 6.1 is needed for that; the sources stay in the Swift 5
// language mode). CYLDeallocBlockExecutor has its tag 1.4.0 and the tab bar commit requires it as `from: "1.4.0"` on the main URL.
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
        // The thin source mirror of ClassifyMenu (tag 1.0.0, commit fb76ff73; the main repository is 261 MB), which names the same tab bar mirror
        // revision. It depends on a revision itself, so it can be required only by `revision:` (SwiftPM), not by `from:`.
        .package(url: "https://github.com/ChenYilong/CollectionViewClassifyMenu-Swift.git", revision: "fb76ff73b991e873433d647ea194a3b53e2ffcbc"),
        .package(url: "https://github.com/ChenYilong/CYLTabBarController-Swift.git", revision: "65c6160c24d3fe58b4c4ba5645d1471832d9eaca", traits: []),
        // The thin source mirror of CYLTableViewPlaceHolder (about 1 MB instead of 1.1 GB), branch feat/spm-mirror, made from PlaceHolder
        // PR 44 (610f72c8); it names the tab bar mirror at the same revision with `traits: []`, so the graph holds one tab bar package. It has no
        // tags and depends on a revision, so `revision:`.
        .package(url: "https://github.com/ChenYilong/CYLTableViewPlaceHolder-Swift.git", revision: "618e968f1cf7c3269b30644a5088e45b8d560a10"),
        .package(url: "https://github.com/ChenYilong/CYLDeallocBlockExecutor.git", from: "1.4.0"),
    ],
    targets: [
        .target(
            name: "CYLSearchViewController",
            dependencies: [
                .product(name: "CollectionViewClassifyMenu", package: "CollectionViewClassifyMenu-Swift"),
                .product(name: "CYLAnimatedItem", package: "CYLTabBarController-Swift"),
                .product(name: "CYLBadge", package: "CYLTabBarController-Swift"),
                .product(name: "CYLTableViewPlaceHolder", package: "CYLTableViewPlaceHolder-Swift"),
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
