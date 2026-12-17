#!/bin/bash
# Test of scripts/check-min-release-version.sh with local podspec files (no network). Usage: bash scripts/test-min-release-version.sh
set -euo pipefail
cd "$(dirname "$0")/.."
WORK="$(mktemp -d "${TMPDIR:-/tmp}/cyl-min-version.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
FAILED=0

spec() { # file, version line (or empty for no version line)
    {
        printf 'Pod::Spec.new do |s|\n  s.name         = "CYLTabBarController"\n'
        [ -z "$2" ] || printf '%s\n' "$2"
        printf '  s.summary      = "x"\nend\n'
    } > "$1"
}
expect() { # name, expected exit code, spec file, version
    local code=0
    CYL_TABBAR_PODSPEC_FILE="$3" bash scripts/check-min-release-version.sh "$4" > "$WORK/out" 2>&1 || code=$?
    if [ "$code" -eq "$2" ]; then echo "ok   $1"; else echo "FAIL $1: exit $code, expected $2"; sed 's/^/     /' "$WORK/out"; FAILED=1; fi
}

spec "$WORK/a.podspec" '  s.version      = "1.101.2"'
expect "equal version passes" 0 "$WORK/a.podspec" 1.101.2
expect "higher patch passes" 0 "$WORK/a.podspec" 1.101.3
expect "higher minor passes" 0 "$WORK/a.podspec" 1.102.0
expect "higher major passes" 0 "$WORK/a.podspec" 2.0.0
expect "lower patch fails" 1 "$WORK/a.podspec" 1.101.1
expect "lower minor fails" 1 "$WORK/a.podspec" 1.100.9
expect "lower major fails" 1 "$WORK/a.podspec" 0.1.6
expect "numeric, not text, comparison (1.101.2 vs 1.99.9)" 0 "$WORK/a.podspec" 1.101.2
spec "$WORK/b.podspec" '  s.version      = "1.99.9"'
expect "1.100.0 is above 1.99.9" 0 "$WORK/b.podspec" 1.100.0
expect "1.99.10 is above 1.99.9" 0 "$WORK/b.podspec" 1.99.10
spec "$WORK/c.podspec" ''
expect "no version line fails" 1 "$WORK/c.podspec" 1.101.2
printf 'Pod::Spec.new do |s|\n  s.name = "x"\n  s.summary = "x"\n  s.version = "1.101.2"\nend\n' > "$WORK/d.podspec"
expect "version not on line 3 still read (with a warning)" 0 "$WORK/d.podspec" 1.101.2
expect "version not on line 3, lower fails" 1 "$WORK/d.podspec" 1.0.0
expect "missing file fails" 1 "$WORK/none.podspec" 1.101.2
expect "bad argument is a usage error" 2 "$WORK/a.podspec" 1.101
exit "$FAILED"
