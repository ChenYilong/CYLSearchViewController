#!/bin/sh
# Release RAM, macOS: shut down the inactive iOS simulators and restart the ones this batch needs, even when one is busy.
#
# Usage: scripts/release-ram/restart-simulators.sh [--apply] [--force] [--restart UDID]... [--keep UDID]...
#                                                  [--max N] [--shutdown-inactive] [--timeout SECONDS]
#
#   (no --apply)         dry run: prints what would happen, changes nothing.
#   --restart UDID       shut this simulator down and boot it again (repeatable; at most --max in all).
#   --keep UDID          never touch this simulator (another session debugs on it); repeatable.
#   --shutdown-inactive  also shut down every booted simulator that is neither listed in --restart nor in --keep and has no
#                        debugger, xcodebuild or xctest process that names it ("inactive").
#   --max N              most simulators this script boots (default 2).
#   --force              stop a simulator that looks busy, and kill a hung one (see below). Without it a busy simulator is
#                        refused with the reason and the exit status becomes 1.
#   --timeout SECONDS    how long the polite `simctl shutdown` may take before it is forced (default 20).
#
# Forced restart, in three steps (only processes whose command line names the UDID are ever touched, never another device and
# never CoreSimulatorService, so the other simulators keep running):
#   1. `xcrun simctl shutdown UDID`, with a time limit;
#   2. when that fails or hangs: SIGCONT then SIGKILL on the simulator's own processes (`launchd_sim` and everything started
#      from the device folder), then `simctl shutdown` again; a simulator stuck in "Shutting Down" is released this way;
#   3. `xcrun simctl boot UDID` and `xcrun simctl bootstatus UDID -b` (waits until it has finished booting).
# Needs the real macOS session: `simctl` and `kill` do not reach other processes from inside a sandbox.
set -u

APPLY=0
FORCE=0
SHUTDOWN_INACTIVE=0
MAX=2
TIMEOUT=20
RESTART=""
KEEP=""

while [ "$#" -gt 0 ]; do
  case "$1" in
    --apply) APPLY=1 ;;
    --force) FORCE=1 ;;
    --shutdown-inactive) SHUTDOWN_INACTIVE=1 ;;
    --restart) shift; RESTART="$RESTART $1" ;;
    --keep) shift; KEEP="$KEEP $1" ;;
    --max) shift; MAX=$1 ;;
    --timeout) shift; TIMEOUT=$1 ;;
    -h|--help) sed -n '2,24p' "$0"; exit 0 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
  shift
done

say() { printf '%s\n' "$*"; }
act() {
  # act "description" command...: prints the description; runs the command only with --apply.
  desc=$1; shift
  if [ "$APPLY" -eq 1 ]; then say "do:   $desc"; "$@"; else say "would: $desc"; fi
}

in_list() { case " $2 " in *" $1 "*) return 0 ;; *) return 1 ;; esac; }

state_of() {
  xcrun simctl list devices | sed -n "s/.*(\\($1\\)) (\\([A-Za-z ]*\\)).*/\\2/p" | head -n 1
}

name_of() {
  xcrun simctl list devices | sed -n "s/^ *\\(.*\\) ($1) (.*/\\1/p" | head -n 1
}

booted_udids() {
  xcrun simctl list devices booted | sed -n 's/.*(\([0-9A-F-]\{36\}\)) (Booted).*/\1/p'
}

# Processes that belong to one simulator: its launchd_sim, and everything whose command line has the device folder.
sim_pids() {
  pgrep -f "CoreSimulator/Devices/$1" 2>/dev/null
}

# Why a simulator looks busy, or nothing: an app, a test host or a UI test runner is running in it (its executable sits in
# the device's Containers/Bundle/Application folder), or a debugger / xcodebuild / xctest process, or an attached
# `simctl launch --console` / `bootstatus`, names the UDID. For the second kind only the executable (first word) is
# compared, so a shell that merely contains these words does not count. A test run that names the simulator by name only,
# on a simulator with no app running yet, is not seen.
busy_reason() {
  ps -axo pid=,command= | awk -v u="$1" '
    index($0, u "/data/Containers/Bundle/Application") { print "app running: " substr($0, 1, 110); exit }
    index($0, u) {
      n = split($2, a, "/"); exe = a[n]
      if (exe ~ /^(debugserver|lldb|lldb-rpc-server|xcodebuild|xctest|xctestd)$/ ||
          (exe ~ /^(xcrun|simctl)$/ && $0 ~ /simctl (launch|bootstatus)/)) { print substr($0, 1, 120); exit }
    }'
}

shutdown_polite() {
  udid=$1
  xcrun simctl shutdown "$udid" >/dev/null 2>&1 &
  pid=$!
  waited=0
  while kill -0 "$pid" 2>/dev/null; do
    if [ "$waited" -ge "$TIMEOUT" ]; then { kill -9 "$pid"; wait "$pid"; } 2>/dev/null; return 1; fi
    sleep 1; waited=$((waited + 1))
  done
  wait "$pid"
}

kill_simulator_processes() {
  udid=$1
  pids=$(sim_pids "$udid")
  [ -n "$pids" ] || { say "      no process names $udid"; return 0; }
  # shellcheck disable=SC2086
  kill -CONT $pids 2>/dev/null     # a suspended process cannot die from SIGTERM; SIGKILL works, CONT lets it settle first
  # shellcheck disable=SC2086
  kill -KILL $pids 2>/dev/null
  say "      killed: $(printf '%s' "$pids" | tr '\n' ' ')"
}

stop_simulator() {
  udid=$1
  st=$(state_of "$udid")
  if [ "$st" != "Booted" ] && [ "$st" != "Shutting Down" ]; then say "      $udid is $st, nothing to stop"; return 0; fi
  if shutdown_polite "$udid"; then say "      shut down politely"; return 0; fi
  say "      polite shutdown failed or took over ${TIMEOUT}s: killing its processes"
  kill_simulator_processes "$udid"
  sleep 2
  xcrun simctl shutdown "$udid" >/dev/null 2>&1
  st=$(state_of "$udid")
  [ "$st" = "Shutdown" ] || say "      still $st after the kill (retry once, or restart CoreSimulatorService by hand)"
  [ "$st" = "Shutdown" ]
}

boot_simulator() {
  udid=$1
  xcrun simctl boot "$udid" >/dev/null 2>&1 || say "      boot reported an error (it may already be booted)"
  xcrun simctl bootstatus "$udid" -b >/dev/null 2>&1
  st=$(state_of "$udid")
  say "      state now: $st"
  [ "$st" = "Booted" ]
}

status=0

# 1. Restart the requested simulators (at most --max).
count=0
for udid in $RESTART; do
  count=$((count + 1))
  if [ "$count" -gt "$MAX" ]; then say "skip: $udid (more than --max $MAX simulators)"; continue; fi
  if in_list "$udid" "$KEEP"; then say "refuse: $udid is in --keep"; status=1; continue; fi
  nm=$(name_of "$udid")
  if [ -z "$nm" ]; then say "refuse: no simulator with id $udid"; status=1; continue; fi
  say "restart: $nm ($udid), now $(state_of "$udid")"
  why=$(busy_reason "$udid")
  if [ -n "$why" ] && [ "$FORCE" -eq 0 ]; then
    say "refuse: it looks busy: $why (use --force)"; status=1; continue
  fi
  [ -n "$why" ] && say "      busy, forced: $why"
  if [ "$APPLY" -eq 1 ]; then
    stop_simulator "$udid" || { status=1; continue; }
    boot_simulator "$udid" || status=1
  else
    say "would: shut down (force-kill its processes when it hangs), boot, wait for bootstatus"
  fi
done

# 2. Shut down the inactive simulators.
if [ "$SHUTDOWN_INACTIVE" -eq 1 ]; then
  for udid in $(booted_udids); do
    in_list "$udid" "$RESTART" && continue
    if in_list "$udid" "$KEEP"; then say "keep: $(name_of "$udid") ($udid) is in --keep"; continue; fi
    why=$(busy_reason "$udid")
    if [ -n "$why" ]; then say "keep: $(name_of "$udid") ($udid) looks active: $why"; continue; fi
    say "inactive: $(name_of "$udid") ($udid)"
    act "shut it down" stop_simulator "$udid" || status=1
  done
fi

say "booted now: $(booted_udids | tr '\n' ' ')"
exit "$status"
