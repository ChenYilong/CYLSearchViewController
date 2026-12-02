#!/bin/sh
# Release RAM, macOS: close the apps and background tools that hold RAM.
#
# Usage: scripts/release-ram/stop-apps.sh [--apply] [--grace SECONDS]
#
#   (no --apply)      dry run: lists what is running and what would be closed.
#   --grace SECONDS   how long an app may take to quit after the polite request before it is killed (default 8).
#
# Apps (graceful quit first, then kill what is still alive after the grace time, helpers included):
#   CleanMyMac, WeChat devtools, DevEco Studio (HarmonyOS IDE), Obsidian, Xcode, Android Studio, Google Chrome, TextExpander,
#   Bionic, MiniMax Code. Replace the list with RELEASE_RAM_APPS (one app name per line, as in /Applications/<name>.app);
#   with that variable set only the named apps are closed and the command line tools below are left alone.
# Keyword apps: every running app whose bundle path contains baidu, OneDrive, Copilot or JetBrains (case-insensitive; the path
#   of the .app, not its command line, so VS Code with a Copilot extension is not matched). Replace the pattern with
#   RELEASE_RAM_KEYWORDS (an extended regular expression, for example 'baidu|onedrive'); with RELEASE_RAM_APPS set the
#   keywords are off unless RELEASE_RAM_KEYWORDS is set as well.
# Command line tools: Metro's watchman (`watchman shutdown-server`), Gradle daemons (`gradle --stop`, then the leftover
#   GradleDaemon / KotlinCompileDaemon JVMs), opencode, llama-server.
#
# Never closes iTerm2 (use scripts/release-ram/finder-and-display.sh --hide-iterm) and never touches simulators or emulators
# (scripts/release-ram/restart-simulators.sh, stop-emulators.sh). An app with unsaved work can show a "save changes" dialog
# and is killed after the grace time: unsaved work is lost.
set -u

APPLY=0
GRACE=8
while [ "$#" -gt 0 ]; do
  case "$1" in
    --apply) APPLY=1 ;;
    --grace) shift; GRACE=$1 ;;
    -h|--help) sed -n '2,21p' "$0"; exit 0 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
  shift
done

APPS=${RELEASE_RAM_APPS:-"CleanMyMac X
CleanMyMac
wechatwebdevtools
DevEco-Studio
Obsidian
Xcode
Android Studio
Google Chrome
TextExpander
Bionic
MiniMax Code"}

say() { printf '%s\n' "$*"; }

# Running apps whose .app path matches the keyword pattern: prints one app name per line (the folder name without .app).
keyword_apps() {
  pattern=${RELEASE_RAM_KEYWORDS:-}
  [ -n "$pattern" ] || [ -n "${RELEASE_RAM_APPS:-}" ] || pattern='baidu|onedrive|copilot|jetbrains'
  [ -n "$pattern" ] || return 0
  # The outermost .app of each command line (a helper app inside another app is not listed on its own).
  ps -axo command= | awk '{ i = index($0, ".app/Contents/"); if (substr($0, 1, 1) == "/" && i > 0) print substr($0, 1, i + 3) }' |
    sort -u | grep -i -E "$pattern" | sed 's#.*/\(.*\)\.app$#\1#'
}

# pids of an app: its main executable and its helpers all live under <name>.app/Contents; the command line must start with
# that path, so a shell that only mentions the app does not count.
app_pids() {
  pgrep -f "^/.*/$1.app/Contents/" 2>/dev/null
}

KEYWORD_APPS=$(keyword_apps)
[ -z "$KEYWORD_APPS" ] || APPS=$(printf '%s\n%s\n' "$APPS" "$KEYWORD_APPS" | awk '!seen[$0]++')

running=""
OLD_IFS=$IFS
IFS='
'
for app in $APPS; do
  pids=$(app_pids "$app")
  [ -n "$pids" ] || continue
  running="$running
$app"
  if [ "$APPLY" -eq 1 ]; then
    say "quit: $app"
    # In the background: a blocked Apple event (permission prompt, save dialog) must not stop the script; the grace time
    # below decides.
    osascript -e "tell application \"$app\" to quit" >/dev/null 2>&1 &
  else
    say "would quit: $app ($(printf '%s\n' "$pids" | wc -l | tr -d ' ') processes)"
  fi
done
IFS=$OLD_IFS

if [ "$APPLY" -eq 1 ] && [ -n "$running" ]; then
  waited=0
  while [ "$waited" -lt "$GRACE" ]; do
    alive=0
    OLD_IFS=$IFS; IFS='
'
    for app in $running; do [ -n "$app" ] && [ -n "$(app_pids "$app")" ] && alive=1; done
    IFS=$OLD_IFS
    [ "$alive" -eq 0 ] && break
    sleep 1; waited=$((waited + 1))
  done
  OLD_IFS=$IFS; IFS='
'
  for app in $running; do
    [ -n "$app" ] || continue
    pids=$(app_pids "$app")
    [ -n "$pids" ] || continue
    say "kill (still alive after ${GRACE}s): $app"
    # shellcheck disable=SC2086
    kill -KILL $pids 2>/dev/null
  done
  IFS=$OLD_IFS
fi

# Command line tools (not when RELEASE_RAM_APPS limits the run to named apps).
if [ -n "${RELEASE_RAM_APPS:-}" ]; then
  [ -n "$running" ] || say "none of the named apps is running"
  exit 0
fi
if command -v watchman >/dev/null 2>&1 && pgrep -x watchman >/dev/null 2>&1; then
  if [ "$APPLY" -eq 1 ]; then say "stop: watchman"; watchman shutdown-server >/dev/null 2>&1; else say "would stop: watchman"; fi
fi
if pgrep -f 'GradleDaemon|KotlinCompileDaemon' >/dev/null 2>&1; then
  if [ "$APPLY" -eq 1 ]; then
    say "stop: Gradle and Kotlin daemons"
    command -v gradle >/dev/null 2>&1 && gradle --stop >/dev/null 2>&1
    pkill -f 'GradleDaemon|KotlinCompileDaemon' 2>/dev/null
  else
    say "would stop: Gradle and Kotlin daemons"
  fi
fi
if pgrep -x opencode >/dev/null 2>&1; then
  if [ "$APPLY" -eq 1 ]; then say "stop: opencode"; pkill -x opencode 2>/dev/null; else say "would stop: opencode"; fi
fi

if pgrep -x llama-server >/dev/null 2>&1; then
  if [ "$APPLY" -eq 1 ]; then say "stop: llama-server"; pkill -x llama-server 2>/dev/null; else say "would stop: llama-server"; fi
fi

[ -n "$running" ] || say "none of the listed apps is running"
exit 0
