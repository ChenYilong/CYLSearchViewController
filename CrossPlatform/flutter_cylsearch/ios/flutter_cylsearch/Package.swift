// swift-tools-version: 6.1
// Swift Package Manager manifest of the plugin's iOS side; the podspec stays for apps that use CocoaPods.
// Dependencies are published releases by URL: Flutter symlinks plugin folders, so a relative path into this repository would not resolve.
// No animation traits here: an app that wants them names them in a package of its own.
import PackageDescription

let package = Package(
    name: "flutter_cylsearch",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        .library(name: "flutter-cylsearch", targets: ["flutter_cylsearch"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework"),
        .package(url: "https://github.com/ChenYilong/CYLSearchViewController-Swift.git", from: "0.1.0"),
        .package(url: "https://github.com/ChenYilong/CollectionViewClassifyMenu-Swift.git", from: "1.0.1"),
        .package(url: "https://github.com/ChenYilong/CYLTableViewPlaceHolder-Swift.git", from: "2.0.0"),
    ],
    targets: [
        .target(
            name: "flutter_cylsearch",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                .product(name: "CYLSearchViewController", package: "CYLSearchViewController-Swift"),
                .product(name: "CollectionViewClassifyMenu", package: "CollectionViewClassifyMenu-Swift"),
                .product(name: "CYLTableViewPlaceHolder", package: "CYLTableViewPlaceHolder-Swift"),
            ],
            resources: [.process("PrivacyInfo.xcprivacy")]
        )
    ],
    swiftLanguageModes: [.v5]
)
