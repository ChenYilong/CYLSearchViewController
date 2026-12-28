# CYLSearchViewController-Swift

Source mirror of [CYLSearchViewController](https://github.com/ChenYilong/CYLSearchViewController) for Swift Package Manager. It holds `Package.swift`, `Sources/CYLSearchBar`, `Sources/CYLBottomSearchBar`, `Resources/CYLSearchViewController.bundle` and `LICENSE`, plus the agent skills (`.agents/skills`, `docs/skills`) and the Claude plugin manifests (`.claude-plugin`), so a project that depends on it clones a few megabytes instead of the whole repository (Android, HarmonyOS, Flutter, React Native and the screenshot history stay in the source repository).

Mirror of the branch `@BRANCH@` at `@SHA@`. Every commit here is a copy of a commit that exists in the source repository: send issues and pull requests there, never here. Synced by `scripts/sync-spm-mirror.sh` of the source repository; never edit this repository by hand, the next sync deletes it.

```swift
.package(url: "https://github.com/ChenYilong/CYLSearchViewController-Swift.git", from: "1.110.0")
```

Products: `CYLSearchViewController`, and `CYLBottomSearchBar` for the BottomSearchBar style (the core plus CYLTabBarController; `import` both modules). CocoaPods users take the podspec of the source repository instead. The package identity is the last component of the URL, `CYLSearchViewController-Swift`; the dependencies of `Package.swift` are thin mirrors required by version (`from:`), never by revision (`scripts/release.sh` forbids a revision pin; docs/Release.md of the source repository).

## Integrate with the agent skills

Requirements (read from `Package.swift`): iOS 15.0 or later, Swift tools 6.1 or later (Xcode with Swift 6.1). Replace `<tag>` below by the newest tag of this repository (`git ls-remote --tags https://github.com/ChenYilong/CYLSearchViewController-Swift.git`); this page was generated for `@TAG@`. Only a tag that was synced after the plugin manifests were added has `.claude-plugin`; an older tag has no skills.

1. Add the package at the same tag: in Xcode, File > Add Package Dependencies, paste the URL above and choose "Exact Version" `<tag>`; or in a manifest `.package(url: "https://github.com/ChenYilong/CYLSearchViewController-Swift.git", exact: "<tag>")`.
2. Install the skills as a Claude Code plugin pinned to the same tag:

```sh
claude plugin marketplace add ChenYilong/CYLSearchViewController-Swift#<tag>
claude plugin install cylsearchviewcontroller-skills@cylsearchviewcontroller
claude plugin list
```

   Without the plugin, copy `.agents/skills` (and `docs/skills/cyl-search-integration`) from the same tag into `.agents/skills` or `.claude/skills` of your app.
3. Ask for what you need. The skills appear as `/cylsearchviewcontroller-skills:<skill>`:

| Skill | Use it for | Example request |
|:---|:---|:---|
| `cyl-search-integration` | Adding the search page, tab bar, tag lists and placeholders to an iOS app (Swift, UIKit, iOS 15+) by Swift Package Manager | "Use the cyl-search-integration skill to add a search page and a tab bar to my app." |
| `cyl-api-map` | Finding the public API of the core (`CYLSearchBarView`, `CYLSearchView`, results, pull-to-refresh, placeholders) | "Use the cyl-api-map skill to find the exact API to show a search page with suggestions and pull-to-refresh." |
| `cyl-accessibility-i18n` | Screen readers, localization and finding controls by their labels | "Use the cyl-accessibility-i18n skill to check that every control in my search page has an accessibility label and a localized title." |

   What the agent should do for `cyl-search-integration`: add this package (product `CYLSearchViewController`) and its companion packages, import the module where the search page lives, register the pages and the tab bar configuration, and build for a simulator. Check the result yourself: open the search page, type a query, tap a suggestion, and switch the device to dark mode and to a second language. Each skill names the commit it was checked against; a skill much older than your tag is a hint to trust the code instead.

4. Update and remove:

```sh
claude plugin marketplace update cylsearchviewcontroller
claude plugin update cylsearchviewcontroller-skills@cylsearchviewcontroller
claude plugin uninstall cylsearchviewcontroller-skills@cylsearchviewcontroller
```

The other skills in `.agents/skills` (commit, CI, session, release, example-app and third-party Swift and UIKit skills) are maintainer material for the source repository: they are in this repository but the plugin does not load them.
