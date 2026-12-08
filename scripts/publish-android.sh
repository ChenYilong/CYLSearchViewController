#!/bin/bash
# Publishes the Android library of CYLSearchViewController (android/merged, module :cylsearch) as
# io.github.chenyilong:cyl-search-view-controller: the AAR with sources, javadoc, the POM and the Gradle module metadata.
# Adapted from CYLTabBarController's scripts/publish-android.sh (the same Central Portal flow).
#
#   scripts/publish-android.sh <staging|central> --version <x.y.z> [--automatic]
#   staging  builds the signed (when SIGNING_KEY is set) bundle in android/merged/build and checks it; no upload.
#   central  staging, then uploads it to the Central Portal and waits for its validation. USER_MANAGED by default:
#            the deployment then waits on https://central.sonatype.com/publishing/deployments until the owner presses
#            Publish; --automatic publishes it as soon as it is validated.
#
# gradlew is run with bash: it is committed without the executable bit (mode 100644).
# The published POM names the sibling libraries by their Maven Central coordinates (-PcylPublish=true; versions in
# android/merged/gradle.properties, cyl.*.maven), so Gradle must download them: scripts/publish-platforms.sh checks
# that each exact version is on Maven Central first.
# Secrets (central): MAVEN_CENTRAL_USERNAME and MAVEN_CENTRAL_PASSWORD (a Central Portal user token), SIGNING_KEY
# (ASCII-armored PGP private key) and SIGNING_PASSWORD. docs/Publishing-Platforms.md.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
PROJECT="$ROOT/android/merged"
STAGING="$PROJECT/build/staging-deploy"
BUNDLE="$PROJECT/build/cyl-search-view-controller-central-bundle.zip"
CENTRAL_API="https://central.sonatype.com/api/v1/publisher"
GROUP_PATH="io/github/chenyilong"
ARTIFACT=cyl-search-view-controller

TARGET=""
VERSION=""
PUBLISHING_TYPE=USER_MANAGED

die() { echo "publish-android: $*" >&2; exit 1; }
step() { echo "== $*"; }

while [[ $# -gt 0 ]]; do
    case "$1" in
        staging|central) TARGET=$1 ;;
        --version) VERSION=${2:?--version needs a value}; shift ;;
        --automatic) PUBLISHING_TYPE=AUTOMATIC ;;
        -h|--help) sed -n '2,17p' "$0"; exit 0 ;;
        *) die "unknown argument: $1 (see --help)" ;;
    esac
    shift
done
[[ -n "$TARGET" ]] || die "name a target: staging or central (see --help)"
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "--version must be x.y.z (Maven Central takes no SNAPSHOT)"

if [[ "$TARGET" = central ]]; then
    [[ -n "${MAVEN_CENTRAL_USERNAME:-}" && -n "${MAVEN_CENTRAL_PASSWORD:-}" ]] \
        || die "set MAVEN_CENTRAL_USERNAME and MAVEN_CENTRAL_PASSWORD (a Central Portal user token)"
    [[ -n "${SIGNING_KEY:-}" ]] || die "set SIGNING_KEY and SIGNING_PASSWORD: Maven Central needs every file signed"
fi

export LC_ALL=${LC_ALL:-C.UTF-8}
step "io.github.chenyilong:$ARTIFACT:$VERSION -> $TARGET ($PUBLISHING_TYPE)"
rm -rf "$STAGING" "$BUNDLE"
(cd "$PROJECT" && bash ./gradlew --console=plain -PcylPublish=true "-PcylVersion=$VERSION" \
    :cylsearch:publishReleasePublicationToStagingRepository)

# What Maven Central requires: the files, their checksums, a signature each (central), and the POM fields.
folder="$STAGING/$GROUP_PATH/$ARTIFACT/$VERSION"
problems=0
for file in "$ARTIFACT-$VERSION.aar" "$ARTIFACT-$VERSION.pom" "$ARTIFACT-$VERSION.module" \
    "$ARTIFACT-$VERSION-sources.jar" "$ARTIFACT-$VERSION-javadoc.jar"; do
    [[ -f "$folder/$file" ]] || { echo "missing: $file"; problems=$((problems + 1)); continue; }
    for checksum in md5 sha1; do
        [[ -f "$folder/$file.$checksum" ]] || { echo "missing: $file.$checksum"; problems=$((problems + 1)); }
    done
    if [[ ! -f "$folder/$file.asc" ]]; then
        if [[ "$TARGET" = central ]]; then echo "missing signature: $file.asc"; problems=$((problems + 1))
        else echo "not signed (no SIGNING_KEY): $file"; fi
    fi
done
pom="$folder/$ARTIFACT-$VERSION.pom"
for tag in '<name>' '<description>' '<url>' '<license>' '<developer>' '<scm>'; do
    grep -q "$tag" "$pom" 2>/dev/null || { echo "POM without $tag"; problems=$((problems + 1)); }
done
# No coordinate a user cannot download: the old group, an unversioned or unspecified sibling.
# Gradle users read the module metadata (.module, JSON) before the POM, so both are checked.
if grep -nE '<groupId>com\.cyl|"group": "com\.cyl|unspecified|CYLSearchAndroid' "$pom" "$folder/$ARTIFACT-$VERSION.module" 2>/dev/null; then
    echo "POM names a dependency that is not a Maven Central coordinate"; problems=$((problems + 1))
fi
# The artifactIds follow the rename of 2026-12-08 (docs/Publishing-Platforms.md, "Renaming the artifactIds"): the POM's own
# artifactId is the new one, and the siblings are all old names or all new names, never a mix (duplicate classes).
if ! grep -q "<artifactId>$ARTIFACT</artifactId>" "$pom"; then
    echo "POM does not carry its own artifactId $ARTIFACT"; problems=$((problems + 1))
fi
old_names='<artifactId>(cylsearch|classifymenu|cyltableviewplaceholder(-refresh)?|cyltabbarcontroller(-[a-z]+)?)</artifactId>'
new_names='<artifactId>(cyl-collection-view-classify-menu|cyl-table-view-place-holder(-refresh)?|cyl-(utils|badge|animated-item|tab-bar-controller(-pages)?))</artifactId>'
if grep -qE "$old_names" "$pom" && grep -qE "$new_names" "$pom"; then
    echo "POM mixes old and new artifactIds"; problems=$((problems + 1))
fi
if grep -nE '<artifactId>cylsearch</artifactId>' "$pom"; then
    echo "POM names the old artifactId cylsearch"; problems=$((problems + 1))
fi
if grep -qE "$old_names" "$pom"; then
    echo "note: the POM still names the siblings by their old artifactIds (the new ones were not on Maven Central yet)"
fi
[[ "$problems" = 0 ]] || die "$problems problem(s) in $folder"
echo "bundle content ok: $folder"

python3 - "$STAGING" "$BUNDLE" <<'PY'
import os, sys, zipfile
staging, bundle = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(bundle, 'w', zipfile.ZIP_DEFLATED) as archive:
    for folder, _, files in os.walk(staging):
        for name in sorted(files):
            if name.startswith('maven-metadata.xml'):
                continue  # the Central Portal writes its own
            path = os.path.join(folder, name)
            archive.write(path, os.path.relpath(path, staging))
print('bundle: %s (%d files)' % (bundle, len(zipfile.ZipFile(bundle).namelist())))
PY
[[ "$TARGET" = staging ]] && exit 0

step "Uploading to the Central Portal ($PUBLISHING_TYPE)"
TOKEN=$(printf '%s:%s' "$MAVEN_CENTRAL_USERNAME" "$MAVEN_CENTRAL_PASSWORD" | base64 | tr -d '\n')
DEPLOYMENT=$(curl --fail-with-body -sS -X POST -H "Authorization: Bearer $TOKEN" \
    -F "bundle=@$BUNDLE" "$CENTRAL_API/upload?name=$ARTIFACT-$VERSION&publishingType=$PUBLISHING_TYPE") \
    || die "upload failed: $DEPLOYMENT"
echo "deployment: $DEPLOYMENT"
for attempt in $(seq 1 60); do
    sleep 10
    STATUS=$(curl --fail-with-body -sS -X POST -H "Authorization: Bearer $TOKEN" "$CENTRAL_API/status?id=$DEPLOYMENT") \
        || die "status check failed: $STATUS"
    STATE=$(printf '%s' "$STATUS" | python3 -c 'import json, sys; print(json.load(sys.stdin).get("deploymentState", ""))')
    echo "[$attempt] $STATE"
    case "$STATE" in
        VALIDATED) echo "Validated: the owner publishes it on https://central.sonatype.com/publishing/deployments"; exit 0 ;;
        PUBLISHING|PUBLISHED) echo "Published: https://central.sonatype.com/artifact/io.github.chenyilong/$ARTIFACT/$VERSION"; exit 0 ;;
        FAILED) printf '%s\n' "$STATUS" >&2; die "Maven Central rejected the deployment" ;;
        *) ;;
    esac
done
die "still not validated after 10 minutes: check https://central.sonatype.com/publishing/deployments"
