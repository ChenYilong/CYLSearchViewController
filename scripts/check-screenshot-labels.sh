#!/bin/sh
# Usage: sh scripts/check-screenshot-labels.sh            (the images staged for the next commit)
#        sh scripts/check-screenshot-labels.sh BASE HEAD  (the images added between two commits, as CI runs it)
#
# Since 2026-12-02 screenshots live in the image repository (AGENTS.md, tag `assets`; docs/instructions/assets.md), not in
# docs/assets. Fails when:
#   0. an image is added under docs/assets (put it in ../ChenYilong/CYLSearchViewController/docs/assets and link its raw URL);
#   A. a Markdown line added in the range links an image of the image repository (raw URL) and lacks the label: a date
#      (YYYY-MM-DD) and a commit (7 to 40 hex characters); when a local clone of the image repository exists
#      ($CYL_IMAGE_REPO, default ../ChenYilong from the repository root), the image there must also carry the header and footer.
# The older rules below still apply to a screenshot that is added under docs/assets (legacy; the check in 0 reports it first),
# "Screenshots of builds and CI/CD" (Labels) and "Stitched screenshots: layout, header and footer":
#   1. it is a PNG made by scripts/stitch-screenshots.swift (macOS) or scripts/stitch-screenshots.ps1 (Windows), so it
#      has a header and a footer outside the screenshot: the PNG text "CYL header: ..." those tools write;
#   2. a Markdown file shows it, and the line that shows it (its caption or table row) has a date (YYYY-MM-DD) and a
#      commit (7 to 40 hex characters).
# Exempt: docs/assets/screenshot-style-example-* (the user's style examples) and docs/assets/raw/ (originals kept
# only as the input of a stitched image).
set -eu
cd "$(git rev-parse --show-toplevel)"

if [ "$#" -ge 2 ]; then
  added=$(git diff --name-only --diff-filter=A "$1" "$2" -- docs/assets)
else
  added=$(git diff --cached --name-only --diff-filter=A -- docs/assets)
fi

failures=0
fail() {
  echo "screenshot label: $1" >&2
  failures=$((failures + 1))
}

RAW="https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/"
IMAGE_REPO=${CYL_IMAGE_REPO:-"$(pwd)/../ChenYilong"}

# 0. no image is added under docs/assets any more (the style examples and docs/assets/raw/ stay exempt).
for file in $added; do
  case "$file" in
    docs/assets/screenshot-style-example-*|docs/assets/raw/*) ;;
    *.png|*.PNG|*.jpg|*.jpeg|*.JPG|*.JPEG|*.gif|*.webp)
      fail "$file: images live in the image repository now (tag assets): add it to ../ChenYilong/CYLSearchViewController/docs/assets, commit and push there, and link its raw URL" ;;
  esac
done
added=""

# A. lines added in the range that show an image of the image repository carry the label.
if [ "$#" -ge 2 ]; then
  lines=$(git diff -U0 "$1" "$2" -- '*.md' | grep -E '^\+[^+]' | grep -F "$RAW" | grep -E '\.(png|PNG)' || true)
else
  lines=$(git diff --cached -U0 -- '*.md' | grep -E '^\+[^+]' | grep -F "$RAW" | grep -E '\.(png|PNG)' || true)
fi
if [ -n "$lines" ]; then
  printf '%s\n' "$lines" | while IFS= read -r line; do
    name=$(printf '%s' "$line" | grep -o -E "${RAW}[^) \"]+\.(png|PNG)" | head -n 1 | sed "s#${RAW}##")
    [ -n "$name" ] || continue
    case "$name" in screenshot-style-example-*|raw/*) continue ;; esac
    # An image the base commit already showed (only its link was rewritten) was labeled when it was added.
    if [ "$#" -ge 2 ] && git grep -q -F "$name" "$1" -- '*.md' 2>/dev/null; then continue; fi
    if ! printf '%s\n' "$line" | grep -E '20[0-9]{2}-[0-9]{2}-[0-9]{2}' | grep -q -E '(^|[^0-9a-f])[0-9a-f]{7,40}([^0-9a-f]|$)'; then
      echo "screenshot label: $name: the line that shows it needs its label: platform, device and OS, SDK/IDE, commit, date (YYYY-MM-DD) and time zone" >&2
      echo "LABELFAIL"
    fi
    local_file="$IMAGE_REPO/CYLSearchViewController/docs/assets/$name"
    if [ -f "$local_file" ] && ! grep -a -q "CYL header:" "$local_file"; then
      echo "screenshot label: $name: no header and footer; make it with scripts/stitch-screenshots.swift or .ps1" >&2
      echo "LABELFAIL"
    fi
  done > "${TMPDIR:-/tmp}/cyl-label-fails.$$"
  n=$(grep -c LABELFAIL "${TMPDIR:-/tmp}/cyl-label-fails.$$" || true)
  rm -f "${TMPDIR:-/tmp}/cyl-label-fails.$$"
  failures=$((failures + n))
fi

for file in $added; do
  case "$file" in
    docs/assets/screenshot-style-example-*|docs/assets/raw/*) continue ;;
    *.png|*.PNG) ;;
    *.jpg|*.jpeg|*.JPG|*.JPEG|*.gif|*.webp)
      fail "$file: not a PNG; run it through scripts/stitch-screenshots.swift or .ps1 with --header/--footer"
      continue ;;
    *) continue ;;
  esac
  [ -f "$file" ] || continue
  if ! grep -a -q "CYL header:" "$file"; then
    fail "$file: no header and footer; make it with scripts/stitch-screenshots.swift (macOS) or scripts/stitch-screenshots.ps1 (Windows)"
  fi
  name=$(basename "$file")
  lines=$(git grep -h -F "$name" -- '*.md' || true)
  if [ -z "$lines" ]; then
    fail "$file: no Markdown file shows it; link it from the related document in docs/"
    continue
  fi
  if ! printf '%s\n' "$lines" | grep -E '20[0-9]{2}-[0-9]{2}-[0-9]{2}' | grep -q -E '(^|[^0-9a-f])[0-9a-f]{7,40}([^0-9a-f]|$)'; then
    fail "$file: the line that shows it needs its label: platform, device and OS, SDK/IDE, commit, date (YYYY-MM-DD) and time zone"
  fi
done

if [ "$failures" -gt 0 ]; then
  echo "screenshot label: $failures problem(s); see docs/instructions/docs.md, \"Screenshots of builds and CI/CD\"" >&2
  exit 1
fi
echo "screenshot labels: ok"
