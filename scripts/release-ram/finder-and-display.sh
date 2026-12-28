#!/bin/sh
# shellcheck disable=SC2329 # existing: functions invoked indirectly (lint/README.md)
# Release RAM, macOS: Finder windows, display settings and the iTerm2 windows.
#
# Usage: scripts/release-ram/finder-and-display.sh [--apply] [--finder] [--mirror] [--dim] [--reduce-transparency]
#                                                  [--hide-iterm]
#
#   (no --apply)           dry run: prints what each chosen action would do.
#   --finder               close every Finder window and restart Finder (`killall Finder`).
#   --mirror               show every display as a mirror of the main display (CoreGraphics, through a Swift one-liner).
#   --dim                  brightness of every display to 2 % (needs the `brightness` tool: `brew install brightness`;
#                          external monitors do not answer it, use their buttons or a DDC tool such as MonitorControl).
#   --reduce-transparency  turn on Accessibility > Display > Reduce transparency.
#   --hide-iterm           hide every iTerm2 window; the app and its sessions keep running in the background.
#
# Without any action flag nothing is chosen. Every action needs the real macOS session (Apple events and display changes
# do not work from inside a sandbox) and, for --reduce-transparency, a Terminal that may control System Settings.
set -u

APPLY=0
DO_FINDER=0; DO_MIRROR=0; DO_DIM=0; DO_TRANSPARENCY=0; DO_ITERM=0
while [ "$#" -gt 0 ]; do
  case "$1" in
    --apply) APPLY=1 ;;
    --finder) DO_FINDER=1 ;;
    --mirror) DO_MIRROR=1 ;;
    --dim) DO_DIM=1 ;;
    --reduce-transparency) DO_TRANSPARENCY=1 ;;
    --hide-iterm) DO_ITERM=1 ;;
    -h|--help) sed -n '2,19p' "$0"; exit 0 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
  shift
done

say() { printf '%s\n' "$*"; }
act() {
  desc=$1; shift
  if [ "$APPLY" -eq 1 ]; then say "do:   $desc"; "$@"; else say "would: $desc"; fi
}

finder_close_and_restart() {
  osascript -e 'tell application "Finder" to close every window' >/dev/null 2>&1
  killall Finder >/dev/null 2>&1
}

mirror_displays() {
  # Configure every online display except the main one as a mirror of the main display.
  swift /dev/stdin <<'SWIFT'
import CoreGraphics
var count: UInt32 = 0
CGGetOnlineDisplayList(0, nil, &count)
var ids = [CGDirectDisplayID](repeating: 0, count: Int(count))
CGGetOnlineDisplayList(count, &ids, &count)
let main = CGMainDisplayID()
var config: CGDisplayConfigRef?
CGBeginDisplayConfiguration(&config)
for id in ids where id != main { CGConfigureDisplayMirrorOfDisplay(config, id, main) }
CGCompleteDisplayConfiguration(config, .permanently)
print("displays online: \(ids.count), mirrored onto display \(main)")
SWIFT
}

dim_displays() {
  if ! command -v brightness >/dev/null 2>&1; then say "      the brightness tool is missing: brew install brightness"; return 1; fi
  brightness -l 2>/dev/null | sed -n 's/^display \([0-9a-fx]*\): brightness.*/\1/p' | while read -r id; do
    brightness -d "$id" 0.02 >/dev/null 2>&1 && say "      display $id at 2 %"
  done
}

reduce_transparency() {
  defaults write com.apple.universalaccess reduceTransparency -bool true 2>/dev/null \
    || say "      macOS refused the setting: turn it on in System Settings > Accessibility > Display"
}

hide_iterm() {
  osascript -e 'tell application "System Events" to set visible of process "iTerm2" to false' >/dev/null 2>&1
}

[ "$DO_FINDER" -eq 1 ] && act "close every Finder window and restart Finder" finder_close_and_restart
[ "$DO_MIRROR" -eq 1 ] && act "mirror all displays onto the main display" mirror_displays
[ "$DO_DIM" -eq 1 ] && act "dim every display to 2 %" dim_displays
[ "$DO_TRANSPARENCY" -eq 1 ] && act "turn on Reduce transparency" reduce_transparency
[ "$DO_ITERM" -eq 1 ] && act "hide the iTerm2 windows (the app keeps running)" hide_iterm
exit 0
