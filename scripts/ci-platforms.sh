#!/bin/bash
# The checks of the platforms other than iOS, one job of .github/workflows/platforms.yml each; the same command runs locally
# (docs/instructions/ci-cd.md, "Linux jobs for the other platforms").
#
#   bash scripts/ci-platforms.sh harmonyos      # logic and text checks on the host: no SDK, no HAP build
#   bash scripts/ci-platforms.sh android        # example debug build, unit tests of :app and :cylsearch (JDK 17, Android SDK)
#   bash scripts/ci-platforms.sh flutter        # analyze and test the plugin, its example and the bottom bar add-on (JDK 17)
#   bash scripts/ci-platforms.sh react-native   # immutable install without lifecycle scripts, lint, types, tests, package build
#   bash scripts/ci-platforms.sh miniprogram    # node tests
#
# Sibling repositories: no `-Swift` mirror carries these platforms' files, so only the pinned commit is fetched, shallow.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# Network git over HTTP/1.1, also for the git commands of the build tools (docs/instructions/git.md).
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.version GIT_CONFIG_VALUE_0=HTTP/1.1

harmonyos() {
  node harmonyos/scripts/host-logic-test.mjs
  node harmonyos/scripts/check-accessibility-i18n.mjs
  node harmonyos/scripts/check-ios-parity.mjs
  sh scripts/check-example-taglist.sh
  sh scripts/check-example-fold.sh
  sh scripts/check-nonios-pins.sh
}

# Robolectric downloads its android-all jar from Maven Central; a network error there fails every test of the run.
# Runs the Gradle wrapper of the current folder and retries only that case (up to 3 runs), a minute apart when Central
# answers 429 (rate limit); any other failure fails at once.
gradle_retrying_downloads() {
  local log attempt status=0
  log="$(mktemp)"
  for attempt in 1 2 3; do
    status=0
    bash ./gradlew --no-daemon --console=plain "$@" 2>&1 | tee "$log" || status=$?
    [[ "$status" -ne 0 ]] || break
    grep -Eq 'MavenArtifactFetcher|status code:? 429' "$log" || break
    [[ "$attempt" -lt 3 ]] || break
    echo "Robolectric artifact download failed (run $attempt of 3); retrying" >&2
    ! grep -Eq 'status code:? 429' "$log" || sleep 60
  done
  rm -f "$log"
  return "$status"
}

android() {
  cd android/merged
  gradle_retrying_downloads --continue :app:assembleDebug :app:testDebugUnitTest :cylsearch:testDebugUnitTest :cylsearch-bottombar:testDebugUnitTest
}

flutter_checks() {
  cd CrossPlatform/flutter_cylsearch
  # --no-example: resolving the example here would clone the whole tab bar repository.
  flutter pub get --no-example
  flutter analyze --no-pub --no-fatal-infos lib test
  flutter test --no-pub

  # pub clones a git dependency with its full history, so the example takes the pinned tab bar from a shallow checkout.
  cd example
  local commit vendor=build/ci-vendor/CYLTabBarController overrides=pubspec_overrides.yaml
  commit="$(sed -n 's/^[[:space:]]*ref:[[:space:]]*\([0-9a-f]\{40\}\).*/\1/p' pubspec.yaml)"
  [[ -n "$commit" ]] || { echo "no 40-digit tab bar commit in $PWD/pubspec.yaml" >&2; exit 1; }
  [[ ! -e "$overrides" ]] || { echo "$PWD/$overrides exists; remove it first" >&2; exit 1; }
  if [[ "$(git -C "$vendor" rev-parse HEAD 2> /dev/null)" != "$commit" ]]; then
    rm -rf "$vendor"
    git init -q "$vendor"
    git -C "$vendor" remote add origin https://github.com/ChenYilong/CYLTabBarController.git
    git -C "$vendor" sparse-checkout set CrossPlatform/flutter_cyltabbar
    git -C "$vendor" fetch -q --depth 1 --filter=blob:none origin "$commit"
    git -C "$vendor" checkout -q --detach FETCH_HEAD
  fi
  cp pubspec.lock build/ci-vendor/pubspec.lock
  trap 'rm -f pubspec_overrides.yaml; cp build/ci-vendor/pubspec.lock pubspec.lock' EXIT
  printf 'dependency_overrides:\n  cyl_tab_bar_controller:\n    path: %s/CrossPlatform/flutter_cyltabbar\n' "$vendor" > "$overrides"
  flutter pub get
  flutter analyze --no-pub --no-fatal-infos
  flutter test --no-pub

  # The plugin's Android unit tests run in the example's Gradle build, which Flutter has to write first.
  flutter build apk --config-only --no-pub
  # JDK 17, as the Android job: Robolectric cannot read the class files of the newest runner's default JDK. A GitHub
  # runner names its JDK 17 in JAVA_HOME_17_X64.
  (cd android && export JAVA_HOME="${JAVA_HOME_17_X64:-${JAVA_HOME:-}}" &&
    gradle_retrying_downloads :cyl_search_view_controller:testDebugUnitTest)

  # The optional add-on, against the same checkout of the tab bar. Its overrides and lock are put back right after.
  local addon=../../flutter_cylsearch_bottombar
  [[ ! -e "$addon/$overrides" ]] || { echo "$addon/$overrides exists; remove it first" >&2; exit 1; }
  cp "$addon/pubspec.lock" build/ci-vendor/bottombar.lock
  trap 'rm -f pubspec_overrides.yaml ../../flutter_cylsearch_bottombar/pubspec_overrides.yaml; cp build/ci-vendor/pubspec.lock pubspec.lock; cp build/ci-vendor/bottombar.lock ../../flutter_cylsearch_bottombar/pubspec.lock' EXIT
  printf 'dependency_overrides:\n  cyl_tab_bar_controller:\n    path: ../flutter_cylsearch/example/%s/CrossPlatform/flutter_cyltabbar\n' "$vendor" > "$addon/$overrides"
  (cd "$addon" && flutter pub get && flutter analyze --no-pub --no-fatal-infos lib)
}

react_native() {
  cd CrossPlatform/react-native-cylsearch
  sh example/scripts/fetch-cyltabbar.sh
  local yarn
  yarn="$(sed -n 's/^yarnPath:[[:space:]]*//p' .yarnrc.yml | tr -d '\r')"
  node "$yarn" install --immutable --mode=skip-build
  node "$yarn" lint
  node "$yarn" typecheck
  node "$yarn" test --maxWorkers=2
  node "$yarn" prepare
}

miniprogram() {
  cd CrossPlatform/wechat-miniprogram-cylsearch
  # The whole example: some tests read the synced packages of the sibling repositories (shallow, pinned commits) and skip without them.
  node scripts/sync-example.js
  npm test
}

case "${1:-}" in
  harmonyos) harmonyos ;;
  android) android ;;
  flutter) flutter_checks ;;
  react-native) react_native ;;
  miniprogram) miniprogram ;;
  *) echo "usage: scripts/ci-platforms.sh harmonyos|android|flutter|react-native|miniprogram" >&2; exit 2 ;;
esac
