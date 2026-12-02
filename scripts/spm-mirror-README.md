# CYLSearchViewController-Swift

Source mirror of [CYLSearchViewController](https://github.com/ChenYilong/CYLSearchViewController) for Swift Package Manager. It holds only `Package.swift`, `Sources/CYLSearchBar`, `Resources/CYLSearchViewController.bundle` and `LICENSE`, so a project that depends on it clones a few megabytes instead of the whole repository (Android, HarmonyOS, Flutter, React Native and the screenshot history stay in the source repository).

Mirror of the branch `@BRANCH@` at `@SHA@`. Every commit here is a copy of a commit that exists in the source repository: send issues and pull requests there, never here. Synced by `scripts/sync-spm-mirror.sh` of the source repository.

```swift
.package(url: "https://github.com/ChenYilong/CYLSearchViewController-Swift.git", from: "0.1.0")
```

Product: `CYLSearchViewController`. CocoaPods users take the podspec of the source repository instead. The package identity is the last component of the URL, `CYLSearchViewController-Swift`; the dependencies of `Package.swift` are pinned by revision (docs/Release.md of the source repository), so a version requirement on this package works only once they are tagged.
