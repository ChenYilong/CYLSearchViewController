#!/bin/bash
# Publishes the platform packages of one release tag (iOS is the SwiftPM tag and its mirror: scripts/release.sh; pub.dev is the
# pub-dev job of .github/workflows/release.yml).
#
#   scripts/publish-platforms.sh <platform> <x.y.z> [--publish]
#   platform: mini-program | android | react-native | all | harmonyos (prints the manual steps)
#
# Without --publish nothing is uploaded: the package is staged in a temporary copy and checked (a dry run). With --publish the
# upload runs, and a missing credential stops with the name of the secret. Registry versions can never be replaced, so every
# platform first asks its registry whether the version is there and then does nothing (a repair run is safe), and a package whose
# dependencies are not on the registries stops before any upload: it would install but not build. Modelled on
# CollectionViewClassifyMenu's and CYLDeallocBlockExecutor's scripts of the same name; setup and secrets: docs/Publishing-Platforms.md.
#   npm      none with a trusted publisher (GitHub OIDC); NPM_TOKEN until the package exists (first publish) or as a fallback
#   android  MAVEN_CENTRAL_USERNAME, MAVEN_CENTRAL_PASSWORD, SIGNING_KEY, SIGNING_PASSWORD (scripts/publish-android.sh)
# The tracked directories are never edited. Nothing here tags, merges or changes a registry setting.
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$PWD"
PLATFORM="${1:-}"; VERSION="${2:-}"; MODE="${3:-dry-run}"
REPO_URL="https://github.com/ChenYilong/CYLSearchViewController"
MIRROR_URL="https://github.com/ChenYilong/CYLSearchViewController-Swift.git"
MAVEN="https://repo1.maven.org/maven2/io/github/chenyilong"
NPM_MP="cyl-search-view-controller-miniprogram"
MP_DIR="CrossPlatform/wechat-miniprogram-cylsearch"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/cyl-publish.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

usage() { sed -n '4,6p' "$0" | sed 's/^# \{0,1\}//' >&2; exit 2; }
[[ -n "$PLATFORM" ]] || usage
[[ "$PLATFORM" = harmonyos ]] || printf '%s' "$VERSION" | grep -E -q '^[0-9]+\.[0-9]+\.[0-9]+$' || usage
case "$MODE" in dry-run|--publish) ;; *) usage ;; esac
PUBLISH=false; [[ "$MODE" = "--publish" ]] && PUBLISH=true

# The tag is the release (scripts/release.sh): CHANGELOG.md names it, and an upload needs it on this repository and the mirror.
if [[ "$PLATFORM" != harmonyos ]]; then
  # Every platform package takes the tag as its version: not below CYLTabBarController master (owner, 2026-12-16).
  bash scripts/check-min-release-version.sh "$VERSION" || exit 1
  grep -q "^## $VERSION" CHANGELOG.md || { echo "error: CHANGELOG.md has no heading \"## $VERSION\"" >&2; exit 1; }
  if $PUBLISH; then
    for url in "$REPO_URL.git" "$MIRROR_URL"; do
      [[ -n "$(git -c http.version=HTTP/1.1 ls-remote --tags "$url" "refs/tags/$VERSION")" ]] \
        || { echo "error: $url has no tag $VERSION; release with scripts/release.sh $VERSION --apply first" >&2; exit 1; }
    done
  fi
fi

need_secret() { # name, hint
  if [[ -z "${!1:-}" ]]; then echo "error: the repository secret $1 is not set. $2" >&2; exit 1; fi
}

# A dependency that is not on its registry stops an upload (the package would not build) and only warns in a dry run.
MISSING=""
need_on() { # label, url
  local code; code="$(curl -s -o /dev/null -w '%{http_code}' "$2")"
  [[ "$code" = 200 ]] && return 0
  MISSING="$MISSING $1"
  echo "warning: $1 is not published (answer $code from $2)"
}
stop_if_missing() { # platform
  [[ -z "$MISSING" ]] && return 0
  if $PUBLISH; then
    echo "error: $1 depends on packages that are not published:$MISSING. Publish them first (docs/Publishing-Platforms.md, sibling status)." >&2
    exit 1
  fi
  echo "dry run: --publish would stop here ($1 needs:$MISSING)"
}

# --- npm: Mini Program --------------------------------------------------------------------------------------------------
publish_mini_program() {
  echo "== npm $NPM_MP@$VERSION"
  if npm view "$NPM_MP@$VERSION" version > /dev/null 2>&1; then echo "already published: $NPM_MP@$VERSION"; return 0; fi
  # The peer ranges of package.json must exist on npm: cyl-search draws with their components.
  local peers; peers="$(node -e 'const p=require(process.argv[1]).peerDependencies||{};for(const[k,v]of Object.entries(p))console.log(k+" "+v)' "$ROOT/$MP_DIR/package.json")"
  while read -r name range; do
    [[ -n "$name" ]] || continue
    if [[ -z "$(npm view "$name@$range" version 2> /dev/null)" ]]; then MISSING="$MISSING npm:$name@$range"; echo "warning: npm has no $name@$range"; fi
  done <<< "$peers"
  local out="$WORK/npm-$NPM_MP"; mkdir -p "$out"
  cp -R "$ROOT/$MP_DIR/src" "$out/src"
  find "$out" \( -name '._*' -o -name '.DS_Store' \) -exec rm -rf {} +
  cp "$ROOT/LICENSE" "$out/LICENSE"
  cp "$ROOT/$MP_DIR/README.md" "$out/README.md"
  node - "$ROOT/$MP_DIR/package.json" "$out/package.json" "$VERSION" "$REPO_URL" "$MP_DIR" << 'JS'
const fs = require('fs');
const [src, dst, version, repo, dir] = process.argv.slice(2);
const p = JSON.parse(fs.readFileSync(src, 'utf8'));
for (const k of ['private', 'scripts', 'devDependencies', 'cylTabBarControllerCommit', 'cylTableViewPlaceHolderCommit',
  'collectionViewClassifyMenuCommit']) delete p[k];
Object.assign(p, {
  version, files: ['src', 'README.md', 'LICENSE'],
  repository: { type: 'git', url: `git+${repo}.git`, directory: dir },   // must equal the GitHub repository (trusted publishing)
  homepage: `${repo}/tree/master/${dir}`, bugs: { url: `${repo}/issues` },
  publishConfig: { access: 'public' },
});
fs.writeFileSync(dst, JSON.stringify(p, null, 2) + '\n');
JS
  (cd "$out" && npm pack --dry-run 2>&1)
  stop_if_missing "$NPM_MP"
  $PUBLISH || { echo "dry run: nothing uploaded"; return 0; }
  if [[ -n "${NPM_TOKEN:-}" ]]; then
    # A token (the first publish, or a fallback), written to a temporary npmrc, never to the repository.
    printf '//registry.npmjs.org/:_authToken=%s\n' "$NPM_TOKEN" > "$WORK/npmrc"
    (cd "$out" && npm publish --userconfig "$WORK/npmrc" --access public)
  elif [[ -n "${ACTIONS_ID_TOKEN_REQUEST_URL:-}" ]]; then
    # GitHub OIDC (npm trusted publishing): needs id-token: write, npm 11.5.1 or later, and no registry-url in setup-node.
    (cd "$out" && npm publish --access public)
  else
    need_secret NPM_TOKEN "First publish: create it (docs/Publishing-Platforms.md, npm)."
  fi
}

# --- Android (Maven Central: scripts/publish-android.sh) and React Native ----------------------------------------------------
# The published POM names the siblings by the exact versions of android/merged/gradle.properties (cyl.*.maven); each must
# be on Maven Central (its .pom, not only the folder) or a user's Gradle cannot resolve io.github.chenyilong:cyl-search-view-controller.
gradle_property() { local key="$1"; sed -n "s/^$key=//p" android/merged/gradle.properties; }
android_prerequisites() {
  local cm pl
  cm="$(gradle_property cyl.classifymenu.maven)"; pl="$(gradle_property cyl.placeholder.maven)"
  need_on "Maven io.github.chenyilong:classifymenu:$cm" "$MAVEN/classifymenu/$cm/classifymenu-$cm.pom"
  need_on "Maven io.github.chenyilong:cyltableviewplaceholder:$pl" "$MAVEN/cyltableviewplaceholder/$pl/cyltableviewplaceholder-$pl.pom"
  need_on "Maven io.github.chenyilong:cyltableviewplaceholder-refresh:$pl" \
    "$MAVEN/cyltableviewplaceholder-refresh/$pl/cyltableviewplaceholder-refresh-$pl.pom"
}
publish_android() {
  echo "== Maven Central io.github.chenyilong:cyl-search-view-controller:$VERSION"
  if [[ "$(curl -s -o /dev/null -w '%{http_code}' "$MAVEN/cyl-search-view-controller/$VERSION/cyl-search-view-controller-$VERSION.pom")" = 200 ]]; then
    echo "already published: io.github.chenyilong:cyl-search-view-controller:$VERSION"; return 0
  fi
  android_prerequisites
  # The Flutter and React Native Android sides ask for this version of the core.
  local f
  for f in CrossPlatform/flutter_cylsearch/android/build.gradle.kts CrossPlatform/react-native-cylsearch/android/build.gradle; do
    grep -q "io.github.chenyilong:cyl-search-view-controller:$VERSION" "$f" \
      || echo "warning: $f does not ask for io.github.chenyilong:cyl-search-view-controller:$VERSION (update it with the release)"
  done
  stop_if_missing "Android cyl-search-view-controller"
  if $PUBLISH; then
    need_secret MAVEN_CENTRAL_USERNAME "Central Portal user token (docs/Publishing-Platforms.md, Android)."
    need_secret MAVEN_CENTRAL_PASSWORD "Central Portal user token (docs/Publishing-Platforms.md, Android)."
    need_secret SIGNING_KEY "ASCII-armored PGP private key (docs/Publishing-Platforms.md, Android)."
    need_secret SIGNING_PASSWORD "Passphrase of SIGNING_KEY (docs/Publishing-Platforms.md, Android)."
    # USER_MANAGED: the deployment waits on central.sonatype.com until the owner presses Publish.
    bash scripts/publish-android.sh central --version "$VERSION"
  elif [[ -z "$MISSING" ]]; then
    bash scripts/publish-android.sh staging --version "$VERSION"
  else
    echo "dry run: the staging bundle needs the siblings on Maven Central (-PcylPublish=true downloads them)"
  fi
}
publish_react_native() {
  echo "== npm cyl-search-view-controller-react-native@$VERSION"
  android_prerequisites
  need_on "Maven io.github.chenyilong:cyl-search-view-controller:$VERSION" "$MAVEN/cyl-search-view-controller/$VERSION/cyl-search-view-controller-$VERSION.pom"
  need_on "npm cyl-tab-bar-controller-react-native" "https://registry.npmjs.org/cyl-tab-bar-controller-react-native"
  stop_if_missing "cyl-search-view-controller-react-native"
  $PUBLISH || { echo "dry run: the React Native upload is not wired yet"; return 0; }
  echo "error: the React Native upload is not wired yet (bob build, Android Maven version, iOS podspec dependencies)" >&2
  exit 1
}

harmonyos() {
  cat << 'T'
HarmonyOS (ohpm) is published by hand from a machine with DevEco Studio; the key passphrase has no non-interactive path.
  1. Publish the HAR's file: dependencies first (cylplaceholder, classifymenu, cylbadge), or change them to registry versions.
  2. Set the version in harmonyos/cylsearch/oh-package.json5 and build the HAR with DevEco Studio (Build > Build HAR(s)).
  3. ohpm publish <path>/cylsearch.har   (needs ohpm config key_path and publish_id; docs/Publishing-Platforms.md)
T
}

case "$PLATFORM" in
  mini-program)  publish_mini_program ;;
  android)       publish_android ;;
  react-native)  publish_react_native ;;
  harmonyos)     harmonyos ;;
  all)           failed=""
                 for p in mini-program android react-native; do bash "$0" "$p" "$VERSION" "$MODE" || failed="$failed $p"; done
                 [[ -z "$failed" ]] || { echo "FAILED:$failed" >&2; exit 1; } ;;
  *) usage ;;
esac
