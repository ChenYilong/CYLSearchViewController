# CYLSearchViewController-Swift

Source mirror of [CYLSearchViewController](https://github.com/ChenYilong/CYLSearchViewController) for Swift Package Manager. It holds `Package.swift`, `Sources/CYLSearchBar`, `Resources/CYLSearchViewController.bundle`, `LICENSE` and the agent skills (`.agents/skills/`, `.claude-plugin/`), so a project that depends on it clones a few megabytes instead of the whole repository (Android, HarmonyOS, Flutter, React Native and the screenshot history stay in the source repository).

Mirror of the branch `@BRANCH@` at `@SHA@`. Every commit here is a copy of a commit that exists in the source repository: send issues and pull requests there, never here. Synced by `scripts/sync-spm-mirror.sh` of the source repository.

```swift
.package(url: "https://github.com/ChenYilong/CYLSearchViewController-Swift.git", from: "0.1.0")
```

Product: `CYLSearchViewController`. CocoaPods users take the podspec of the source repository instead. The package identity is the last component of the URL, `CYLSearchViewController-Swift`; the dependencies of `Package.swift` are pinned by revision (docs/Release.md of the source repository), so a version requirement on this package works only once they are tagged.

## Integrate with the agent skills

The skills in `.agents/skills/` of a tag tell your coding agent how to integrate CYLSearchViewController and keep to its rules. Use the same tag for the library and the skills (the first tag that carries them is the first release after they were added).

1. **Install the skills (Claude Code):**

   ```sh
   claude plugin marketplace add ChenYilong/CYLSearchViewController-Swift#<a tag of this mirror>
   claude plugin install cylsearchviewcontroller-skills@cylsearchviewcontroller
   ```

   Restart the session. Other agents: copy `.agents/skills/` from the same tag into your project.
2. **Add the package** with the Swift snippet above, at the same tag, and set the app's deployment target to iOS 15 or later (Swift tools 6.1).
3. **Ask the agent**, naming the skill (Claude Code shows them as `/cylsearchviewcontroller-skills:<skill>`):

   | Task | Skill | Example request |
   | --- | --- | --- |
   | Find the public API for a search bar, search page, results or refresh | `cyl-api-map` | "Use cyl-api-map: which API shows the search page with its results?" |
   | Add a search field the way the library expects | `cyl-search-field` | "Use cyl-search-field to put the navigation-style search field into my navigation bar." |
   | Make the search screens usable with a screen reader and localized | `cyl-accessibility-i18n` | "Check the labels and localization of my search screen with cyl-accessibility-i18n." |
4. **Update:** when you move to a new tag of the library, move the skills with it: `claude plugin marketplace update cylsearchviewcontroller`, then `claude plugin update cylsearchviewcontroller-skills@cylsearchviewcontroller`.

The skills are guidance for an agent, written from reading the source (`docs/learn-codebase/` in the source repository); check what an agent does against the source repository's README.
