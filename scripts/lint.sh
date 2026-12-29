#!/bin/bash
# Lint, one target per code language; .github/workflows/lint.yml runs the same commands (lint/README.md).
#
# Usage: bash scripts/lint.sh <shell|yaml|python|javascript|swift|kotlin|powershell|arkts> [--update-baseline]
#   --update-baseline   swift, kotlin and javascript only: record today's findings as existing
# Needs, per target: shellcheck; python3 (yaml, python); node and npm (javascript); SwiftLint runs from a download on macOS
# and from the official Docker image on Linux; JDK 17 (kotlin); pwsh (powershell); DevEco Studio (arkts, local only).
# Pinned tools are downloaded into build/lint-tools and checked against their SHA-256.
# Only files git tracks are linted, so the `._*` files of a network or exFAT volume are never read.
# Exit status: 0 clean, 3 a tool is not installed here ("not run"), any other status: findings or a tool that failed.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

TARGET="${1:-}"
UPDATE=0
[[ "${2:-}" != "--update-baseline" ]] || UPDATE=1
TOOLS="$ROOT/build/lint-tools"
# The unbuilt upstream copies that .sonarcloud.properties also leaves out, and vendored agent skills.
UPSTREAM='^(android/lapism-search/|android/MiguelCatalan-|android/iammert-|\.agents/|docs/instructions/skills/)'

tracked() { # tracked <pathspec>...: the tracked files of the pathspecs, without the excluded folders
  git ls-files -- "$@" | grep -Ev "$UPSTREAM" || true
}

counted() { # counted <pathspec>...: says on stderr how many files the target lints, and fails when there is none
  local count
  count=$(tracked "$@" | grep -c . || true)
  echo "lint $TARGET: $count files" >&2
  [[ "$count" -gt 0 ]] || exit 2
}

need() { # need <command>: stops with "not run" when it is missing
  local command_name="$1"
  command -v "$command_name" > /dev/null 2>&1 || { echo "lint $TARGET: not run, no $command_name on this machine" >&2; exit 3; }
}

fetch() { # fetch <url> <sha256> <file name>: downloads once over HTTPS only, then checks the digest
  local url="$1" digest="$2" name="$3"
  local file="$TOOLS/$name"
  mkdir -p "$TOOLS"
  if [[ ! -f "$file" ]]; then
    # Download beside the cache name: a failed or interrupted download never leaves a file at the final path.
    curl -fsSL --proto '=https' --proto-redir '=https' --retry 3 --connect-timeout 30 --max-time 600 -o "$file.part" "$url" ||
      { rm -f "$file.part"; exit 2; }
    mv "$file.part" "$file"
  fi
  echo "$digest  $file" | shasum -a 256 -c - > /dev/null || { rm -f "$file"; echo "lint: wrong SHA-256 for $name" >&2; exit 2; }
}

python_tools() { # a private venv with the pinned Python linters
  need python3
  if [[ ! -x "$TOOLS/py/bin/ruff" || ! -x "$TOOLS/py/bin/yamllint" ]]; then
    python3 -m venv "$TOOLS/py" || exit 2
    "$TOOLS/py/bin/pip" install --quiet --disable-pip-version-check yamllint==1.37.1 ruff==0.14.0 || exit 2
  fi
}

lint_shell() {
  need shellcheck
  counted '*.sh'
  tracked '*.sh' | tr '\n' '\0' | xargs -0 shellcheck
}

lint_yaml() {
  local al
  case "$(uname -s)-$(uname -m)" in
    Linux-x86_64)
      al=linux_amd64
      fetch "https://github.com/rhysd/actionlint/releases/download/v1.7.12/actionlint_1.7.12_$al.tar.gz" \
        8aca8db96f1b94770f1b0d72b6dddcb1ebb8123cb3712530b08cc387b349a3d8 "actionlint-$al.tar.gz" ;;
    Darwin-arm64)
      al=darwin_arm64
      fetch "https://github.com/rhysd/actionlint/releases/download/v1.7.12/actionlint_1.7.12_$al.tar.gz" \
        aba9ced2dee8d27fecca3dc7feb1a7f9a52caefa1eb46f3271ea66b6e0e6953f "actionlint-$al.tar.gz" ;;
    *) echo "lint yaml: no pinned actionlint for this machine" >&2; exit 3 ;;
  esac
  mkdir -p "$TOOLS/$al"
  tar -xzf "$TOOLS/actionlint-$al.tar.gz" -C "$TOOLS/$al" actionlint || exit 2
  python_tools
  counted '.github/workflows/*.yml' # actionlint's files: with none, xargs would run it on its own search
  counted '*.yml' '*.yaml'
  local status=0
  tracked '.github/workflows/*.yml' | tr '\n' '\0' | xargs -0 "$TOOLS/$al/actionlint" || status=1
  tracked '*.yml' '*.yaml' | tr '\n' '\0' | xargs -0 "$TOOLS/py/bin/yamllint" --strict -c lint/yamllint.yml || status=1
  return $status
}

lint_python() {
  python_tools
  counted '*.py'
  tracked '*.py' | tr '\n' '\0' | xargs -0 "$TOOLS/py/bin/ruff" check --no-cache --config lint/ruff.toml
}

# The React Native package has its own ESLint config and runs in platforms.yml (scripts/ci-platforms.sh react-native).
lint_javascript() {
  need node
  need npm
  (cd lint/eslint && npm ci --ignore-scripts --no-audit --no-fund --loglevel=error > /dev/null) || exit 2
  local extra=()
  [[ "$UPDATE" = 0 ]] || extra=(--suppress-all)
  local files=('*.js' '*.mjs' '*.cjs' ':!CrossPlatform/react-native-cylsearch') # counted and linted
  counted "${files[@]}"
  tracked "${files[@]}" | tr '\n' '\0' |
    xargs -0 lint/eslint/node_modules/.bin/eslint -c lint/eslint/eslint.config.mjs --max-warnings 0 \
      --suppressions-location lint/eslint/eslint-suppressions.json ${extra[@]+"${extra[@]}"}
}

lint_swift() {
  local run=() args=(lint --quiet --strict --force-exclude --config lint/swiftlint.yml)
  case "$(uname -s)" in
    Darwin)
      fetch https://github.com/realm/SwiftLint/releases/download/0.65.1/portable_swiftlint.zip \
        c1e429b0599cf1b516f369a2d9ec04eaf0e436f3c12b637df8851fa52ff694d0 swiftlint.zip
      unzip -oq "$TOOLS/swiftlint.zip" swiftlint -d "$TOOLS/swiftlint" || exit 2
      run=("$TOOLS/swiftlint/swiftlint") ;;
    Linux)
      need docker
      run=(docker run --rm -v "$ROOT:/repo" -w /repo ghcr.io/realm/swiftlint:0.65.1 swiftlint) ;;
    *) echo "lint swift: not run on this system" >&2; exit 3 ;;
  esac
  if [[ "$UPDATE" = 1 ]]; then
    args+=(--write-baseline lint/swiftlint-baseline.json)
  else
    args+=(--baseline lint/swiftlint-baseline.json)
  fi
  counted '*.swift'
  local files=() file
  while IFS= read -r file; do files+=("$file"); done < <(tracked '*.swift')
  "${run[@]}" "${args[@]}" "${files[@]}"
}

lint_kotlin() {
  local java="${JAVA_HOME:+$JAVA_HOME/bin/}java"
  "$java" -version > /dev/null 2>&1 || { echo "lint kotlin: not run, no JDK (set JAVA_HOME)" >&2; exit 3; }
  fetch https://github.com/detekt/detekt/releases/download/v1.23.8/detekt-cli-1.23.8-all.jar \
    2ce2ff952e150baf28a29cda70a363b0340b3e81a55f43e51ec5edffc3d066c1 detekt-cli.jar
  local args=(--build-upon-default-config --config lint/detekt.yml --baseline lint/detekt-baseline.xml --base-path "$ROOT")
  [[ "$UPDATE" = 0 ]] || args+=(--create-baseline)
  counted '*.kt' '*.kts'
  "$java" -jar "$TOOLS/detekt-cli.jar" --input "$(tracked '*.kt' '*.kts' | paste -sd, -)" "${args[@]}"
}

lint_powershell() {
  need pwsh
  counted '*.ps1'
  # PSScriptAnalyzer 1.25.0, installed once for this user when missing (the GitHub runners ship their own version).
  # shellcheck disable=SC2016 # the $ variables belong to PowerShell
  tracked '*.ps1' | pwsh -NoProfile -NonInteractive -Command '
    $ErrorActionPreference = "Stop"
    if (-not (Get-Module -ListAvailable PSScriptAnalyzer | Where-Object Version -eq "1.25.0")) {
      Install-Module PSScriptAnalyzer -RequiredVersion 1.25.0 -Scope CurrentUser -Force
    }
    Import-Module PSScriptAnalyzer -RequiredVersion 1.25.0
    $found = @($input | ForEach-Object { Invoke-ScriptAnalyzer -Path $_ -Settings ./lint/PSScriptAnalyzerSettings.psd1 })
    $found | Format-Table Severity, RuleName, ScriptName, Line -AutoSize | Out-String -Width 200
    "PSScriptAnalyzer: $($found.Count) findings"
    if ($found.Count) { exit 1 }
  '
}

# Huawei's Code Linter ships only with DevEco Studio, so no GitHub runner has it.
lint_arkts() {
  local deveco="${DEVECO_HOME:-/Applications/DevEco-Studio.app/Contents}"
  local node="$deveco/tools/node/bin/node" linter="$deveco/plugins/codelinter/run/index.js"
  [[ -x "$node" && -f "$linter" ]] || { echo "lint arkts: not run, no DevEco Studio (set DEVECO_HOME)" >&2; exit 3; }
  counted 'harmonyos/*.ets' 'harmonyos/*.ts'
  local copy
  copy="$(mktemp -d)"
  # shellcheck disable=SC2064 # expand now: the folder of this run
  trap "rm -rf '$copy'" EXIT
  git ls-files -z harmonyos | xargs -0 tar -cf - | tar -xf - -C "$copy"
  # harmonyos/vendor is git-ignored (sub-repositories, not this repository's code): leave its modules out of the copy.
  "$node" -e 'const fs = require("fs"), vm = require("vm"), p = process.argv[1];
    const o = vm.runInNewContext("(" + fs.readFileSync(p, "utf8") + ")");
    o.modules = o.modules.filter(m => !m.srcPath.startsWith("./vendor"));
    fs.writeFileSync(p, JSON.stringify(o));' "$copy/harmonyos/build-profile.json5" || exit 2
  local log="$copy/codelinter.log" report="$copy/report.json" status=0
  (cd "$copy/harmonyos" && DEVECO_SDK_HOME="$deveco/sdk" \
    "$node" "$linter" -c code-linter.json5 -e error,warn -f json -o "$report" .) > "$log" 2>&1 || status=1
  # It also exits 0 when it could not analyze the project.
  if grep -q 'Some error occurred during linting' "$log" || [[ ! -s "$report" ]]; then
    cat "$log" >&2 # this run's output: the EXIT trap deletes it with the copy
    echo "lint arkts: Code Linter failed, see ~/.codelinter/codelinter.log" >&2
    exit 2
  fi
  "$node" -e 'const r = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
    let n = 0;
    for (const f of r) for (const m of f.messages || []) {
      n++; console.log(f.filePath.split("/harmonyos/")[1] + ":" + m.line + " " + m.severity + " " + m.rule);
    }
    console.log("Code Linter: " + n + " findings"); process.exit(n ? 1 : 0);' "$report" || status=1
  return $status
}

case "$TARGET" in
  shell) lint_shell ;;
  yaml) lint_yaml ;;
  python) lint_python ;;
  javascript) lint_javascript ;;
  swift) lint_swift ;;
  kotlin) lint_kotlin ;;
  powershell) lint_powershell ;;
  arkts) lint_arkts ;;
  *) echo "usage: bash scripts/lint.sh shell|yaml|python|javascript|swift|kotlin|powershell|arkts [--update-baseline]" >&2; exit 2 ;;
esac
