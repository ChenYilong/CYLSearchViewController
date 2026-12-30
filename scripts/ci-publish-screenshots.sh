#!/bin/bash
# Usage: scripts/ci-publish-screenshots.sh [folder with <screen>.png files, default build/screenshots]
#        (in GitHub Actions, after scripts/example-screenshots.sh)
# Publishing copied from CollectionViewClassifyMenu/scripts/publish-screenshots.sh, the comment from
# CYLTableViewPlaceHolder/scripts/ci-publish-screenshots.sh.
#
# Commits the PNGs (and logs) to the `ci-screenshots` branch under <branch>/<commit>/ as github-actions[bot], shows them in
# the job summary and, on a pull request, in one comment that is updated in place. Artifacts are served from changing
# storage hosts; files on a branch can always be read through the GitHub API and git (AGENTS.md). When the token cannot
# push (a pull request from a fork), the summary links the artifact instead and there is no comment.
#
# Needs GITHUB_TOKEN, GITHUB_REPOSITORY, GITHUB_SHA, GITHUB_RUN_ID; on a pull request PR_NUMBER, SCREENSHOT_REF (head
# branch) and SCREENSHOT_SHA (head commit). Exit status 0 also when publishing fails (a warning is printed).
# macOS runners have bash 3.2: no mapfile, and no expansion of an empty array.
set -euo pipefail
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.version GIT_CONFIG_VALUE_0=HTTP/1.1  # docs/instructions/git.md: network git over HTTP/1.1
cd "$(dirname "$0")/.."
: "${GITHUB_TOKEN:?run in GitHub Actions}" "${GITHUB_REPOSITORY:?}" "${GITHUB_SHA:?}" "${GITHUB_RUN_ID:?}"
export GH_TOKEN="$GITHUB_TOKEN"
SOURCE="${1:-build/screenshots}"
# The branch of a pull request, else the pushed ref.
REF_NAME="${SCREENSHOT_REF:-${GITHUB_REF_NAME:?}}"
# The commit the screenshots belong to: a pull request's head commit (SCREENSHOT_SHA), else GITHUB_SHA. On
# pull_request runs GITHUB_SHA is the temporary merge commit, which matches no commit of the branch.
HEAD_COMMIT="${SCREENSHOT_SHA:-$GITHUB_SHA}"
BRANCH=ci-screenshots
MARKER="<!-- cyl-example-screenshots -->"
PER_ROW=5
DIR="$(printf '%s' "$REF_NAME" | tr '/' '-')/${HEAD_COMMIT:0:7}"
RUN_URL="${GITHUB_SERVER_URL:-https://github.com}/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID"
REMOTE="https://x-access-token:$GITHUB_TOKEN@github.com/$GITHUB_REPOSITORY.git"
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/null}"

shopt -s nullglob
SHOTS=("$SOURCE"/*.png)
if [ "${#SHOTS[@]}" -eq 0 ]; then
  echo "No screenshot in $SOURCE; nothing to publish" | tee -a "$SUMMARY"
  exit 0
fi

WORK=$(mktemp -d "${TMPDIR:-/tmp}/cyl-screenshots.XXXXXX")
trap 'rm -rf "$WORK"' EXIT

# Prints the SHA of the pushed commit and nothing else: all git output goes to stderr or /dev/null. Each attempt starts
# again from the newest branch head, so a push of another run in between is kept.
publish() {
  local repo="$WORK/repo" attempt sha
  for attempt in 1 2 3 4; do
    rm -rf "$repo"
    git init -q "$repo" >&2 || return 1
    git -C "$repo" config user.name "github-actions[bot]"
    git -C "$repo" config user.email "41898282+github-actions[bot]@users.noreply.github.com"
    if git -C "$repo" fetch -q --depth 1 "$REMOTE" "$BRANCH" > /dev/null 2>&1; then
      git -C "$repo" checkout -q -B "$BRANCH" FETCH_HEAD >&2 || return 1
    else
      git -C "$repo" checkout -q --orphan "$BRANCH" >&2 || return 1
      printf '# CI screenshots\n\nExample screenshots of each CI build run, by branch and commit.\n' > "$repo/README.md"
    fi
    mkdir -p "$repo/$DIR" && cp "${SHOTS[@]}" "$repo/$DIR/" || return 1
    # Layout reports, when the app wrote them.
    find "$SOURCE" -name '*.log' -exec cp {} "$repo/$DIR/" \; || return 1
    git -C "$repo" add -A >&2 || return 1
    # Unchanged images leave nothing to commit; `git commit` would report that on stdout.
    git -C "$repo" diff --cached --quiet \
      || git -C "$repo" commit -q -m "Example screenshots for $REF_NAME@${HEAD_COMMIT:0:7}" > /dev/null || return 1
    if git -C "$repo" push -q "$REMOTE" "HEAD:$BRANCH" > /dev/null 2>&1; then
      sha=$(git -C "$repo" rev-parse HEAD) || return 1
      [[ "$sha" =~ ^[0-9a-f]{40}$ ]] || return 1
      printf '%s\n' "$sha"
      return 0
    fi
    echo "Push attempt $attempt was rejected" >&2
    sleep $((attempt * 2))
  done
  return 1
}

SHA=$(publish) || SHA=""
if [ -z "$SHA" ]; then
  echo "::warning::Could not push to $BRANCH (read-only token of a fork?); the screenshots are in the artifact only"
  printf '### Example screenshots\n\nNot published. Download the %s artifact of [this run](%s).\n' \
    "\`example-screenshots\`" "$RUN_URL" >> "$SUMMARY"
  exit 0
fi

# One table of PER_ROW columns after another: ten columns would shrink every image.
BODY="$MARKER"$'\n'"### Example screenshots"$'\n'
TOTAL=${#SHOTS[@]}
for ((start = 0; start < TOTAL; start += PER_ROW)); do
  head_row="|"; rule_row="|"; image_row="|"
  for ((i = start; i < start + PER_ROW && i < TOTAL; i++)); do
    name=$(basename "${SHOTS[i]}" .png)
    head_row+=" $name |"
    rule_row+=":---:|"
    image_row+=" <img src=\"https://raw.githubusercontent.com/$GITHUB_REPOSITORY/$SHA/$DIR/$name.png\" width=\"180\" alt=\"$name\"> |"
  done
  BODY+=$'\n'"$head_row"$'\n'"$rule_row"$'\n'"$image_row"$'\n'
done
BODY+=$'\n'"From [run $GITHUB_RUN_ID]($RUN_URL), commit ${HEAD_COMMIT:0:7}; folder \`$DIR\` of the \`$BRANCH\` branch."$'\n'
printf '%s' "$BODY" >> "$SUMMARY"
echo "Published $TOTAL screenshots to $BRANCH/$DIR ($SHA)"

# One comment per pull request, updated in place; only the bot's own comment is edited.
[ -n "${PR_NUMBER:-}" ] || exit 0
COMMENTS="repos/$GITHUB_REPOSITORY/issues/$PR_NUMBER/comments"
if ! found=$(gh api "$COMMENTS" --paginate \
  --jq ".[] | select(.user.login == \"github-actions[bot]\" and (.body | startswith(\"$MARKER\"))) | .id"); then
  echo "::warning::Could not list the comments of pull request $PR_NUMBER; not commenting"
  exit 0
fi
existing=${found%%$'\n'*}
if [ -n "$existing" ]; then
  gh api -X PATCH "repos/$GITHUB_REPOSITORY/issues/comments/$existing" -f body="$BODY" > /dev/null \
    || echo "::warning::Could not update comment $existing"
else
  gh api "$COMMENTS" -f body="$BODY" > /dev/null || echo "::warning::Could not comment on pull request $PR_NUMBER"
fi
