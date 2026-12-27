#!/bin/sh
# shellcheck disable=SC2009 # existing: ps output is filtered on more than the process name (lint/README.md)
# Release RAM, macOS: close the Android emulators and the HarmonyOS emulator that no session uses.
#
# Usage: scripts/release-ram/stop-emulators.sh [--apply] [--keep SERIAL]... [--force]
#
#   (no --apply)    dry run.
#   --keep SERIAL   never stop this Android emulator (for example emulator-5554, another session debugs on it); repeatable.
#   --force         stop an Android emulator that looks busy (an instrumentation or uiautomator process runs on it, or a
#                   Gradle `connected*AndroidTest` runs). Without it a busy emulator is kept and the exit status becomes 1.
#
# Android: `adb -s <serial> emu kill` (polite), and after 20 s the emulator's own process (found by its console port) is
# killed. HarmonyOS: the emulator process whose command line matches CYL_HARMONY_EMULATOR_PATTERN (extended regular
# expression, default ' -hvd |Huawei/Sdk.*[Ee]mulator'), polite SIGTERM first and SIGKILL after 20 s. iOS simulator and
# CoreSimulator processes are never matched. Only the processes of the named emulators are touched.
#
# Lock reset: after the emulators are stopped, the stale lock files of every Android virtual device that has no running emulator
# are removed (`*.lock` files and folders in <avd home>/<name>.avd, for example `hardware-qemu.ini.lock` and `multiinstance.lock`),
# because a killed emulator leaves them and the next start then refuses to run. The avd home is $ANDROID_AVD_HOME, else
# ~/.android/avd. A device whose emulator runs (also one kept with --keep) keeps its locks.
set -u

APPLY=0
FORCE=0
KEEP=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    --apply) APPLY=1 ;;
    --force) FORCE=1 ;;
    --keep) shift; KEEP="$KEEP $1" ;;
    -h|--help) sed -n '2,20p' "$0"; exit 0 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
  shift
done

say() { printf '%s\n' "$*"; }
status=0

if command -v adb >/dev/null 2>&1; then
  for serial in $(adb devices 2>/dev/null | sed -n 's/^\(emulator-[0-9]*\)[[:space:]]*device.*/\1/p'); do
    case " $KEEP " in *" $serial "*) say "keep: $serial (--keep)"; continue ;; esac
    busy=$(adb -s "$serial" shell 'ps -A 2>/dev/null | grep -E "instrument|uiautomator"' 2>/dev/null | head -n 1)
    if [ -n "$busy" ] && [ "$FORCE" -eq 0 ]; then
      say "refuse: $serial looks busy: $busy (use --force)"; status=1; continue
    fi
    if [ "$APPLY" -eq 0 ]; then say "would stop: $serial"; continue; fi
    say "stop: $serial"
    adb -s "$serial" emu kill >/dev/null 2>&1
    port=${serial#emulator-}
    waited=0
    while adb devices 2>/dev/null | grep -q "^$serial"; do
      [ "$waited" -ge 20 ] && break
      sleep 1; waited=$((waited + 1))
    done
    if adb devices 2>/dev/null | grep -q "^$serial"; then
      say "      still there after 20 s: killing its process"
      pkill -KILL -f "qemu-system.*-port $port|emulator.*-port $port" 2>/dev/null
    fi
  done
else
  say "adb not found: Android emulators skipped"
fi

pattern=${CYL_HARMONY_EMULATOR_PATTERN:-' -hvd |Huawei/Sdk.*[Ee]mulator'}
harmony_pids() {
  ps -axo pid=,command= | grep -E "$pattern" | grep -v -e CoreSimulator -e 'grep -E' -e 'release-ram' | awk '{print $1}'
}
pids=$(harmony_pids)
if [ -n "$pids" ]; then
  if [ "$APPLY" -eq 0 ]; then
    say "would stop: HarmonyOS emulator ($(printf '%s' "$pids" | tr '\n' ' '))"
  else
    say "stop: HarmonyOS emulator"
    # shellcheck disable=SC2086
    kill -TERM $pids 2>/dev/null
    waited=0
    while [ -n "$(harmony_pids)" ] && [ "$waited" -lt 20 ]; do sleep 1; waited=$((waited + 1)); done
    # shellcheck disable=SC2046
    [ -z "$(harmony_pids)" ] || kill -KILL $(harmony_pids) 2>/dev/null
  fi
else
  say "no HarmonyOS emulator is running"
fi

# Lock reset (see the header).
avd_home=${ANDROID_AVD_HOME:-$HOME/.android/avd}
for dir in "$avd_home"/*.avd; do
  [ -d "$dir" ] || continue
  name=$(basename "$dir" .avd)
  if ps -axo command= | grep -E "(qemu-system|emulator)[^ ]* .*-avd $name( |$)|(qemu-system|emulator)[^ ]* -avd $name( |$)" | grep -v grep >/dev/null 2>&1; then
    say "keep locks: $name (its emulator is running)"; continue
  fi
  for lock in "$dir"/*.lock; do
    [ -e "$lock" ] || continue
    if [ "$APPLY" -eq 0 ]; then say "would remove lock: $lock"; else say "remove lock: $lock"; rm -rf "$lock"; fi
  done
done
exit "$status"
