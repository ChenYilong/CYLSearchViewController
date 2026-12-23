#!/bin/sh
# Usage: scripts/public-api-doc-coverage.sh [built products dir] [Swift package checkouts dir]   (macOS with Xcode)
#        e.g. scripts/public-api-doc-coverage.sh build/DerivedData/Build/Products/Debug-iphonesimulator
# The second argument is needed only when the build used -clonedSourcePackagesDirPath (then <that dir>/checkouts).
#
# Counts the public symbols of the core (Sources/CYLSearchBar) and of the component (Sources/CYLBottomSearchBar) that carry a documentation comment, as the symbol graph
# (the data Xcode Quick Help and DocC read) sees them.
# - Swift (the core today): give the products directory of a simulator build of the example (it holds
#   CYLSearchViewController.swiftmodule for Swift packages, or CYLSearchViewController.framework for CocoaPods). The script
#   runs swift-symbolgraph-extract on each built module, counts the core's own public symbols per file and lists the ones without a comment. Overrides have none by
#   design: they inherit the documentation of the declaration they override (scripts/check-public-api-comments.sh),
#   and Quick Help shows that one.
# - Objective-C headers (none at the moment): clang -extract-api on each header.
set -eu
REPO=$(cd "$(dirname "$0")/.." && pwd)
OUT=$(mktemp -d)
trap 'rm -rf "$OUT"' EXIT
SDK=$(xcrun --sdk iphonesimulator --show-sdk-path)

if [ -n "$(find "$REPO/Sources/CYLSearchBar" -name '*.swift' ! -name '._*')" ]; then
  PRODUCTS="${1:-}"
  CHECKOUTS_DIR="${2:-}"
  set --
  MODULES=""
  if [ -n "$PRODUCTS" ] && [ -d "$PRODUCTS/CYLSearchViewController.swiftmodule" ]; then
    # Swift packages: the modules sit in the products directory; the Objective-C dependencies bring a module map each.
    set -- -I "$PRODUCTS" -F "$PRODUCTS" -F "$PRODUCTS/PackageFrameworks"
    MAPS="$PRODUCTS/../../Intermediates.noindex/GeneratedModuleMaps-iphonesimulator"
    for map in "$MAPS"/*.modulemap; do
      [ -f "$map" ] && set -- "$@" -Xcc "-fmodule-map-file=$map"
    done
    # The C targets of a package keep a hand-written module map beside their headers, in the checkout. Their headers
    # import each other by bare name (the build resolves that with header maps), so every header directory is searched.
    CHECKOUTS="${CHECKOUTS_DIR:-$PRODUCTS/../../../SourcePackages/checkouts}"
    if [ -d "$CHECKOUTS" ]; then
      IFS='
'
      maps=$(find "$CHECKOUTS" -path '*/include/module.modulemap')
      for map in $maps; do
        set -- "$@" -Xcc "-fmodule-map-file=$map"
      done
      for dir in $(find "$CHECKOUTS" -name '*.h' ! -name '._*' | sed 's|/[^/]*$||' | sort -u); do
        set -- "$@" -Xcc "-I$dir"
      done
      unset IFS
    fi
    for module in CYLSearchViewController CYLBottomSearchBar; do
      [ -d "$PRODUCTS/$module.swiftmodule" ] && MODULES="$MODULES $module"
    done
  elif [ -n "$PRODUCTS" ] && [ -d "$PRODUCTS/CYLSearchViewController/CYLSearchViewController.framework" ]; then
    # CocoaPods: the component is a subspec of the same module, so its symbols are in the core's graph.
    for dir in "$PRODUCTS"/*/; do
      set -- "$@" -F "$dir"
    done
    MODULES=CYLSearchViewController
  else
    echo "Swift core: pass the products directory of a simulator build (Swift packages or CocoaPods)" >&2
    exit 2
  fi
  for module in $MODULES; do
    xcrun swift-symbolgraph-extract -module-name "$module" -target arm64-apple-ios15.0-simulator \
      -sdk "$SDK" "$@" -minimum-access-level public -output-dir "$OUT"
  done
  python3 - "$OUT"/*.symbols.json <<'EOF'
import json, sys
# Extensions of other modules' types come in separate graphs (Module@Other.symbols.json): all are read.
symbols = [s for path in sys.argv[1:] for s in json.load(open(path))["symbols"]]
files = {}
for s in symbols:
    uri = s.get("location", {}).get("uri", "")
    if "Sources/CYLSearchBar/" not in uri and "Sources/CYLBottomSearchBar/" not in uri:
        continue
    entry = files.setdefault(uri.rsplit("/", 1)[-1], [0, 0, []])
    entry[1] += 1
    if s.get("docComment"):
        entry[0] += 1
    else:
        entry[2].append(".".join(s["pathComponents"]))
documented = sum(e[0] for e in files.values())
total = sum(e[1] for e in files.values())
for name, (done, count, missing) in sorted(files.items()):
    print(f"{name}: {done}/{count} symbols documented; without a comment: {missing}")
print(f"Total: {documented}/{total}")
EOF
fi

HEADERS=$(find "$REPO/Sources/CYLSearchBar" -name '*.h' ! -name '._*')
[ -z "$HEADERS" ] && exit 0
mkdir -p "$OUT/inc/CYLSearchViewController"
cp "$REPO"/Sources/CYLSearchBar/*.h "$OUT/inc/CYLSearchViewController/"
for h in "$OUT"/inc/CYLSearchViewController/*.h; do
  n=$(basename "$h" .h)
  xcrun clang -extract-api -x objective-c-header -isysroot "$SDK" -target arm64-apple-ios15.0-simulator \
    -I "$OUT/inc" --product-name=CYLSearchViewController "$h" -o "$OUT/$n.json"
  python3 - "$OUT/$n.json" "$n" <<'EOF'
import json, sys
symbols = json.load(open(sys.argv[1]))["symbols"]
documented = [s for s in symbols if s.get("docComment")]
missing = [".".join(s["pathComponents"]) for s in symbols if not s.get("docComment")]
print(f"{sys.argv[2]}: {len(documented)}/{len(symbols)} symbols documented; missing: {missing}")
EOF
done
