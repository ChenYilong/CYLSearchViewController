#!/bin/bash
# Full CodeGraph rebuild of the repository root and every platform folder.
#
# Usage: scripts/codegraph-rebuild.sh [folder ...]
#   No argument: rebuild every folder in the default list below.
#   Folders are relative to the repository root.
# Needs: the `codegraph` CLI on PATH. Works with macOS /bin/bash 3.2.
# Each folder gets its own <folder>/.codegraph index.
# Exit status: 0 when every folder succeeded, 1 when any folder failed.
set -eu

cd "$(dirname "$0")/.."

if [ $# -eq 0 ]; then
  set -- . \
    Sources \
    CYLSearchExample \
    Examples/CYLSearchSPM \
    Examples/CYLTabBarSPM \
    android \
    android/merged \
    android/merged/app \
    android/merged/cylsearch \
    android/merged/cylsearch-bottombar \
    android/iammert-MultiSearchView \
    android/lapism-search \
    android/MiguelCatalan-MaterialSearchView \
    android/android-cjj-MaterialSearchView \
    android/yechaoa-MaterialDesign \
    harmonyos \
    harmonyos/cylsearch \
    harmonyos/cylsearch_bottombar \
    harmonyos/entry \
    CrossPlatform \
    CrossPlatform/flutter_cylsearch \
    CrossPlatform/flutter_cylsearch/example \
    CrossPlatform/flutter_cylsearch_bottombar \
    CrossPlatform/react-native-cylsearch \
    CrossPlatform/react-native-cylsearch/example \
    CrossPlatform/wechat-miniprogram-cylsearch \
    CrossPlatform/wechat-miniprogram-cylsearch/example
fi

# First value of a key in the one-line output of `codegraph status --json`.
json_value() {
  printf '%s\n' "$1" | sed -n "s/.*\"$2\":\"\{0,1\}\([^,\"}]*\).*/\1/p"
}

summary=""
failed=0

for folder in "$@"; do
  echo "=== $folder"
  ok=1
  if [ ! -d "$folder" ]; then
    echo "not a folder: $folder" >&2
    ok=0
  else
    if [ ! -d "$folder/.codegraph" ]; then
      if ! codegraph init -y "$folder"; then ok=0; fi
    fi
    if [ "$ok" -eq 1 ]; then
      if ! codegraph index "$folder"; then ok=0; fi
    fi
    if ! codegraph status "$folder"; then ok=0; fi
  fi

  files="-"
  nodes="-"
  state="-"
  if [ "$ok" -eq 1 ]; then
    if json=$(codegraph status --json "$folder"); then
      files=$(json_value "$json" fileCount)
      nodes=$(json_value "$json" nodeCount)
      state=$(json_value "$json" state)
    else
      ok=0
    fi
  fi
  if [ "$ok" -eq 1 ]; then
    result="ok ($state)"
  else
    result="FAILED"
    failed=1
  fi
  summary="$summary$folder files=$files nodes=$nodes status=$result
"
done

echo "=== summary"
printf '%s' "$summary"
exit "$failed"
