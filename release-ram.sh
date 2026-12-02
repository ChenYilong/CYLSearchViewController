#!/bin/sh
# Release RAM, macOS entry point (the Windows one is release-ram.ps1). Manual: docs/Release-RAM.md, section "macOS".
#
# Usage: sh release-ram.sh [--apply] [--force] [--restart UDID]... [--keep UDID]... [--keep-emulator SERIAL]...
#                          [--max N] [--finder] [--mirror] [--dim] [--reduce-transparency] [--hide-iterm]
#                          [--skip-apps] [--skip-emulators] [--skip-simulators]
#
# A plain run is a dry run: it prints what would happen and changes nothing. With --apply it runs, in this order:
#   1. scripts/release-ram/stop-apps.sh          CleanMyMac, devtools, IDEs, Obsidian, Xcode, Chrome, ..., watchman, Gradle
#   2. scripts/release-ram/stop-emulators.sh     Android emulators and the HarmonyOS emulator that no session keeps
#   3. scripts/release-ram/restart-simulators.sh shut down the inactive iOS simulators, restart --restart ones (at most --max, 2)
#   4. scripts/release-ram/finder-and-display.sh Finder, display mirroring, brightness, transparency, iTerm2 windows
# Each script can also run alone; see its header. Check first that no session debugs on a simulator or an emulator you
# are about to stop: protect those with --keep (iOS simulator UDID) and --keep-emulator (Android serial).
set -u
cd "$(dirname "$0")" || exit 1
DIR=scripts/release-ram

APPLY=""; FORCE=""; MAX=2
RESTART_ARGS=""; KEEP_ARGS=""; KEEP_EMU_ARGS=""
FINDER_ARGS=""
SKIP_APPS=0; SKIP_EMU=0; SKIP_SIM=0
while [ "$#" -gt 0 ]; do
  case "$1" in
    --apply) APPLY="--apply" ;;
    --force) FORCE="--force" ;;
    --restart) shift; RESTART_ARGS="$RESTART_ARGS --restart $1" ;;
    --keep) shift; KEEP_ARGS="$KEEP_ARGS --keep $1" ;;
    --keep-emulator) shift; KEEP_EMU_ARGS="$KEEP_EMU_ARGS --keep $1" ;;
    --max) shift; MAX=$1 ;;
    --finder) FINDER_ARGS="$FINDER_ARGS --finder" ;;
    --mirror) FINDER_ARGS="$FINDER_ARGS --mirror" ;;
    --dim) FINDER_ARGS="$FINDER_ARGS --dim" ;;
    --reduce-transparency) FINDER_ARGS="$FINDER_ARGS --reduce-transparency" ;;
    --hide-iterm) FINDER_ARGS="$FINDER_ARGS --hide-iterm" ;;
    --skip-apps) SKIP_APPS=1 ;;
    --skip-emulators) SKIP_EMU=1 ;;
    --skip-simulators) SKIP_SIM=1 ;;
    -h|--help) sed -n '2,16p' "$0"; exit 0 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
  shift
done

status=0
# The arguments are plain words (UDIDs, serials), so word splitting is wanted below.
# shellcheck disable=SC2086
{
  [ "$SKIP_APPS" -eq 1 ] || sh "$DIR/stop-apps.sh" $APPLY || status=1
  [ "$SKIP_EMU" -eq 1 ] || sh "$DIR/stop-emulators.sh" $APPLY $FORCE $KEEP_EMU_ARGS || status=1
  [ "$SKIP_SIM" -eq 1 ] || sh "$DIR/restart-simulators.sh" $APPLY $FORCE --shutdown-inactive --max "$MAX" $RESTART_ARGS $KEEP_ARGS || status=1
  [ -z "$FINDER_ARGS" ] || sh "$DIR/finder-and-display.sh" $APPLY $FINDER_ARGS || status=1
}
[ -n "$APPLY" ] && echo "Done. Tell every session on Windows and macOS: the emulators were restarted; if you were waiting for an emulator to debug, start the emulator debugging again."
exit "$status"
