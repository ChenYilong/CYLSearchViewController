#!/bin/sh
# Swift Package Manager check of the iOS core (docs/Swift-Package-Manager.md, rows 2b, 3b, 4a, 5b): generates the SPM-only app
# Examples/CYLSearchSPM, builds it with a cold package cache, runs its resource self-check on a simulator and reports the size
# of every fetched repository. macOS only. The app project is always passed with -project (the root Package.swift sits beside
# an xcodeproj and a workspace, so an unscoped xcodebuild in the repository root is never used).
#
# Usage: sh scripts/ci-spm.sh --udid UDID [--core local|remote] [--version X.Y.Z] [--graph full] [--dealloc-local PATH] [--tabbar-local PATH] [--placeholder-local PATH] [--max-core-mb N]
#
#   --udid UDID          the simulator to run the self-check on (your own one; it is booted if needed and shut down at the end
#                        only when this script booted it).
#   --core local         (default) the core is this checkout ("../.." of the app).
#   --core remote        the core comes from the mirror CYLSearchViewController-Swift from --version (default 0.1.0): a cold remote
#                        consumer, the numbers that count.
#   --graph full         with --core remote: the app also takes the tab bar mirror (default traits) and PlaceHolder-Swift.
#   --dealloc-local PATH a checkout of CYLDeallocBlockExecutor (folder named CYLDeallocBlockExecutor) at the revision the core
#                        needs; overrides the remote package while CYLTabBarController's Package.swift names an older one.
#   --tabbar-local PATH  the same for CYLTabBarController (folder named CYLTabBarController), while ClassifyMenu or PlaceHolder name
#                        another tab bar revision than this core (docs/Swift-Package-Manager.md, row 4e).
#   --placeholder-local PATH  the same for CYLTableViewPlaceHolder (folder named CYLTableViewPlaceHolder): tests a PlaceHolder revision
#                        that is not pushed yet.
#   --max-core-mb N      with --core remote: fail when this repository's mirror clone is larger than N MB (default 50).
# Folders (fresh each run): $CYL_SPM_WORK (default /private/tmp/xpr/ci-spm) holds derived data, the clone folder and the cache.
set -u
# SwiftPM (inside xcodebuild) clones the large tab bar mirror itself: HTTP/1.1, docs/instructions/git.md.
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.version GIT_CONFIG_VALUE_0=HTTP/1.1
CORE=local; UDID=""; VER=""; GRAPH=""; DEALLOC=""; TABBAR=""; PLACEHOLDER=""; MAX=50
while [ "$#" -gt 0 ]; do
  case "$1" in
    --udid) shift; UDID=$1 ;;
    --core) shift; CORE=$1 ;;
    --version) shift; VER=$1 ;;
    --graph) shift; GRAPH=$1 ;;
    --dealloc-local) shift; DEALLOC=$1 ;;
    --tabbar-local) shift; TABBAR=$1 ;;
    --placeholder-local) shift; PLACEHOLDER=$1 ;;
    --max-core-mb) shift; MAX=$1 ;;
    -h|--help) sed -n '2,25p' "$0"; exit 0 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
  shift
done
[ -n "$UDID" ] || { echo "--udid is required" >&2; exit 2; }

ROOT=$(cd "$(dirname "$0")/.." && pwd)
WORK=${CYL_SPM_WORK:-/private/tmp/xpr/ci-spm}
APP="$ROOT/Examples/CYLSearchSPM"
rm -rf "$WORK"; mkdir -p "$WORK"
status=0

echo "== generate ($CORE core)"
( cd "$APP" && rm -rf CYLSearchSPM.xcodeproj && CYL_CORE=$CORE CYL_CORE_VERSION=$VER CYL_GRAPH=$GRAPH CYL_DEALLOC_LOCAL=$DEALLOC CYL_TABBAR_LOCAL=$TABBAR CYL_PLACEHOLDER_LOCAL=$PLACEHOLDER ruby generate.rb ) || exit 1

echo "== build (cold cache in $WORK)"
if ! xcodebuild -project "$APP/CYLSearchSPM.xcodeproj" -scheme CYLSearchSPM \
  -destination "platform=iOS Simulator,id=$UDID" -derivedDataPath "$WORK/dd" \
  -clonedSourcePackagesDirPath "$WORK/pkgs" -packageCachePath "$WORK/cache" build CODE_SIGNING_ALLOWED=NO > "$WORK/build.log" 2>&1
then echo "BUILD FAILED, see $WORK/build.log"; grep -E "error:" "$WORK/build.log" | head -5; exit 1; fi
echo "build ok"

echo "== self-check on $UDID"
booted_here=0
xcrun simctl list devices booted | grep -q "$UDID" || { xcrun simctl boot "$UDID" && xcrun simctl bootstatus "$UDID" -b >/dev/null 2>&1; booted_here=1; }
APPDIR=$(find "$WORK/dd/Build/Products" -name CYLSearchSPM.app -maxdepth 3 | head -n 1)
xcrun simctl install "$UDID" "$APPDIR"
out=$(xcrun simctl launch --console-pty --terminate-running-process "$UDID" com.cyl.CYLSearchSPM -CYLSelfCheck 2>&1 | grep CYLSPM-SELFCHECK)
echo "$out" | cut -c1-200
case "$out" in *"CYLSPM-SELFCHECK OK"*) ;; *) status=1 ;; esac
xcrun simctl terminate "$UDID" com.cyl.CYLSearchSPM >/dev/null 2>&1
[ "$booted_here" -eq 1 ] && xcrun simctl shutdown "$UDID" >/dev/null 2>&1

echo "== sizes (du -sk, KB)"
for d in repositories checkouts artifacts; do
  [ -d "$WORK/pkgs/$d" ] && du -sk "$WORK/pkgs/$d"/* 2>/dev/null | sed "s#$WORK/pkgs/##"
done
du -sk "$WORK/cache" 2>/dev/null | sed "s#$WORK/##"
if [ "$CORE" = remote ]; then
  kb=$(du -sk "$WORK"/pkgs/repositories/CYLSearchViewController-* 2>/dev/null | awk '{s+=$1} END{print s+0}')
  echo "core repository clone: ${kb} KB (limit ${MAX} MB)"
  [ "$kb" -le $((MAX * 1000)) ] || { echo "core repository is over the limit"; status=1; }
fi
[ "$status" -eq 0 ] && echo "ci-spm: OK" || echo "ci-spm: FAILED"
exit "$status"
