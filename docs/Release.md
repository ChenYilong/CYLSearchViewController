# Release of CYLSearchViewController

## Task (2026-12-02, owner): merge to master, tag, release script, publish, tell integrators

- Status: IN PROGRESS (2026-12-03). The owner merged pull request 11 into `master` himself on 2026-12-02 (merge commit `78496f2b`), so the screenshot history rewrite (force push of the branch) no longer applies: `master` holds those commits and is never rewritten. Release branch `release/0.1.0`.
- Prompt (verbatim): "合并到master 打tag ，复制cyltabbar里的脚本改造为本仓库的发布脚本，发布新版本。并通知集成方以版本方式依赖"
- Prompt (English): "Merge into master, create the tag, copy the script in CYLTabBarController and adapt it as this repository's release script, publish the new version, and tell the integrators to depend on it by version."
- Context: pull request 11 (`feat/harmonyos-parity`, 1423 commits, about 217k added lines) is the only open one; the merge score is 88/100 and gates G1, G2 and G4 are open (docs/merge-readiness-feat-harmonyos-parity.md). The owner's explicit order overrides those gates; it is recorded here with its date and prompt.

### Facts measured on 2026-12-02 (agent)

| Question | Result |
|:---|:---|
| Dependency pods of the podspec on CocoaPods trunk | `CollectionViewClassifyMenu`, `CYLAnimatedItem`, `CYLBadge`, `CYLUtils`: not on trunk (`pod trunk info` says no pod found). On trunk: `CYLTableViewPlaceHolder` 1.1.0 (whether it has the `Core` subspec is not checked), `CYLDeallocBlockExecutor` 1.4.0, `CYLTabBarController` 1.99.72. `CYLSearchViewController` itself: not on trunk. |
| So `pod trunk push` | blocked until those four pods are published. Until then: git tag plus GitHub Release, integrators use `:git => ..., :tag => '0.1.0'` and keep the dependency pins in their own Podfile. |
| SwiftPM `from:` on this package | expected to fail while ClassifyMenu, the tab bar and PlaceHolder are required by `revision:` (SwiftPM rule: a package required by version cannot depend on a revision-based package). Not yet tested here. |
| Tag name | `s.source` uses `:tag => s.version.to_s`, so the tag is exactly `0.1.0`, no `v` prefix, unless the CHANGELOG says another version. |

### Owner decision (2026-12-02, answer to the agent's question)

Question: merge and tag now, or rewrite the screenshot history first? Answer: "Rewrite first, then merge + tag". Reason: merging and tagging fixes the screenshot blobs into master; a later rewrite would break the tag and every pin on it (today's rewrites made tab bar `a707c1ff`, PlaceHolder `3c196dd9` and Dealloc `4276a6da` unfetchable).

### Owner approval (2026-12-02, second prompt)

- Prompt (verbatim): "同意开始截图迁移和历史重写\n 然后继续合并到master 打tag ，复制cyltabbar里的脚本改造为本仓库的发布脚本，发布新版本。并通知集成方以版本方式依赖"
- Prompt (English): "I agree to start the screenshot migration and the history rewrite. Then continue: merge to master, tag, copy the CYLTabBarController script and adapt it as this repository's release script, publish the new version, and tell the integrators to depend on it by version."
- Scope as written in docs/instructions/assets.md (force push of `feat/harmonyos-parity` only, `master` untouched).

### Plan

1. Release script: adapt the one in CYLDeallocBlockExecutor PR 46 (branch head `5da714b`, single podspec) or the tab bar's; dry run by default; steps: checks, tag, GitHub Release, trunk push only when the dependencies are on trunk.
2. Screenshot migration and history rewrite (docs/instructions/assets.md): upload the Windows images, rewrite links, history rewrite and force push with the owner-only safety steps.
3. Tell `windows/CYLSearchBarView` to stop pushing; merge with a merge commit (not squash or rebase: documents cite commit ids); watch master CI.
4. Tag `0.1.0`, GitHub Release, tell the integrators (search ChenYilong's Podfiles, Package.swift and pubspecs for this repository) and the Windows session (Android, HarmonyOS, mini program publish).

### DONE (2026-12-09; TODO 2026-12-02)

- Closed (2026-12-09, docs sweep): steps 1 to 4 are done: `scripts/release.sh`, pull request 11 merged (`78496f2b`), tag and GitHub
  Release `0.1.0` (2026-12-02) and later 0.1.1 to 0.1.4; SwiftPM by version works (below). No record of a 0.1.0 integrator notice; the
  2026-12-08 notice of the renamed packages (forwarded by the owner) asks integrators to move to the new names and versions.
- Everything above (0 of 4 done at the time of writing). Known defects: trunk and SwiftPM by version are blocked by the dependencies; the tab bar mirror decision (URL and revision) is open.

### CI check (2026-12-02)

- Test of the documents-only fix (docs/instructions/ci-cd.md, fifth request): this note was pushed as a documents-only commit on top of `9d36e7ba`, whose full run was still queued. Expected: the `Changes` job prints `Run the CI jobs: false` and all other jobs are skipped within a minute. Result (run 46861723111, 2026-12-02): the `Changes` job started within 5 seconds although run 46861653280 (`9d36e7ba`) was still in progress, so the workflow-level queue is gone. Its decision line: `Run the CI jobs: true (last green: 06bb8db0, before: 9d36e7ba, head: 413a9ae3)`. That is correct, not a bug: between the last green commit `06bb8db0` and this head lie two code commits (`5a474684` Package.swift, `9d36e7ba` workflow and scripts) whose runs have not finished, so the code is unverified and CI must run. A documents-only push on top of a green or documents-only-skipped commit is skipped (runs 46845000137 and 46850890361: 35 s and 31 s). Not observed yet: a documents-only push while a macOS run of the last code commit is still queued, which is skipped only once that run is green.

## Update 2026-12-03: third prompt, mirror, release script, tag (the order that applies now)

- Prompt (verbatim): "并为 CYLSearchViewController 以及 CYLSearchViewController-Swift(打标签、模仿cyltabbar 发布脚本 发布 ，完成cyltabbar spm瘦身 ... 通知所有集成方更新tag 版本号依赖 master为准"
- Prompt (English): "And for CYLSearchViewController and CYLSearchViewController-Swift: create the tag, publish with a release script modelled on CYLTabBarController's, completing the tab bar SPM slimming ... tell all integrators to update to the tag version dependency, master is the baseline."
- Done on branch `release/0.1.0` (from `master` at `78496f2b`): `scripts/release.sh` (checks, annotated tag, tag push; dry run by default), `.github/workflows/release.yml` (tag -> GitHub Release, optional mirror sync with the secret `SPM_MIRROR_TOKEN`), `scripts/sync-spm-mirror.sh` and `scripts/spm-mirror-README.md` (source mirror `ChenYilong/CYLSearchViewController-Swift`: `Package.swift`, `Sources/CYLSearchBar`, the resource bundle, `LICENSE`), CHANGELOG heading `## 0.1.0`.
- Order: (1) release pull request merged into `master`; (2) `scripts/release.sh 0.1.0` dry run, then `--apply`; (3) create the mirror repository, `scripts/sync-spm-mirror.sh master --tag 0.1.0`; (4) tell the integrators; (5) SPM by version after the tab bar round (below).
- Limit that stays: `Package.swift` of `0.1.0` requires ClassifyMenu, the PlaceHolder mirror and the tab bar by `revision:`. SwiftPM then rejects a version requirement on this package (a package that depends on a revision can itself be required only by branch or revision). CocoaPods integrators use `:git => 'https://github.com/ChenYilong/CYLSearchViewController.git', :tag => '0.1.0'`. SPM by version needs a later tag (0.1.1) after the tab bar round: tab bar `from: "1.100.0"` (tag on `CYLTabBarController-Swift`, 65c6160c), the PlaceHolder mirror at its new revision (bf21aaea), and a ClassifyMenu commit with the same tab bar requirement (ClassifyMenu waits for its owner).
- Measured (2026-12-03, cold cache, HTTP/1.1, all dependencies remote, PlaceHolder mirror 618e968f): `Examples/CYLSearchSPM` build ok, self-check OK, 16 min 40 s (was 36 min 41 s with a local PlaceHolder: the main PlaceHolder repository is 1.1 GB). `repositories/` (`du -sk`): ClassifyMenu 261 MB, Dealloc 40 MB, tab bar mirror 2.6 MB, PlaceHolder mirror 1.1 MB; cache 306 MB. ClassifyMenu is 85 % of the download.

### DONE (2026-12-09; TODO 2026-12-03)

- Closed (2026-12-09, docs sweep): the mirror `CYLSearchViewController-Swift` exists with tags 0.1.0 to 0.1.4; GitHub Releases 0.1.0
  to 0.1.4; 0.1.1 is SwiftPM by version (see "0.1.1" below). Integrator notice: as in the entry above.
- Release pull request merged (0 of 5 steps above done at the time of writing); mirror repository creation and first sync; tag `0.1.0`; GitHub Release; integrator notice; 0.1.1 for SPM by version.

### Dependency round for SPM by version (2026-12-03)

Required together: tab bar `from: "1.100.0"` (mirror `CYLTabBarController-Swift`, tag on 65c6160c), PlaceHolder mirror at its new revision (bf21aaea, by revision), a ClassifyMenu commit with the same tab bar requirement (waits for its owner). Dealloc: keep the direct dependency on the MAIN URL `CYLDeallocBlockExecutor` `from: "1.4.0"` in this round, because tab bar tag 1.100.0 still names the main URL (two Dealloc URLs in one graph give duplicate targets). Switch to `CYLDeallocBlockExecutor-Swift` `from: "1.4.0"` (package `CYLDeallocBlockExecutor-Swift`) only together with the next tab bar tag, whose Package.swift names it; the tab bar session owns that switch and announces it. Until then the 43 MB cold resolve measured by PlaceHolder stays.

### Owner prompts of 2026-12-03 (logged verbatim)

- Prompt (verbatim): "ClassifyMenu 1.0.0 已经创建供spm瘦身使用的镜像，请更新你的导入以支持spm瘦身https://github.com/ChenYilong/CollectionViewClassifyMenu-Swift"
- Prompt (English): "ClassifyMenu 1.0.0 has created the mirror for the SPM slimming; update your imports to support the SPM slimming: <the mirror URL>." Done: `Package.swift` names the mirror at fb76ff73 (tag 1.0.0) by `revision:` (docs/Swift-Package-Manager.md, Result 4).
- Prompt (verbatim): "检查你的iOS core 所依赖的子仓库 避免使用commit引用 总是使用最新版依赖，也就是不指定版本方式依赖。我们默认你所依赖的库都已发布。重点检查spec文件和spm文件"
- Prompt (English): "Check the sub-repositories your iOS core depends on: avoid commit references; always use the newest release of the dependencies, that is, depend on them without naming a version. Assume that every library you depend on is published. Check the spec file and the SPM file first." Done: the podspec names no dependency version; Podfiles use release tags (PlaceHolder stays on a commit: its tag 1.1.0 has no Core and Lottie subspecs); rule in docs/instructions/cyl-tabbar.md. Open: `from:` in `Package.swift` for ClassifyMenu-Swift and PlaceHolder-Swift needs their new tags (ClassifyMenu: tab bar `from: "1.100.1"`; PlaceHolder-Swift: tag with 2.0.0), then the one round: tab bar `from: "1.100.1"` (CYLTabBarController-Swift, d5c62923), `CYLDeallocBlockExecutor-Swift` `from: "1.4.0"`, PlaceHolder-Swift revision 020c3b4e until its tag.

### Update 2026-12-03 (evening): SPM by version is possible for 0.1.0

The four mirror tags exist (ClassifyMenu-Swift 1.0.1, tab bar mirror 1.100.1, PlaceHolder-Swift 2.0.0, Dealloc-Swift 1.4.0) and `Package.swift` uses `from:` for all of them (docs/Swift-Package-Manager.md, Result 5: cold build 1 min 47 s, cache 8.9 MB). The limit "SPM cannot require this package by version" above is lifted: tag `0.1.0` with `scripts/release.sh 0.1.0 --apply`, which also publishes and tags the mirror `CYLSearchViewController-Swift`. Integrators then use `.package(url: ".../CYLSearchViewController-Swift.git", from: "0.1.0")`, or in CocoaPods `:git` plus `:tag => '0.1.0'` together with the dependency pods that are not on the trunk (the block in README.md, "Swift Package Manager").

- Decision 2026-12-04 (agent, owner may overrule): no tag `0.1.1` now. `0.1.0` has `from: "1.100.1"`, which SwiftPM already resolves to the tab bar mirror 1.100.2, so the fix reaches consumers without a new tag; a tag is outward and permanent and costs a version-bump pull request plus a green macOS run. Revisit when CYLTableViewPlaceHolder gets its main-repository tag 2.0.0 (the last Podfile `:commit` goes away) or the next code change lands.

## Release checks without CocoaPods (2026-12-04)

`scripts/release.sh` and `release.yml` no longer read the podspec: the version is the `CHANGELOG.md` heading and the tag. The script also
checks the Flutter plugin's `Package.swift` (the mirror, `from:` not newer than the release). 0.1.1 is released with pull request 24's
script, before this change merges. TODO: proven only by the first release after the merge. Done (2026-12-09, docs sweep): 0.1.2, 0.1.3
  and 0.1.4 were released with this script from `master` (GitHub Releases of 2026-12-07 and 2026-12-08).

## 0.1.1 (2026-12-04): DONE (2026-12-09)

- Closed (2026-12-09, docs sweep): GitHub Release 0.1.1 (2026-12-07); mirror tag `0.1.1` exists and its `Package.swift` names the tab
  bar mirror `from: "1.100.2"`; a cold consumer (`exact: "0.1.1"`, `swift package --disable-dependency-cache resolve`, new scratch
  path, HTTP/1.1, this Mac, 2026-12-09) resolved in 827 s under load: CYLSearchViewController-Swift 0.1.1, CollectionViewClassifyMenu-Swift
  1.0.5, CYLTabBarController-Swift 1.101.2, CYLTableViewPlaceHolder-Swift 2.0.3, CYLDeallocBlockExecutor-Swift 1.5.2.

- Prompt (verbatim): "我已经添加SWIFT_MIRROR_TOKEN 请发布一个小版本，对镜像的库-Swift版本也发布一个对应版本，测试本仓库发布脚本的可行性。"
- Prompt (English): "I have added SWIFT_MIRROR_TOKEN. Release a small version, release the matching version of the -Swift mirror too, and test that
  this repository's release script works."
- Requirements: tag `0.1.1` here and on `CYLSearchViewController-Swift` through `scripts/release.sh`; the workflow uses the owner's
  secret name `SWIFT_MIRROR_TOKEN` (it read `SPM_MIRROR_TOKEN` before). This overrules the agent's earlier "no 0.1.1 now" note.
- Check after the release: GitHub Release; the mirror step of the workflow pushed (no missing-secret warning); the mirror tag's
  `Package.swift` names the tab bar from `1.100.2`; a cold consumer with `exact: "0.1.1"` resolves.

## One run tags both repositories (2026-12-06)

- Prompt (verbatim): "检查发布脚本，完成修复 打tag也需要自动给两端同打tag 避免出现类似这样的情况，记得我说的打tag是两个都要打 包含镜像 swift库：Hi, macOS/CYLSearchViewController: 任务记录已提交 (1edfa7e)。cyltabbar 已经有tag 1.100.5 tag ，但cyl tab bar 的 SwiftPM 镜像还没有 1.100.5 tag，"
- Prompt (English): "Check the release script and fix it: tagging must tag both sides automatically, to avoid cases like this one (the tab bar had tag 1.100.5 while its SwiftPM mirror did not yet). Remember: a tag goes on both, including the Swift mirror."
- Before: `scripts/release.sh` pushed the tag here first and then waited up to 5 minutes for the `Release` workflow to publish the mirror, so for that time only one side had the tag (longer when the run was queued); `--no-mirror` could skip the mirror.
- Now: mirror first (`scripts/sync-spm-mirror.sh master --tag <version>`), then this repository, then `ls-remote` on both. The machine that releases needs push access to the mirror. Always release with the script, never with `git tag` by hand.
- Rehearsed 2026-12-06 on throwaway local bare repositories with a stub `gh`: dry run made no tag; a mirror that refuses the push left no tag on either side; `--apply` left the tag on both. Not run against GitHub.
- Done (2026-12-09, docs sweep): 0.1.1 to 0.1.4 were tagged on both repositories by the script (mirror tags `0.1.1` to `0.1.4` and
  GitHub Releases exist).
- TODO (history): the first real release (`0.1.1`) is the first run against GitHub. If the push to this repository fails after the mirror was tagged, the script prints the one command to finish.

## Version floor: not below CYLTabBarController (2026-12-16)

- Owner's order: a release version must be at least the `s.version` on line 3 of CYLTabBarController's master podspec (`1.101.2` on 2026-12-16), on every platform. `scripts/release.sh` checks it first and `scripts/publish-platforms.sh` checks it again (the `Release` workflow step is written but not pushed: no `workflow` scope) (rules and test: docs/instructions/ci-cd.md, "Release version floor").
- So the pending `0.1.6` cannot be tagged any more: release `1.101.2` or higher (rename the CHANGELOG heading first). Registry versions only grow, so the owner confirms the number before `--apply`.
- 2026-12-28: the floor is now `1.110.0`, so `1.101.2` cannot be tagged either: the next release is `1.110.0` (owner's decision).
  It ships the git tag and the Swift mirror only. `PUB_DEV_ENABLED` is set to `false` and read back before `--apply`, and stays
  `false`; the Release run of this tag is never re-run.
- 2026-12-29: the owner skips 1.110.0, which was never tagged; the next release is `1.120.0` (the floor is CYLTabBarController
  1.120.0, so 1.110.1 cannot be tagged). The repository variable `PUB_DEV_ENABLED` was still `true`; it was set to `false` and read
  back on 2026-12-30.
- 2027-01-02: the owner orders a new version now. 0.1.6 is refused (below the floor, 1.130.0, and a podspec downgrade from 1.120.0), so the
  next release is `1.130.0` (the lowest version the floor allows; decided by the coordinator). Branch `chore/bump-1.130.0`, draft pull request
  (podspec, CHANGELOG and install lines at 1.130.0). The tag and the GitHub Release wait for the owner's word.

## The mirror also carries the agent skills and the Claude plugin (2026-12-16)

- `scripts/sync-spm-mirror.sh` now also archives `.agents/skills`, `docs/skills` and `.claude-plugin` (each only when the commit has it). Because `scripts/release.sh` and the `Release` workflow call it, **every release from the first one after this change also pushes the skills to the mirror**; the mirror clone grows from about 1.6 MB to about 4.5 MB (the skills are 2.9 MB, 2.5 MB of it the third-party `uikit` skill).
- The mirror tags `0.1.0` to `0.1.5` have no `.claude-plugin`, so `claude plugin marketplace add ChenYilong/CYLSearchViewController-Swift#0.1.5` cannot work. **Order:** merge the pull request that adds the plugin first, then tag the release (for example `0.1.6`): a tag created before the merge ships without the plugin.
- 2026-12-28: the first tag with `.claude-plugin` is `1.110.0`, not `0.1.6`.
- Flow, rules and the integrator commands: `docs/instructions/learn-codebase/README.md`, sections 8 to 10.
- TODO (UNVERIFIED): the first real sync with the skills, `claude plugin marketplace add` and install from the real mirror, and the `#<tag>` pin. Verify by running the commands of section 10 against the first tag that has `.claude-plugin`, then record the result in `docs/instructions/learn-codebase/notes/CHANGES.md`.
