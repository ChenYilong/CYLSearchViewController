# Release of CYLSearchViewController

## Task (2026-12-02, owner): merge to master, tag, release script, publish, tell integrators

- Status: TODO (waits for the screenshot history rewrite; see the order below).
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

### TODO

- Everything above (0 of 4 done). Known defects: trunk and SwiftPM by version are blocked by the dependencies; the tab bar mirror decision (URL and revision) is open.

### CI check (2026-12-02)

- Test of the documents-only fix (docs/instructions/ci-cd.md, fifth request): this note was pushed as a documents-only commit on top of `9d36e7ba`, whose full run was still queued. Expected: the `Changes` job prints `Run the CI jobs: false` and all other jobs are skipped within a minute. Result (run 46861723111, 2026-12-02): the `Changes` job started within 5 seconds although run 46861653280 (`9d36e7ba`) was still in progress, so the workflow-level queue is gone. Its decision line: `Run the CI jobs: true (last green: 06bb8db0, before: 9d36e7ba, head: 413a9ae3)`. That is correct, not a bug: between the last green commit `06bb8db0` and this head lie two code commits (`5a474684` Package.swift, `9d36e7ba` workflow and scripts) whose runs have not finished, so the code is unverified and CI must run. A documents-only push on top of a green or documents-only-skipped commit is skipped (runs 46845000137 and 46850890361: 35 s and 31 s). Not observed yet: a documents-only push while a macOS run of the last code commit is still queued, which is skipped only once that run is green.
