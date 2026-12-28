# Publishing the other platforms

iOS is published by the git tag: the SwiftPM source mirror `CYLSearchViewController-Swift` is tagged by `scripts/release.sh <version> --apply` and the `Release` workflow (`.github/workflows/release.yml`), with the repository secret `SWIFT_MIRROR_TOKEN`. This document does the same for the other platforms: one release tag publishes every registry, with a script `scripts/publish-platforms.sh` and a workflow `.github/workflows/publish-platforms.yml`. Both are modelled on CYLDeallocBlockExecutor's (`docs/Publishing-Platforms.md` on its branch `feat/platform-publish`); Both exist since 2026-12-07 (pull request 35): the Mini Program is wired (0.1.1 is on npm since 2026-12-07); Android is wired since pull request `feat/android-maven-central` and runs behind the repository variable `MAVEN_CENTRAL_ENABLED`; React Native only checks its prerequisites and stops (see "To build").

**Status (2026-12-07): nothing has been uploaded to any registry, and no publishing workflow exists here.** The environment `release` exists (created 2026-12-07 on this machine: required reviewer ChenYilong, deployment policies `master` and `[0-9]*.[0-9]*.[0-9]*`). Publishing, registering names and creating secrets are the owner's. Registry versions can never be replaced. The secret and environment names below are the same as in CYLDeallocBlockExecutor and CYLTabBarController, so one set of values serves all three repositories.

## What is published where

| Platform | Registry | Package (source folder) | Secrets |
| --- | --- | --- | --- |
| Android | Maven Central (Central Portal) | `io.github.chenyilong:cyl-search-view-controller` (`android/merged/cylsearch`) | 4, below |
| React Native | npm | `cyl-search-view-controller-react-native` (`CrossPlatform/react-native-cylsearch`) | none after the first publish (OIDC); `NPM_TOKEN` for the first one |
| Mini Program | npm | `cyl-search-view-controller-miniprogram` (`CrossPlatform/wechat-miniprogram-cylsearch`) | same as above |
| Flutter | pub.dev | `flutter_cylsearch` (`CrossPlatform/flutter_cylsearch`) | none (OIDC); the first version by hand |
| HarmonyOS | OpenHarmony third-party library center (ohpm) | HAR `cylsearch` (`harmonyos/cylsearch`) | none in CI: by hand (below) |
| iOS | SwiftPM tag and mirror | `CYLSearchViewController-Swift` | `SWIFT_MIRROR_TOKEN` (exists) |

"Gradle" users consume the Android package from Maven Central, so no Gradle key is needed: the Gradle Plugin Portal is only for Gradle plugins (keys `gradle.publish.key` and `gradle.publish.secret`), and this library is not one. CocoaPods trunk is read-only since 2026-12-02, and four of the podspec's dependencies were never on trunk (`docs/Release.md`), so CocoaPods users keep `:git` plus `:tag`.

**Coordinates (DONE 2026-12-07).** `android/merged/cylsearch/build.gradle.kts` publishes `io.github.chenyilong:cyl-search-view-controller` (renamed from `cylsearch` on 2026-12-08, see "Renaming the artifactIds"), version from `-PcylVersion` (the tag; default the podspec's `s.version`). With `-PcylPublish=true` (only `scripts/publish-android.sh` sets it) the three sibling modules become their Maven Central coordinates, at the versions of `android/merged/gradle.properties` (`cyl.classifymenu.maven`, `cyl.placeholder.maven`), so the POM and the Gradle module metadata name downloadable artifacts; development and CI keep the pinned source checkouts. Kotlin packages (`com.cyl.search`) stay. The Flutter plugin and the React Native module ask for `io.github.chenyilong:cyl-search-view-controller:0.1.3` (the next Android release; their examples substitute it with `android/merged`).

Names checked on 2026-12-07 (free means the registry answered 404): npm `cyl-search-view-controller-react-native` and `cyl-search-view-controller-miniprogram` free; pub.dev `flutter_cylsearch` free; Maven Central path `io/github/chenyilong/cylsearch/` free. The ohpm name `cylsearch` is UNVERIFIED (no public API). Repeat the check right before registering:

```
curl -s -o /dev/null -w '%{http_code}\n' https://registry.npmjs.org/react-native-cylsearch
curl -s -o /dev/null -w '%{http_code}\n' https://registry.npmjs.org/cyl-search-view-controller-miniprogram
curl -s -o /dev/null -w '%{http_code}\n' https://pub.dev/api/packages/flutter_cylsearch
curl -s -o /dev/null -w '%{http_code}\n' https://repo1.maven.org/maven2/io/github/chenyilong/cylsearch/
```

**Flutter package renamed (owner, 2026-12-08):** every ChenYilong Flutter package is the snake_case of its pod name, so the Flutter
package is `cyl_search_view_controller` from 0.1.3. pub.dev cannot rename: `flutter_cylsearch` (0.1.2 is its only version) is
discontinued with that replacement, and `cyl_search_view_controller` 0.1.3 is a new package (first version by hand, then automated
publishing). Only the strings that are the package name changed: `pubspec.yaml` `name:`, the `package:` imports, the iOS podspec and
the SwiftPM folder, package, product (`cyl-search-view-controller`) and target, `release.yml` (`PACKAGE`). The folder
`CrossPlatform/flutter_cylsearch`, the Kotlin package, the plugin classes, the channels and the example ids keep their names.

Names can be taken by anyone before you register: do it first. Note that the Mini Program package is named `cyl-search-view-controller-miniprogram` in its `package.json`, not `cyl-search…-wechat`; keep it.

## Dependencies that block the first publish

The non-iOS packages depend on the sibling libraries, which are not on the registries either:

- Android: `cylsearch` builds against CYLTabBarController, CollectionViewClassifyMenu and CYLTableViewPlaceHolder from pinned commits checked out into `.cyl-deps/` (`android/merged/settings.gradle.kts`), because "their Android libraries are not on Maven". A Maven POM cannot say "this git commit", so **`cylsearch` can only be published after those libraries are on Maven Central** (CYLTabBarController's `io.github.chenyilong:cyltabbarcontroller-*` 1.101.0 is validated on the Central Portal but not published yet: repo1 answers 404 on 2026-12-07). Until then a published `cylsearch` would have unresolvable dependencies.
- HarmonyOS: `harmonyos/cylsearch/oh-package.json5` uses `file:../vendor/...` dependencies; ohpm needs registry versions.
  The registry form of the utilities is `"cyl-utils": "1.101.2"` (the `version` of `vendor/cylutils`, 2026-12-25); ohpm
  answered with no versions for `cyl-utils`, `cyl-dealloc-block-executor` and `cyl-table-view-place-holder`, so they are
  published first.
- Android, the refresh library: Maven Central has `cyltableviewplaceholder` 0.1.0 only (read 2026-12-25), without
  `CYLRefreshTriggerMode`. A release of this core needs a newer `cyltableviewplaceholder` and `-refresh` built from
  `cyl.placeholder.commit` or later, and `cyl.placeholder.maven` set to it.
- Flutter, npm: same question for their `cyltabbar` and placeholder dependencies (`docs/todo/20261201/...`, decision 5: "declared unpublished" is still allowed).

This is the owner decision 3 below.

### Sibling status (2026-12-07, answers of the sibling sessions)

| Sibling | Packages this repository needs | Status |
| --- | --- | --- |
| CYLTabBarController (PR 832, 1.100.7) | Maven `io.github.chenyilong:cyltabbarcontroller-*` (utils, badge, animateditem, cyltabbarcontroller, pages); pub.dev `flutter_cyltabbar` | Secrets set; npm `react-native-cyltabbar` and pub.dev `flutter_cyltabbar` 1.101.0 live. Maven 1.101.0 VALIDATED, waiting for the owner's Publish (deployment `8de1f4cd-ac33-463d-84c8-5e002597dda4`). Blocks every Android package below. |
| CYLTableViewPlaceHolder (PR 54) | npm `cyl-placeholder-miniprogram` 0.2.0 | Not live; needs no unpublished package (dry run 191 files, `npm test` 106/106). Waits for the owner to move `docs/todo/20261207/publish-platforms.yml` into `.github/workflows/` and create the environment `release`. |
| CollectionViewClassifyMenu (PR 60) | npm `cyl-tag-list-miniprogram` 1.0.2; Maven `io.github.chenyilong:classifymenu` 1.0.2 | npm: not live, needs no tab bar (dry run passes); same workflow and environment step as PlaceHolder, then tag `1.0.2`. Maven: blocked by the tab bar. |

So the mini program is the one platform that can ship before the tab bar: PlaceHolder 0.2.0 and ClassifyMenu 1.0.2 on npm, then `cyl-search-view-controller-miniprogram`. Its peer ranges are `^0.2.0` and `^1.0.2` (they were `^0.1.0`, which matches neither).

## Secrets to create in GitHub

Put the secrets in the repository (Settings > Secrets and variables > Actions) or in the environment `release`: a job with `environment: release` sees both, so secrets already set at repository level need no change. The environment (Settings > Environments, yourself as required reviewer; GitHub creates it on the first run if it is missing) only adds an approval step before the irreversible uploads. Add a tag ruleset (Settings > Rules) so that only you can create `x.y.z` tags.

| Secret | What | Needed for |
| --- | --- | --- |
| `MAVEN_CENTRAL_USERNAME` | Central Portal user token, username half | Android |
| `MAVEN_CENTRAL_PASSWORD` | Central Portal user token, password half | Android |
| `SIGNING_KEY` | armored private PGP key (`gpg --armor --export-secret-keys <id>`) | Android |
| `SIGNING_PASSWORD` | the key's passphrase | Android |
| `NPM_TOKEN` | npm granular access token, read and write, bypassing 2FA | npm, until a trusted publisher exists |
| `SWIFT_MIRROR_TOKEN` | exists already | iOS mirror |

Nothing else: pub.dev and npm (after the first publish) use GitHub's OIDC token (the jobs have `id-token: write`). The names are identical in CYLTabBarController and CYLDeallocBlockExecutor: the Maven token and the signing key are per account, not per repository, so reuse the same values. A GitHub secret can only be written, never read back, so export the key again from the computer that holds it.

**The signing pair is required for Maven Central.** Central refuses a deployment in which any file lacks a PGP signature (`.asc`); the user token only says who uploads. Without `SIGNING_KEY` or `SIGNING_PASSWORD` the Android job stops before the upload and names the missing secret. On the computer that published CYLTabBarController:

- `gpg --list-secret-keys --keyid-format long`: the 16 characters after `sec   rsa4096/` are `<KEY_ID>`.
- `gpg --armor --export-secret-keys <KEY_ID> | pbcopy`, then paste into the GitHub secret `SIGNING_KEY` (do not commit it, do not print it); the key's passphrase is `SIGNING_PASSWORD`.
- `gpg --keyserver hkps://keyserver.ubuntu.com --send-keys <KEY_ID>`: Central verifies the signatures against the public key on a keyserver (`hkps://` uses port 443; plain `keyserver.ubuntu.com` uses 11371, which many networks block; or paste `gpg --armor --export <KEY_ID>` at https://keyserver.ubuntu.com/#submitKey).

CI has no gpg keyring: Gradle signs in memory with the two secrets (`ORG_GRADLE_PROJECT_signingInMemoryKey`, set from `SIGNING_KEY`), and every file of the deployment (aar, pom, sources, javadoc) needs its own `.asc`. If no computer has the key, make one once: `gpg --full-generate-key`, kind `1` (RSA and RSA), size `4096`, valid `2y`, real name `ChenYilong` with your GitHub no-reply address, a strong non-empty passphrase; the full walk-through is in CYLDeallocBlockExecutor's `docs/Publishing-Platforms.md`.

## Registration, per platform

### Maven Central (Android)
CYLTabBarController already publishes under `io.github.chenyilong` with the same secret names (`MAVEN_CENTRAL_USERNAME`, `MAVEN_CENTRAL_PASSWORD`, `SIGNING_KEY`, `SIGNING_PASSWORD`; its `scripts/publish-android.sh`). If its namespace, token and key are set up, reuse them. Otherwise:
1. Sign in at https://central.sonatype.com with your GitHub account. Namespaces > add `io.github.chenyilong`; Central shows a verification key: create the public repository it names under your GitHub account, press Verify, then delete the repository.
2. Account > Generate User Token: the two values are `MAVEN_CENTRAL_USERNAME` and `MAVEN_CENTRAL_PASSWORD`.
3. Make a signing key as above.
4. The first upload uses `publishingType=USER_MANAGED`: the deployment waits in the Portal until you press Publish (`CENTRAL_PUBLISHING_TYPE=AUTOMATIC` changes it after you trust the flow). Source: https://central.sonatype.org/publish/publish-portal-api/.

### npm (React Native, Mini Program)
1. Create an npm account and enable 2FA; add a granular token (packages: read and write) as `NPM_TOKEN`.
2. First release: the package does not exist yet, so a trusted publisher cannot be configured. The workflow publishes with `NPM_TOKEN`.
3. After the first publish, on npmjs.com > the package > Settings > Trusted Publisher: GitHub Actions, user `ChenYilong`, repository `CYLSearchViewController`, workflow file `publish-platforms.yml`, environment `release`. Then delete `NPM_TOKEN`. The configuration expires if no publish succeeds within 2 days. Needs npm 11.5.1 or later and Node 22.14 or later (the job uses Node 24), GitHub-hosted runners, and `repository.url` equal to the GitHub repository (both `package.json` files already say `git+https://github.com/ChenYilong/CYLSearchViewController.git`; the Mini Program one also has `directory`, the React Native one does not: add it). Source: https://docs.npmjs.com/trusted-publishers. Do not give `actions/setup-node` a `registry-url`: it sets `NODE_AUTH_TOKEN` and defeats the OIDC login.
4. The script publishes from a temporary copy: version from the tag. React Native's `files` already lists `lib`, which only exists after `yarn prepare` (bob build): the script must build it first. Mini Program: `files` is `src`, `README.md`, `LICENSE`.

### pub.dev (Flutter)
1. pub.dev only accepts automated publishing for a package that already exists, so the first version is published by hand, as CYLTabBarController does for `flutter_cyltabbar`: `cd CrossPlatform/flutter_cylsearch && dart pub publish --dry-run`, then `dart pub publish` (signs in with the owner's Google account). Rule: docs/instructions/ci-cd.md, 2026-12-07.
2. On the package page > Admin > Automated publishing: enable GitHub Actions, repository `ChenYilong/CYLSearchViewController`, tag pattern `{{version}}` (our tags are bare `x.y.z`), and leave "require environment" off (owner, 2026-12-07). `release.yml` publishes on a version tag only when the variable `PUB_DEV_ENABLED` is `true` (job `pub-dev`). `PUB_DEV_ENABLED` is false from the 1.110.0 release; setting it back to true is the owner's decision after the Android and Flutter pin TODO is closed (`docs/task-log.md`); never set it in a session on your own. Source: https://dart.dev/go/automated-publishing. Anyone who can push a matching tag can publish: keep the tag ruleset.
3. **Not plain Dart:** unlike CYLDeallocBlockExecutor's package, `cyl_search_view_controller` (folder `CrossPlatform/flutter_cylsearch`) has `ios/` and `android/` code, and its `ios/cyl_search_view_controller.podspec` uses a local pod (`:path`) while the example pins commits. The published tarball must resolve `CYLSearchViewController` from the tag (`CYLSearchViewController-Swift`), and the Android side from Maven Central. `pubspec.yaml` has no `repository`, `license` or `publish_to` check yet: `flutter pub publish --dry-run` shows what is missing.

### HarmonyOS (ohpm)
No CI step: the HAR is built with DevEco Studio and `ohpm publish` asks for the private key's passphrase interactively, and no non-interactive way is documented. By hand, once per release: register at the OpenHarmony third-party library center, `ssh-keygen -m PEM -t RSA -b 4096` (the passphrase must not be empty), upload the public key in the personal center, `ohpm config set key_path <private key>`, `ohpm config set publish_id <id>`, build the HAR from `harmonyos/cylsearch`, set its version, `ohpm publish <har>`; a manual review follows. UNVERIFIED here: no DevEco or ohpm on this machine.

## Release order

1. **Decide** the owner decisions below, in particular what is published at all.
2. **Build the script and the workflow** (see "To build") on a branch, and add `.github/workflows/publish-platforms.yml` with GitHub's "Add file" if the agent session cannot push workflow files. A tag push runs the workflow file of the tagged commit, so it must be in the commit that is tagged.
3. **Secrets and registrations** as above. Maven needs all four secrets; npm needs `NPM_TOKEN` for the first publish.
4. **CI green** on the pull request, then merge it (a merge commit, as in `docs/Release.md`).
5. **Tag:** `scripts/release.sh <version> --apply`: it tags the Swift mirror first and this repository second, and the tag push starts `release.yml` (iOS) and `publish-platforms.yml` (the other platforms, behind the `release` approval). `release.yml` requires a `## <version>` heading in `CHANGELOG.md` and the tag on `master`.
6. **Read the run.** Maven Central: the deployment waits in the Portal (`USER_MANAGED`); press Publish after it shows VALIDATED. npm: when the first publish worked, configure the trusted publisher and delete `NPM_TOKEN`. pub.dev: publish the first version by hand before the workflow can. HarmonyOS: by hand.
7. **A failed platform** is repaired by running the workflow again with the same tag (Actions > Publish platforms > Run workflow): platforms that already have the version print "already published" and are skipped.
8. **Afterwards:** the usage documents of each platform get their install lines, and `README.md` names the coordinates.

## To build

| File | What |
| --- | --- |
| `scripts/publish-platforms.sh` | DONE (2026-12-07) for `mini-program`: stages `src` with the tag's version, checks that the peer ranges exist on npm, `npm pack --dry-run`, then publishes (OIDC, or `NPM_TOKEN` for the first upload). `--publish` needs the tag on this repository and the mirror. `android`: DONE, checks the exact `.pom` of each sibling version on repo1, then `scripts/publish-android.sh` (staging in a dry run, `central` with `--publish`). `react-native`: TODO, lists the missing dependencies (now including `cylsearch` on Maven) and stops (the upload is not wired). `harmonyos` prints the manual steps. pub.dev is not here: `release.yml`, job `pub-dev`. |
| `.github/workflows/publish-platforms.yml` | DONE (2026-12-07): tag push and `workflow_dispatch` (input `tag`); job `npm (Mini Program)` in the environment `release`, `id-token: write`, Node 24; job `Maven Central (Android)`, environment `release`, Java 17, the four Maven secrets, only when the variable `MAVEN_CENTRAL_ENABLED` is `true` (set it once the siblings are on repo1: `gh variable set MAVEN_CENTRAL_ENABLED --body true`). React Native is added when its upload is wired. |
| Gradle and `scripts/publish-android.sh` | DONE (2026-12-07): group `io.github.chenyilong`, version from the tag, javadoc jar (`docs/android-api-alignment.md`, as CYLTabBarController), full POM (licenses, developer, scm), in-memory signing from `SIGNING_KEY`, a `staging` repository zipped into the Central Portal bundle, upload `USER_MANAGED` (the owner presses Publish on central.sonatype.com). Adapted from CYLTabBarController's `scripts/publish-android.sh`. TODO: a real staging run needs the siblings on Maven Central (`-PcylPublish=true` downloads them); not run yet. |

**Dry run on 2026-12-07 (`bash scripts/publish-platforms.sh <platform> 0.1.1`):** mini program 93 files, 121.5 kB, would stop on `npm:cyl-placeholder-miniprogram@^0.2.0` (not on npm yet); Android and React Native would stop on the three Maven libraries (tab bar animated item, `classifymenu`, `cyltableviewplaceholder`), the group rename and `react-native-cyltabbar`. `--publish` without a tag stops: this repository has tag `0.1.0` only (`0.1.1` has a CHANGELOG heading but no tag).

## Run it

```
bash scripts/publish-platforms.sh <mini-program|android|react-native|all|harmonyos> <x.y.z>   # dry run, uploads nothing
bash scripts/publish-platforms.sh <platform> <x.y.z> --publish                                         # needs the tag on origin and the secrets
```

## What was checked

Nothing was run for this document (2026-12-07): it is written from the files on `master` (`package.json` of both npm packages, `pubspec.yaml`, `android/merged/cylsearch/build.gradle.kts`, `harmonyos/cylsearch/oh-package.json5`, `release.yml`, `docs/Release.md`) and from CYLDeallocBlockExecutor's document. The four registry names were checked with `curl` on 2026-12-07 (all 404). **UNVERIFIED:** the ohpm name, the Maven group change, signing, the first publishes of npm, pub.dev and Central, the script and the workflow (they do not exist), and everything under HarmonyOS.

## Owner decisions

1. The names above (`cyl-search-view-controller-react-native`, `cyl-search-view-controller-miniprogram`, `flutter_cylsearch`, `cylsearch`, Maven group `io.github.chenyilong`). Changing one after the first publish is impossible.
2. The version number of the first publish (`CHANGELOG.md` is at 0.1.1; every platform package still says 0.1.0: they must follow the tag).
3. Which platforms are published now and which are declared unpublished until their sibling libraries (CYLTabBarController, CollectionViewClassifyMenu, CYLTableViewPlaceHolder) are on the registries.
4. Default, unless you overrule it: the non-iOS packages are published without a device check (emulator and simulator only, see `docs/todo/20261201/...`, R9); the tag, the merge and the `release` approval are the gate.

## Android release chain (2026-12-07)

The Android package can only go out after its siblings, in this order. Each Central deployment is `USER_MANAGED`: the owner presses Publish on https://central.sonatype.com/publishing/deployments, then repo1 serves it after about 10 to 30 minutes.

| Step | Owner of the step | State on 2026-12-07 |
|:---|:---|:---|
| 1. CYLTabBarController `cyltabbarcontroller-*` 1.101.0 | owner's Publish click | VALIDATED, not published (run 47772554138); repo1 404 |
| 2. CollectionViewClassifyMenu `classifymenu` 1.0.4 (owner's choice; 1.0.3 keeps the 1.100.6 pin and stays off Central) | its session: pin `cyltabbarcontroller-animateditem` to 1.101.0 in a pull request, tag 1.0.4, publish | blocked on step 1 |
| 3. CYLTableViewPlaceHolder `cyltableviewplaceholder`, `-refresh` 0.1.0 | its session: Central upload wired (its pull request 57, `scripts/publish-android.sh`, staging bundle 50 files); move the tab bar pin (1.100.6 at `538de076`) to 1.101.0, owner approves the release | blocked on step 1 |
| 4. This repository `cyl-search-view-controller` (was `cylsearch`) | set `cyl.*.maven` to the versions of steps 2 and 3, bump the Flutter and React Native references, `gh variable set MAVEN_CENTRAL_ENABLED --body true`, release the next tag | wired, waiting for steps 1 to 3 |
| 5. Flutter `cyl_search_view_controller` (was `flutter_cylsearch`), React Native `cyl-search-view-controller-react-native` | this repository | wait for step 4 (owner's decision for Flutter, 2026-12-07) |


**JitPack, a transitive repository (checked 2026-12-07).** `cyltabbarcontroller-utils` 1.101.0 depends on `com.github.ChenYilong.CYLDeallocBlockExecutor:cyl-dealloc-block-executor-core:1.4.0` (CYLTabBarController `Example-Android/gradle/libs.versions.toml`), which is only on JitPack (repo1 404 for `io.github.chenyilong:cyldeallocblockexecutor`). Until CYLDeallocBlockExecutor is on Maven Central, an app that uses `io.github.chenyilong:cylsearch` (through `classifymenu` and `cyltableviewplaceholder`, which pull in the tab bar artifacts) also needs `maven("https://jitpack.io")` in its repositories. Say so in the Android install notes of the release.

## Renaming the artifactIds (2026-12-08)

Owner's order: naming consistency. The artifactId is the kebab-case of the iOS pod name, `cyl-` prepended when the pod name lacks
CYL. Maven Central cannot rename or delete a component ("Once a component has been released and published to the Central
Repository, it cannot be altered", https://central.sonatype.com/faq/can-i-change-a-component/ ), so each renamed library is a new
coordinate under the same groupId `io.github.chenyilong`; the old one stays on Central and gets no relocation POM.

| Library | Old artifactId | New artifactId | On Central (2026-12-08) |
|:---|:---|:---|:---|
| CYLTabBarController | `cyltabbarcontroller-utils`, `-badge`, `-animateditem`, `cyltabbarcontroller`, `-pages` | `cyl-utils`, `cyl-badge`, `cyl-animated-item`, `cyl-tab-bar-controller`, `cyl-tab-bar-controller-pages` | new: 404; old animateditem: 200 |
| CollectionViewClassifyMenu | `classifymenu` | `cyl-collection-view-classify-menu` | new: 404; old: 200 |
| CYLTableViewPlaceHolder | `cyltableviewplaceholder`, `-refresh` | `cyl-table-view-place-holder`, `-refresh` | new: 404; old: 200 |
| This repository | `cylsearch` | `cyl-search-view-controller` | new: 404 (first version `0.1.3`); old: 200 (`0.1.2`) |
| CYLDeallocBlockExecutor | `cyl-dealloc-block-executor-*` | unchanged | |

**Gate.** This repository's POM and the Flutter and React Native Android halves change in two steps:

1. Now (DONE as code, UNVERIFIED): the library's own artifactId, the Flutter and React Native dependency strings and the dependency
   substitution rules for `cyl-search-view-controller`, `scripts/publish-android.sh` (bundle names, own artifactId in the POM, no mix
   of old and new sibling names) and `scripts/publish-platforms.sh` (skip URL and the sibling check for the new own coordinate).
2. Later (TODO, blocked): the dependencies `classifymenu`, `cyltableviewplaceholder` and `cyltableviewplaceholder-refresh`, the
   `cyltabbarcontroller-*` substitution rules in `android/merged/build.gradle.kts` and the two Gradle examples, the sibling checks
   (`android_prerequisites`) in `scripts/publish-platforms.sh`, and the README line about `cyltabbarcontroller-animateditem` switch
   to the new names only when `sh scripts/check-maven-gate.sh` prints `live` for every line (each
   `https://repo1.maven.org/maven2/io/github/chenyilong/<new>/maven-metadata.xml` answers 200). Never mix old and new names: a
   consumer would get the same classes twice. A substitution rule that names an artifact the dependency graph no longer asks for
   fails silently, so each rule changes in the same commit as the dependency it replaces.

What does not change: the groupId, the Gradle module names (`:cylsearch`, `:classifymenu`, `:placeholder`, `:cylanimateditem`,
`:cylbadge`), the Kotlin packages (`com.cyl.search`), the namespaces and every line of code. So the pattern
`cylsearch[":]|classifymenu[":]|...` still matches module paths such as `:cylsearch:testDebugUnitTest`; the acceptance check looks
for Maven coordinates (`io.github.chenyilong:<old>`) instead.
