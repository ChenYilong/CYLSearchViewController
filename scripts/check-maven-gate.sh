#!/bin/sh
# Prints whether each renamed io.github.chenyilong artifact answers 200 on Maven Central (docs/Publishing-Platforms.md,
# "Renaming the artifactIds"). The dependencies of cyl-search-view-controller switch to the new names only when all of them do.
# Exit status: 0 when every new name of the dependencies is live, 1 when one is not, 2 when Central cannot be reached.
# UNVERIFIED on other machines: written and run on Windows (Git Bash), 2026-12-08.
BASE=https://repo1.maven.org/maven2/io/github/chenyilong
status=0
check() {
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 25 "$BASE/$1/maven-metadata.xml")
  case "$code" in
    200) echo "live    $1" ;;
    404) echo "missing $1"; status=1 ;;
    *)   echo "unknown $1 (HTTP $code)"; [ "$status" = 1 ] || status=2 ;;
  esac
}
# The dependencies of cyl-search-view-controller, then the artifacts under them (the tab bar libraries).
for a in cyl-collection-view-classify-menu cyl-table-view-place-holder cyl-table-view-place-holder-refresh \
         cyl-animated-item cyl-badge cyl-utils; do check "$a"; done
# This repository's own artifact (live after the owner presses Publish).
own=$(curl -s -o /dev/null -w '%{http_code}' --max-time 25 "$BASE/cyl-search-view-controller/maven-metadata.xml")
echo "own     cyl-search-view-controller: HTTP $own"
exit "$status"
