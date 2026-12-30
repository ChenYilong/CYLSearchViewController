#!/bin/bash
# Usage: scripts/ci-publish-screenshots.sh [folder with <screen>.png files, default build/screenshots]
#        (in GitHub Actions, after scripts/example-screenshots.sh)
# Publishing copied from CollectionViewClassifyMenu/scripts/publish-screenshots.sh, the comment from
# CYLTableViewPlaceHolder/scripts/ci-publish-screenshots.sh.
#
# Pushes the PNGs of a pull request to the image repository ChenYilong/ChenYilong (tag `assets`), add only, under
# CYLSearchViewController/docs/assets/pr-<n>/<commit>-<run>-<attempt>/, and shows them in one comment of github-actions[bot]
# that is updated in place. This repository takes no image file. Without SCREENSHOT_REPO_TOKEN (not set yet, or a pull
# request from a fork), or when the push fails, the comment and the job summary link the run's artifact instead (on a fork the
# token cannot comment either, so only the summary). A push to a
# branch without a pull request publishes nothing.
#
# Needs GITHUB_TOKEN (comment), GITHUB_REPOSITORY, GITHUB_SHA, GITHUB_RUN_ID; on a pull request PR_NUMBER and
# SCREENSHOT_SHA (head commit); SCREENSHOT_REPO_TOKEN (contents write on the image repository) to publish images. The
# token stays in the environment: it is written to no file and no log. Exit status 0 also when publishing fails.
# macOS runners have bash 3.2: no mapfile, and no expansion of an empty array.
set -euo pipefail
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.version GIT_CONFIG_VALUE_0=HTTP/1.1  # docs/instructions/git.md: network git over HTTP/1.1
cd "$(dirname "$0")/.."
: "${GITHUB_TOKEN:?run in GitHub Actions}" "${GITHUB_REPOSITORY:?}" "${GITHUB_SHA:?}" "${GITHUB_RUN_ID:?}"
export GH_TOKEN="$GITHUB_TOKEN"
SOURCE="${1:-build/screenshots}"
# The commit the screenshots belong to: a pull request's head commit (SCREENSHOT_SHA), else GITHUB_SHA. On
# pull_request runs GITHUB_SHA is the temporary merge commit, which matches no commit of the branch.
HEAD_COMMIT="${SCREENSHOT_SHA:-$GITHUB_SHA}"
IMAGE_REPO=ChenYilong/ChenYilong
IMAGE_BRANCH=master
IMAGE_ROOT=CYLSearchViewController/docs/assets
MARKER="<!-- cyl-example-screenshots -->"
PER_ROW=5
# A new folder for every run and attempt, so no earlier file is ever overwritten.
DIR="$IMAGE_ROOT/pr-${PR_NUMBER:-}/${HEAD_COMMIT:0:7}-$GITHUB_RUN_ID-${GITHUB_RUN_ATTEMPT:-1}"
RUN_URL="${GITHUB_SERVER_URL:-https://github.com}/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID"
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/null}"

shopt -s nullglob
SHOTS=("$SOURCE"/*.png)
if [[ "${#SHOTS[@]}" -eq 0 ]]; then
  echo "No screenshot in $SOURCE; nothing to publish" | tee -a "$SUMMARY"
  exit 0
fi

WORK=$(mktemp -d "${TMPDIR:-/tmp}/cyl-screenshots.XXXXXX")
trap 'rm -rf "$WORK"' EXIT

# Prints the SHA of the pushed commit and nothing else: all git output goes to stderr or /dev/null. Runs in the subshell of
# $(publish), so the credential stays there. The image repository is large: only its commit and trees are fetched, and
# the commit is built in the index, without a work tree, so it can only add files. Each attempt starts from the newest head.
publish() {
  local repo="$WORK/repo" attempt shot path blob tree commit
  export GIT_TERMINAL_PROMPT=0 GIT_CONFIG_COUNT=2 GIT_CONFIG_KEY_1=http.https://github.com/.extraheader
  GIT_CONFIG_VALUE_1="AUTHORIZATION: basic $(printf 'x-access-token:%s' "$SCREENSHOT_REPO_TOKEN" | base64 | tr -d '\n')"
  export GIT_CONFIG_VALUE_1
  export GIT_AUTHOR_NAME="github-actions[bot]" GIT_AUTHOR_EMAIL="41898282+github-actions[bot]@users.noreply.github.com"
  export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"
  for attempt in 1 2 3 4; do
    rm -rf "$repo"
    git init -q "$repo" >&2 || return 1
    git -C "$repo" remote add origin "https://github.com/$IMAGE_REPO.git" || return 1
    git -C "$repo" fetch -q --depth 1 --filter=blob:none origin "$IMAGE_BRANCH" >&2 || return 1
    git -C "$repo" read-tree FETCH_HEAD >&2 || return 1
    for shot in "${SHOTS[@]}"; do
      path="$DIR/$(basename "$shot")"
      if [[ -n "$(git -C "$repo" ls-files -- "$path")" ]]; then
        echo "$path exists in $IMAGE_REPO; not overwriting it" >&2
        return 1
      fi
      blob=$(git -C "$repo" hash-object -w --stdin < "$shot") || return 1
      git -C "$repo" update-index --add --cacheinfo "100644,$blob,$path" >&2 || return 1
    done
    # --missing-ok: the contents of the other files were not fetched.
    tree=$(git -C "$repo" write-tree --missing-ok) || return 1
    commit=$(git -C "$repo" commit-tree "$tree" -p FETCH_HEAD \
      -m "docs: add CYLSearchViewController pr-$PR_NUMBER screenshots ${HEAD_COMMIT:0:7}") || return 1
    if git -C "$repo" push -q origin "$commit:refs/heads/$IMAGE_BRANCH" >&2; then
      [[ "$commit" =~ ^[0-9a-f]{40}$ ]] || return 1
      printf '%s\n' "$commit"
      return 0
    fi
    echo "Push attempt $attempt was rejected" >&2
    sleep $((attempt * 2))
  done
  return 1
}

if [[ -z "${PR_NUMBER:-}" ]]; then
  printf '### Example screenshots\n\nNot published without a pull request. Artifact of [this run](%s).\n' "$RUN_URL" >> "$SUMMARY"
  exit 0
fi

SHA=""
reason="the secret \`SCREENSHOT_REPO_TOKEN\` is not available to this run"
if [[ -n "${SCREENSHOT_REPO_TOKEN:-}" ]]; then
  reason="the push to \`$IMAGE_REPO\` failed"
  SHA=$(publish) || SHA=""
fi

BODY="$MARKER"$'\n'"### Example screenshots"$'\n'
TOTAL=${#SHOTS[@]}
if [[ -z "$SHA" ]]; then
  echo "::warning::Screenshots not published: $reason"
  BODY+=$'\n'"Images not published: $reason. Download the \`example-screenshots\` artifact of [run $GITHUB_RUN_ID]($RUN_URL), commit ${HEAD_COMMIT:0:7}."$'\n'
else
  # One table of PER_ROW columns after another: ten columns would shrink every image.
  for ((start = 0; start < TOTAL; start += PER_ROW)); do
    head_row="|"; rule_row="|"; image_row="|"
    for ((i = start; i < start + PER_ROW && i < TOTAL; i++)); do
      name=$(basename "${SHOTS[i]}" .png)
      head_row+=" $name |"
      rule_row+=":---:|"
      image_row+=" <img src=\"https://raw.githubusercontent.com/$IMAGE_REPO/$SHA/$DIR/$name.png\" width=\"180\" alt=\"$name\"> |"
    done
    BODY+=$'\n'"$head_row"$'\n'"$rule_row"$'\n'"$image_row"$'\n'
  done
  BODY+=$'\n'"From [run $GITHUB_RUN_ID]($RUN_URL), commit ${HEAD_COMMIT:0:7}; folder \`$DIR\` of \`$IMAGE_REPO\`."$'\n'
  echo "Published $TOTAL screenshots to $IMAGE_REPO/$DIR ($SHA)"
fi
printf '%s' "$BODY" >> "$SUMMARY"

# One comment per pull request, updated in place; only the bot's own comment is edited.
COMMENTS="repos/$GITHUB_REPOSITORY/issues/$PR_NUMBER/comments"
if ! found=$(gh api "$COMMENTS" --paginate \
  --jq ".[] | select(.user.login == \"github-actions[bot]\" and (.body | startswith(\"$MARKER\"))) | .id"); then
  echo "::warning::Could not list the comments of pull request $PR_NUMBER; not commenting"
  exit 0
fi
existing=${found%%$'\n'*}
if [[ -n "$existing" ]]; then
  gh api -X PATCH "repos/$GITHUB_REPOSITORY/issues/comments/$existing" -f body="$BODY" > /dev/null \
    || echo "::warning::Could not update comment $existing"
else
  gh api "$COMMENTS" -f body="$BODY" > /dev/null || echo "::warning::Could not comment on pull request $PR_NUMBER"
fi
