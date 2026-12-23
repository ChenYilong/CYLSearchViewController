---
name: cyl-simulator-run
description: "Running an iOS simulator or Android/HarmonyOS emulator: read the run rules first, and stop the app and the simulator process when the test or screenshot run ends."
---

# Simulator and emulator runs

Read this before you boot or use any simulator or emulator. Full rule:
`docs/instructions/testing.md`, "Simulator and emulator runs: read the rules first, stop everything afterwards".

## Rule (owner, 2026-11-25)

After a simulator test or screenshot run ends, immediately terminate the app and stop the simulator process. Start them
again when you need them. Never leave the app running or the simulator booted after the run or after the task is done.

## Steps

1. Before the run: read this skill (or the testing rule above); boot only the device you need, by its UDID or serial.
2. Run the tests or take the screenshots in one batch (`static-code-then-one-test-batch`: write the code first, test once).
3. Right after the last screenshot or test result:
   - iOS: `xcrun simctl terminate <udid> <bundle id>`, then `xcrun simctl shutdown <udid>`.
   - Android: `adb -s <serial> shell am force-stop <package>`, then `adb -s <serial> emu kill`.
   - HarmonyOS: `hdc -t <target> shell aa force-stop <bundle name>`, then stop the emulator from DevEco's Device Manager
     (or `hdc -t <target> shell reboot` is NOT a stop; use the emulator's own stop).
4. Check nothing is left: `xcrun simctl list devices booted` (iOS), `adb devices` (Android).
5. Boot again only when the next run needs it.

## simslim first in a local CI dry run (2026-12-18)

1. `which simslim`; when missing: `brew install mobai-app/tap/simslim` (needs an arm64 Homebrew: `/opt/homebrew/bin/brew`).
2. Use `simslim list`, `on`, `boot`, `status`, `doctor`, `shutdown`, `delete` on your own UDID only (never `on`, `off` or `watch` on a simulator you did not create). It has no screenshot command:
   boot through `simslim`, then `xcrun simctl io <udid> screenshot <file>`.
3. `xcrun simctl` stays for `create`, `install`, `launch`, `status_bar` and inside the CI scripts. Full rule: `docs/instructions/ci-cd.md`.

## Never

- Never `xcrun simctl shutdown all` or kill another session's device: stop only the UDID or serial you started (other
  sessions share the machine; tell them first when one of theirs hangs, see `cyl-task-start`).
- Never leave a booted simulator, a running emulator or an app in the foreground "for later".

## Slim your own simulator (2026-12-18)

For a local CI dry run, or when several simulators run at once, slim your own simulator: `command -v simslim || brew install mobai-app/tap/simslim`, then `simslim on <udid> --preserve-boot-state` (`simslim off <udid>` restores it). It turns off background services only; screenshots stay `xcrun simctl io <udid> screenshot`. Never slim, watch or restore a simulator you did not create. Full rule: `docs/instructions/ci-cd.md`, "Simulators in a local CI dry run".
