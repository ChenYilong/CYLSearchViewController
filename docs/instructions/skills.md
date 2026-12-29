# Skills (tag: `skills`)

Details of the `skills` tag of [AGENTS.md](../../AGENTS.md) and [instructions.md](../../instructions.md), moved here unchanged on 2026-11-22.

## Skills

WeChat DevTools Skills (<https://developers.weixin.qq.com/miniprogram/dev/devtools/Skills.html>): DONE
(2026-11-15). `wechatide-skill` ships with WeChat DevTools and is linked into the user skill folder
(`~/.claude/skills/wechatide-skill`); use it for every mini program build, run, automation and screenshot
(`CrossPlatform/wechat-miniprogram-cylsearch`). Notes for Windows: see `docs/miniprogram-api-alignment.md`.


`docs/instructions/skills` holds the skills (moved 2026-12-27); `.agents/skills` and `.claude/skills` only point there.

| Skill | Use it when |
|:---|:---|
| `cyl-tabbar-integration` | Adding or changing a `CYLTabBarController` in the example (configuration file, plus child view controller, latest commit) |
| `cyl-plus-button` | Writing or changing the plus button: configuration keys, title alignment, Liquid Glass limits |
| `cyl-new-project` | Creating or extending an example project |
| `cyl-api-map` | Finding the public API of `CYLTableViewPlaceHolder` and `CYLTabBarController` |
| `cyl-xcode-compat` | Touching the `.xcodeproj`, Podfile or deployment targets |
| `cyl-sub-repositories` | Adding or updating a sibling project as a sub-repository (CollectionViewClassifyMenu, CYLTableViewPlaceHolder): commit pin, core option, example, every platform |
| `cyl-license` | Any package published to a registry (CocoaPods, Maven/Gradle, npm, pub, ohpm): the MIT `LICENSE` inside its resource bundle, the manifest field, the check |
| `cyl-task-start` | Starting, scoring and finishing any task: check other sessions, `TODO` and branch at the top, the `docs/` entry with acceptance criteria, scoring until it passes, missing points as `TODO`s at the end; restarting a hung emulator |
| `cyl-docs` | Editing `README.md` or `docs/` |
| `cyl-search-integration` (in `docs/instructions/integrator-skills/`, linked from `docs/skills/`, for third parties) | Integrating the search page, tab bar, tag lists and placeholders into another app by SwiftPM; copy it into the app's skills folder |
| `cyl-verify` | Building, testing, running the simulator; real pointer input for scrolling and drag gestures |
| `cyl-ci-wait` | Waiting for a CI result (pushed commit, pull request check, workflow run): run the equivalent jobs locally meanwhile, compare, fix |
| `cyl-simulator-run` | Before running a simulator or emulator: the run rules; after the test or screenshot run, terminate the app and stop the simulator process at once, boot again when needed |
| `cyl-api-parity` | Comparing two platforms' APIs: the parity table (source API, description, target counterpart, `TODO` by default), its score, and the loop to 100 |
| `cyl-example-taglist` | A demo or example needs a table-view-like grouped list: show it as ClassifyMenu's tag list (sections, adaptive width, wrapping titles, 3-row fold whose control is the tail tag, icon only, long-press subtitle bubble) |
| `cyl-search-field` | Any search or text field in the core or an example, on any platform: `CYLSearchBarView` with the navigation field preset, never a system search bar |
| `cyl-resources` | Adding, changing, copying or comparing a core's images, icons or other resource files: iOS first, identical copies in every core, provenance, the check |
| `cyl-dark-mode` | Anything drawn in light and dark: placeholder art, icons, colors; art that is invisible or not tinted in dark mode |
| `cyl-fix-in-core` | Fixing any issue or bug: in the core (code published to a package registry) first; example-layer fixes only after asking, with the reason documented; the content below the search bar and its scrolling belong to the core |
| `cyl-naming` | Adding or renaming any type, function, member, constant or component: when `CYL` / `cyl_` is required, and the SonarCloud naming rules |
| `cyl-commit` | Writing any commit message: `git cz` style, English only, the author line, the checks before committing |
| `cyl-accessibility-i18n` | Screen readers and localization in any code; writing UI tests that find controls by their labels |
| `cyl-harmonyos-setup` | Preparing DevEco Studio and the HarmonyOS emulator: SDK paths, virtualization, Huawei ID, region `CN` in `country.region.xml` |
| `swift-api-design-guidelines`, `swift-language`, `swift-concurrency`, `swift-testing`, `swift-architecture`, `uikit`, `uikit-layouting` | Writing or translating Swift, and UIKit views, controllers and layout (third-party, pinned in `.agents/skills.json`) |
| `cyl-scripts` | Running, writing, changing or deleting any script: read the `scripts` tag file in full, check its registry first, keep scripts in `scripts/`, delete the script or register when, how and which parameters |

Every new integration rule updates, in the same change, `AGENTS.md`,
`instructions.md` and the affected skills.

## From the tag-format rules on `master` (pull request 18)

`docs/instructions/skills` holds the skills (moved 2026-12-27); `.agents/skills` and `.claude/skills` only point there.

| Skill | Use it when |
|:---|:---|
| `cyl-tabbar-integration` | Adding or changing a `CYLTabBarController` in the example (configuration file, plus child view controller, latest commit) |
| `cyl-plus-button` | Writing or changing the plus button: configuration keys, title alignment, Liquid Glass limits |
| `cyl-new-project` | Creating or extending an example project |
| `cyl-api-map` | Finding the public API of `CYLTableViewPlaceHolder` and `CYLTabBarController` |
| `cyl-xcode-compat` | Touching the `.xcodeproj`, Podfile or deployment targets |
| `cyl-docs` | Editing `README.md` or `docs/` |
| `cyl-verify` | Building, testing, running the simulator |

Every new integration rule updates, in the same change, `AGENTS.md`,
`instructions.md`, and the affected skills.

## Integrator skills and the Claude plugin (added 2026-12-16)

- `.claude-plugin/plugin.json` lists the **integrator-facing** skills one by one (`skills` is an array of directories: `./.agents/skills/<name>`, or `./docs/skills/<name>` for the third-party guide). Keep these two forms: in this repository they resolve through symlinks into `docs/instructions/skills` and `docs/instructions/integrator-skills`, but the mirror holds real folders at these paths and no `docs/instructions`, so repointed paths do not load there. Today: `cyl-search-integration`, `cyl-api-map`, `cyl-accessibility-i18n`. Every other skill in `.agents/skills` is maintainer process for this repository: it still reaches the mirror, but the plugin does not load it.
- **A new integrator skill is not exposed until its path is added to `plugin.json`**, in the same pull request as the skill. Check with `claude plugin validate .`: it must list exactly the intended skills. The skill table of the mirror README template (`scripts/spm-mirror-README.md`) must equal that list.
- `scripts/sync-spm-mirror.sh` publishes the skills of `docs/instructions/skills` and `docs/instructions/integrator-skills` (as `.agents/skills` and `docs/skills` in the mirror) and `.claude-plugin` (each only when the commit has it) and replaces everything else there; never edit the mirror by hand. The whole flow (edit, merge, sync, verify, install) is in sections 8 to 10 of [learn-codebase/README.md](learn-codebase/README.md).
- The split was decided on 2026-12-16 from the full skill texts (record: `docs/task-log.md`); the owner can change it.
