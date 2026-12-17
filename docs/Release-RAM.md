# Release RAM

A manual for developers: how to free RAM on a development machine before a test or build batch, and how to restart the
emulators that the next batch needs. There is one section per operating system. Run the section that matches your machine
(Windows: [Windows](#windows); macOS: [macOS](#macos)). The scripts are in the repository root and in
[scripts/release-ram](../scripts/release-ram); run them by hand as shown below.

## Task (recorded 2026-11-26, owner)

English translation of the owner's order. The steps for the whole task:

1. Make sure no emulator is being debugged (no session uses an emulator), then close: the WeChat mini program devtools, the
   HarmonyOS emulator, the React Native watchman, Gradle, Obsidian, Android Studio, the Android emulator, Chrome, every
   Finder window.
2. Close the inactive emulators (inactive = no session is debugging on it); an inactive emulator is put to sleep or shut
   down. Close Bionic, opencode, MiniMax Code and TextExpander. Lower the brightness of every display to nearly black.
3. When it is done, send a message to every session on Windows and on macOS: "The emulators were restarted; if you were
   waiting for an emulator to debug, start the emulator debugging again."
4. The Windows section (written 2026-11-26) covers: close Obsidian, Android Studio, Chrome and Edge; restart the file
   browser and close all file browser windows; close the inactive emulators; restart the emulators that this task needs.
5. The macOS section (written 2026-12-02, English translation of the owner's order: "write everything in English; if the
   document and its Windows and macOS sections already exist with content, read it and run the section that matches this
   machine; if a section is missing, put the commands you ran into script files in the repository root, English names, with a
   manual for developers that links the scripts by relative path; then debug the scripts yourself, mainly the case that a
   simulator that is in use is still forced to restart"). The steps of that macOS task: close CleanMyMac, the WeChat mini
   program devtools and the HarmonyOS IDE, the HarmonyOS emulator, Gradle, Obsidian, Xcode, Android Studio, the Android
   emulator and Chrome; restart Finder and close every Finder window; close the inactive simulators (inactive = no session
   debugs on it), restart the iOS simulators and keep at most two; put every display in mirror mode; reduce transparency;
   hide every iTerm2 window and keep iTerm2 running in the background.
6. The newer wording of the same order (2026-12-02) adds to the generic task (steps 1 and 2): close the apps whose name
   contains the keyword baidu, close OneDrive, close the apps whose name contains Copilot, close the apps whose name contains
   JetBrains, reset the emulator locks, and close llama-server. The macOS scripts do all of it (see the macOS section). The
   Windows script does it since 2026-12-09: `stop-apps.ps1` matches the keywords baidu, Copilot and JetBrains and closes
   llama-server; OneDrive only with `-IncludeOneDrive` (repositories live in OneDrive here, closing it pauses their sync);
   `restart-emulators.ps1` removes the stale emulator locks.

## Windows

Scripts (all PowerShell 7, `pwsh`; run them from the repository root):

| Script | What it does |
|:---|:---|
| [release-ram.ps1](../release-ram.ps1) | Entry point: runs the four steps below in order. A plain run is a dry run. |
| [scripts/release-ram/stop-apps.ps1](../scripts/release-ram/stop-apps.ps1) | Closes Obsidian, Android Studio (`studio64`), Chrome, Edge, `llama-server` and every app whose name, product, company or description contains baidu, Copilot or JetBrains (`-Keywords`); OneDrive only with `-IncludeOneDrive`. Asks them to close first, kills what is still alive after 8 s (with the helper processes). Never closes its own process tree, the shell, services or programs under the Windows folder. |
| [scripts/release-ram/close-explorer-windows.ps1](../scripts/release-ram/close-explorer-windows.ps1) | Closes every File Explorer window; `-RestartShell` also restarts `explorer.exe`. |
| [scripts/release-ram/restart-emulators.ps1](../scripts/release-ram/restart-emulators.ps1) | Stops the Android emulator and/or the HarmonyOS emulator, even a busy or hung one, and starts it again. |
| [scripts/release-ram/set-brightness.ps1](../scripts/release-ram/set-brightness.ps1) | Optional: built-in display to near black; `-Restore` puts it back. |

### Run it

1. Check that nobody uses an emulator: ask the other sessions, look at `C:/w/heavy.lock` (the shared lock, a folder
   whose `owner` file names the holder) and at `adb devices`.
2. Dry run (changes nothing, lists what would happen):

   ```powershell
   pwsh -File ./release-ram.ps1
   ```

3. Do it. `-Force` restarts an emulator even when it looks busy (see below), `-Keep` protects emulators of other sessions:

   ```powershell
   pwsh -File ./release-ram.ps1 -Apply -Force -Keep emulator-5556
   ```

   Useful switches: `-RestartShell` (also restart `explorer.exe`, the taskbar flickers for about two seconds),
   `-SkipEmulators`, `-StopEmulatorsOnly`, `-Platform android|harmonyos|both` (default both), `-DimDisplay`.

4. Each step can be run alone, for example only the emulator step:

   ```powershell
   pwsh -File ./scripts/release-ram/restart-emulators.ps1 -Platform android -Force
   pwsh -File ./scripts/release-ram/restart-emulators.ps1 -Platform harmonyos -Force
   ```

   Defaults: Android AVD `CYL_Second_API_37` on port 5558 (serial `emulator-5558`), HarmonyOS instance `Mate 70 Pro`.
   Change them with `-Avd`, `-Port`, `-HvdName`. `-Headless` starts the Android emulator without a window (use it when a
   windowed start hangs).

### Restarting an emulator that is in use

The emulator step does not give up when the emulator is busy or hung. It stops it in three steps:

1. the polite stop: `adb -s emulator-<port> emu kill` (HarmonyOS: close the emulator window),
2. after 20 s, `taskkill /T /F` on the emulator process tree (also when the emulator is suspended and does not answer adb),
3. it removes the stale lock files of the AVD (`*.lock` in `%USERPROFILE%\.android\avd\<AVD>.avd`), because a killed
   emulator leaves them and the next start is refused ("already running"). It keeps them while another instance of the
   same AVD runs.

Without `-Force` the script refuses to stop an emulator that looks busy and says why: a held `C:/w/heavy.lock`, an
instrumentation or `uiautomator` process, a running Gradle `connected*AndroidTest`, an `hdc` shell running `aa test`, or
an Android emulator that does not answer adb (a frozen HarmonyOS emulator is not detected). With `-Force` it stops it
anyway.

Only the emulator on `-Port` (Android) or named `-HvdName` (HarmonyOS) is touched; an emulator listed in `-Keep` is never
stopped. Android emulators are told apart by their console port only: several sessions can run the same AVD side by
side.

### Limits

- External monitors cannot be dimmed by `set-brightness.ps1`: Windows has no built-in command for DDC/CI. Use the monitor
  buttons or a tool such as Monitorian or ControlMyMonitor. The script handles the built-in panel of a laptop only.
- The script does not message other sessions.
- Closing Chrome, Edge, Obsidian and Android Studio asks the app to close first, so an app can still show a "save changes"
  dialog; after 8 s it is killed, unsaved work is lost.

### After the run

Tell every session on Windows and on macOS (cross-session message): "The emulators were restarted; if you were waiting for an
emulator to debug, start the emulator debugging again."

### Test record (2026-11-26, Windows)

Run on this machine with the Android AVD `CYL_Second_API_37`, headless:

| Case | Result |
|:---|:---|
| Not running: the script starts the emulator and waits for `sys.boot_completed` | pass |
| Busy (held lock file) without `-Force` | refused, exit code 1, the emulator keeps running |
| Busy with `-Force` | emulator killed, stale locks removed, started again and booted (7 s with a snapshot) |
| Hung emulator (qemu suspended, adb does not answer) with `-Force` | polite stop failed, `taskkill /T /F` killed the process tree after 20 s, restarted, booted (44 s) |
| `-Keep emulator-5558` | refused to stop it |
| `-StopOnly` | stopped, not started |
| `emulator-5556` of another session | untouched in every case |
| `stop-apps.ps1` (tested on Notepad), `close-explorer-windows.ps1` (a window opened for the test) | pass |
| `set-brightness.ps1` | dry run only: this machine has no built-in display with WMI brightness control |
| Real run on the owner's order (`-Apply -RestartShell`, emulators `-Force -Headless`) | `explorer.exe` was restarted, Android `emulator-5558` started, the HarmonyOS emulator `Mate 70 Pro` stopped (`Emulator.exe -stop`) and started again (about 9 s to start, boots in about a minute, `hdc list targets` shows `127.0.0.1:5555`); `emulator-5556` untouched |
| HarmonyOS start | the first version failed: `Emulator.exe` needs `-hvd "<name>" -path <instances folder> -imageRoot <image folder>` (`Emulator.exe -h`); fixed, override the folders with `CYL_HVD_PATH` and `CYL_HVD_IMAGE_ROOT` |
| Closing Obsidian, Android Studio, Chrome, Edge for real | not exercised: none of them was running at the time |

### Test record (2026-12-01, Windows)

Two bugs found before any emulator was stopped, both fixed:

- The script matched Android processes by AVD name **or** port. With several instances of one AVD, `-Apply -Force` would
  have killed the other sessions' emulators too, also those listed in `-Keep`, and removed their lock files. The
  2026-11-26 rows "`-Keep`" and "untouched" do not hold for emulators that share the AVD.
- `C:/w/heavy.lock` is now a folder: the script raised an error and printed no holder.

A third was found by the tests below and fixed: a frozen emulator was stopped without `-Force`.

Android: `CYL_Second_API_37`, headless, test emulator on 5558 and a second instance on 5560 standing for another
session. In every case on 5558 the 5560 `qemu` process stayed the same.

| Case | Result |
|:---|:---|
| Not running: start while 5560 runs the same AVD | pass, booted |
| Build lock held, without `-Force` | refused, holder printed, emulator kept |
| Build lock held, with `-Force` | restarted and booted (33 s) |
| `uiautomator events` running, without / with `-Force` | refused / restarted and booted (32 s) |
| `qemu` suspended, without `-Force` | failed at first (it was stopped); after the fix refused as "does not answer adb" |
| `qemu` suspended, with `-Force` | `taskkill /T /F` after 20 s, restarted, booted (66 s) |
| `-Keep emulator-5558` with `-Force` | refused |
| `-Port 5560 -StopOnly -Force` | stopped 5560 |
| Real `emulator-5556` of another session, lock held by a third (closed on the owner's decision) | refused without `-Force`, stopped with it |

HarmonyOS: `Mate 70 Pro`.

| Case | Result |
|:---|:---|
| Not running: start | pass, `hdc` reported the boot completed |
| Build lock held, without `-Force` | refused, process kept |
| Build lock held, with `-Force` | stopped, started again (new process) |
| `Emulator.exe` suspended, with `-Force` | killed after 20 s, started again, boot completed |

Rest of the run (`-Apply -SkipEmulators -RestartShell`): Obsidian, Android Studio, Chrome and Edge were not running and
no File Explorer window was open, so only `explorer.exe` was restarted. Closing those four apps is still not exercised.

Stays up: at first the script started `emulator-5558` without `-gpu`, and without `-read-only` when no other instance ran.
It booted, but twice it was gone a short time later (no exit code was recorded; the second time within a minute, after
another session had taken the build lock). The script now always starts with `-read-only -no-snapshot
-gpu swiftshader_indirect`. With these flags, headless:

| Case | Result |
|:---|:---|
| Restart through the script, then watch | still running after 10 min |
| `qemu` suspended, restart with `-Force`, then watch | new instance still running after 4 min (13:01 NZDT) |

The cause of the two disappearances is not proven. Not retested with these flags: another instance of the AVD
starting beside it, and a windowed start.

### Test record (2026-12-08, Windows)

Real run on the owner's order: `pwsh -File ./release-ram.ps1 -Apply -Force -RestartShell`. The owner said that no
emulator was being debugged. Obsidian, Android Studio, Chrome and Edge were not running. Other sessions' `emulator-5556`
(`Medium_Phone_API_37.0`) was never touched.

| Case | Result |
|:---|:---|
| Dry run: the HarmonyOS emulator looked busy (an `hdc` shell ran `aa test`, `hilog` or `uitest`) | refused without `-Force`, as designed |
| File Explorer: close the window, restart `explorer.exe` | pass |
| HarmonyOS `Mate 70 Pro` with `-Force` (busy) | stopped and started again, twice (about 1 min to boot; not confirmed with `hdc`, which is not on `PATH`) |
| Android `emulator-5558`, AVD `CYL_Second_API_37`, headless, `swiftshader_indirect` | **fail**: the process exits within 40 s with code -1073741819 (0xC0000005); the script waits 240 s and reports "did not finish booting" |
| Same, `-gpu off` | the same crash |
| Same, `-gpu angle_indirect` and `swangle_indirect`, headless, and a windowed start with `swiftshader_indirect` | the process stays up, but adb shows `offline` for more than 8 min; `adb reconnect offline` does not help |
| HarmonyOS emulator stopped, then Android started again | the same: not the cause |
| AVD `Medium_Phone_API_37.0` on port 5560 beside the running 5556 | did not appear in `adb devices` within 3 min |

State at the end: `emulator-5558` is not running, the stuck process tree was ended with `taskkill /T /F`. The cause is not
found. Not tried: a reboot of the machine (this ends the other sessions' emulators and tools), a cold boot of the AVD with
its data wiped, and a different emulator version. Until then a second Android emulator cannot be started on this machine
while `emulator-5556` (running since 2026-12-02) is up. Not changed: the script and its flags.

## macOS

Scripts (POSIX `sh`; run them from the repository root; every script is a dry run unless you pass `--apply`):

| Script | What it does |
|:---|:---|
| [release-ram.sh](../release-ram.sh) | Entry point: runs the four scripts below in order. |
| [scripts/release-ram/stop-apps.sh](../scripts/release-ram/stop-apps.sh) | Quits CleanMyMac, the WeChat devtools, DevEco Studio, Obsidian, Xcode, Android Studio, Chrome, TextExpander, Bionic and MiniMax Code, and every running app whose `.app` path contains baidu, OneDrive, Copilot or JetBrains (a polite quit first, a kill after `--grace` seconds, 8 by default); stops watchman, the Gradle and Kotlin daemons, opencode and llama-server. |
| [scripts/release-ram/stop-emulators.sh](../scripts/release-ram/stop-emulators.sh) | Stops the Android emulators (`adb emu kill`, then the process after 20 s) and the HarmonyOS emulator that you do not `--keep`, then removes the stale `*.lock` files of every Android virtual device whose emulator is not running (the emulator lock reset). |
| [scripts/release-ram/restart-simulators.sh](../scripts/release-ram/restart-simulators.sh) | Restarts the iOS simulators you name, even a busy or hung one, and shuts down the inactive ones. |
| [scripts/release-ram/finder-and-display.sh](../scripts/release-ram/finder-and-display.sh) | Finder (close all windows, restart), mirror all displays, dim them, Reduce transparency, hide the iTerm2 windows. |

### Run it

1. Check that nobody uses a simulator or an emulator you are about to stop: ask the other sessions, then look at
   `xcrun simctl list devices booted` and `adb devices`. Write down the UDIDs and serials that must stay.
2. Dry run (changes nothing, lists what would happen):

   ```sh
   sh release-ram.sh --restart <UDID> --keep <UDID of another session>
   ```

3. Do it. `--restart` may be given twice (at most `--max` simulators are booted, 2 by default), `--force` also restarts a
   simulator or an Android emulator that looks busy, `--keep` and `--keep-emulator` protect the ones of other sessions:

   ```sh
   sh release-ram.sh --apply --force --restart <UDID> --keep <UDID> --finder --mirror --reduce-transparency --hide-iterm
   ```

   Display actions are opt-in (`--finder`, `--mirror`, `--dim`, `--reduce-transparency`, `--hide-iterm`), and
   `--skip-apps`, `--skip-emulators`, `--skip-simulators` leave a step out.

4. Each script runs alone; its header lists the options. Only the simulator step, for one device:

   ```sh
   sh scripts/release-ram/restart-simulators.sh --apply --force --restart <UDID>
   sh scripts/release-ram/restart-simulators.sh --apply --keep <UDID> --shutdown-inactive
   ```

   Run one app only, without the command line tools: `RELEASE_RAM_APPS="Calculator" sh scripts/release-ram/stop-apps.sh --apply`.

### Restarting a simulator that is in use

The simulator step does not give up when the simulator is busy or hung. It touches only the UDIDs you name (and, with
`--shutdown-inactive`, the booted ones that nothing marks as in use), never CoreSimulatorService, so the other simulators
keep running:

1. `xcrun simctl shutdown <UDID>` with a time limit (`--timeout`, 20 s by default),
2. when that fails or hangs: `SIGCONT` then `SIGKILL` on the processes whose command line names the device folder
   (`launchd_sim` and the apps and test hosts inside the simulator; a suspended `launchd_sim` is handled), then
   `simctl shutdown` again,
3. `xcrun simctl boot <UDID>` and `xcrun simctl bootstatus <UDID> -b`, which waits until the boot has finished.

Without `--force` the script refuses a simulator that looks busy, prints why and exits with status 1. "Busy" means: an app,
a test host or a UI test runner runs in it (its executable lies in the device's `Containers/Bundle/Application` folder), or
a `debugserver`, `lldb`, `xcodebuild` or `xctest` process, or an attached `simctl launch` / `bootstatus`, names the UDID.
A test run that names the simulator only by its name, before any app runs in it, is not seen: use `--keep`.

### Limits

- External monitors cannot be dimmed by `--dim` (the `brightness` tool, `brew install brightness`, answers built-in panels);
  use the monitor buttons or a DDC tool such as MonitorControl.
- `--reduce-transparency` writes `com.apple.universalaccess`; macOS may refuse it for Terminal, then turn it on in System
  Settings > Accessibility > Display. `--mirror` changes the display layout permanently until you change it back.
- Apple events (`quit`, Finder, iTerm2) need the Automation permission for your terminal; the first run can show a prompt.
- The scripts do not message other sessions. The HarmonyOS emulator is found by `CYL_HARMONY_EMULATOR_PATTERN` (default
  `' -hvd |Huawei/Sdk.*[Ee]mulator'`), which no HarmonyOS emulator has been checked against on macOS.
- Keyword apps: the match is on the path of the `.app` folder, not on its command line (VS Code with a Copilot extension is not
  matched). Change the pattern with `RELEASE_RAM_KEYWORDS='baidu|onedrive'`; check it first with a dry run, because a keyword
  such as `jetbrains` also matches every IDE installed under a `JetBrains` folder. `llama-server` and `opencode` are stopped
  by process name (`pkill -x`); a copy of them under another name is not found.
- The lock reset removes `*.lock` files and folders in `$ANDROID_AVD_HOME` (default `~/.android/avd`) only for a device that
  has no emulator process; it cannot tell a lock of a crashed process on another machine (a shared home) from a live one.
- Quitting an app asks it to close first; an app with unsaved work can show a "save changes" dialog and is killed after the
  grace time: unsaved work is lost.

### After the run

Tell every session on Windows and on macOS (cross-session message): "The emulators were restarted; if you were waiting for an
emulator to debug, start the emulator debugging again."

### Test record (2026-12-02, macOS)

Machine: macOS 27.3, Xcode 27.2, simulator iPhone 18 Pro (iOS 27.2) of this session, `shellcheck` clean at warning level.
Another session's simulator was booted all the time and stayed untouched in every case.

| Case | Result |
|:---|:---|
| Simulator shut down: `--restart` | pass, booted, `bootstatus` returned |
| An app runs in it, without `--force` | refused ("app running: ..."), the simulator kept |
| An app runs in it, with `--force` | polite shutdown, booted again |
| Hung: `launchd_sim` suspended (`SIGSTOP`), `--force --timeout 8` | polite shutdown timed out after 8 s, `launchd_sim` and the app killed, booted again with a new `launchd_sim` |
| `--shutdown-inactive` | dry run only: it would have shut down another session's simulator that nothing marks as in use |
| `stop-apps.sh` on Calculator (`RELEASE_RAM_APPS`) | pass: quit politely in about 1 s |
| Keyword match: `RELEASE_RAM_KEYWORDS=calculator` with `RELEASE_RAM_APPS=NoSuchApp`, Calculator open | pass: found by its `.app` path, quit, gone |
| Keyword dry run with `chrome\|obsidian`, and the default keywords | pass: listed once each (duplicates of the app list removed); the default keywords matched nothing on this Mac |
| `llama-server` block with a renamed copy of `sleep` | pass: stopped (the block, not the whole script, because a full run would also quit Obsidian and Chrome) |
| Lock reset with a fake `ANDROID_AVD_HOME` (two devices, one with `multiinstance.lock` and `hardware-qemu.ini.lock`) | pass: dry run lists, `--apply` removes only those two; the other device untouched; no running emulator to protect (`adb` is absent here), so the protection of a running device is not tested |
| `finder-and-display.sh`, `stop-emulators.sh`, `release-ram.sh` | dry runs only; the Swift mirror snippet type-checks |
| Real runs of Finder restart, mirroring, dimming, Reduce transparency, hiding iTerm2, closing the real apps, stopping an Android or HarmonyOS emulator | not exercised |

Bugs found while testing, all fixed: the busy check matched the shell that ran the test because its text named the UDID (now
only the executable counts); a process started with `simctl spawn` shows no UDID, so "busy" now looks for apps in the device
folder; the HarmonyOS pattern matched processes of the iOS simulator runtime (now excluded); the app match matched a shell
that only mentioned the app, and `tell application ... to quit` started the app when it was not running (now the command line
must start with the app path, and the quit runs in the background); an app list override still stopped watchman and opencode
(now it limits the run to the named apps).

### Cause of the failed `emulator-5558` start (found 2026-12-08, Windows, fixed in the script)

Symptom: `emulator-5558` (AVD `CYL_Second_API_37`) never boots while another Android emulator runs. The `qemu` process
stays up, uses no CPU (0.0 s in 5 s, 275 MB of 4096 MB resident), prints no kernel line with `-show-kernel`, and `adb
devices` shows `offline` for ever. Earlier runs ended with exit code -1073741819 (0xC0000005) or with `offline`; the GPU
flags, a windowed start and stopping the HarmonyOS emulator did not matter.

Cause: a `netsimd.exe` (the emulator's Wi-Fi and Bluetooth simulator, one daemon shared by all Android emulators of the
user) started by `emulator-5556` on 2026-12-02 had hung. Every new emulator starts its own `netsimd`, which finds the old
one holding the lock and prints `Timed out waiting for daemon to initialize`; the emulator keeps retrying (6 to 8 starts in
80 s) and the guest never runs. Evidence: the same emulator command booted in about 30 s right after ending only that
`netsimd` process (PID 39704); `emulator-5556` kept running (`sys.boot_completed` 1 before and after). A cloned fresh AVD,
removing the 4 GB `snapshots/default_boot/ram.img`, `-feature -QuickbootFileBacked`, a private `TEMP` and
`-netsim-args "-i 2 ..."` did not help.

Fix in [scripts/release-ram/restart-emulators.ps1](../scripts/release-ram/restart-emulators.ps1):

1. `Repair-StaleNetsim` runs before an Android start. It starts a probe `netsimd -l`: a healthy daemon lets it exit at once
   (measured 0.0 s); a hung one makes it print the timeout or wait. A hung daemon is ended only with `-Force` (without it
   the script warns). An emulator that uses it keeps running but loses its simulated Wi-Fi and Bluetooth until it restarts.
2. Watchdog: when `adb devices` shows the emulator `offline` for 45 s while a `netsimd` runs, with `-Force` the script ends
   `netsimd` and the launched emulator, removes the AVD locks and starts it once more; without `-Force` it warns.

Manual check without the script: `Get-Process netsimd` (note the start time), then `C:\Android\Sdk\emulator\netsimd.exe -l`
in a console; `Timed out waiting for daemon to initialize` means the daemon is hung, end it with `Stop-Process -Id <pid>`.

Disk space: this machine's `C:` had only 6.9 GB free (of about 930 GB; `C:\w` alone is 133 GB of worktrees). The emulator
refuses to create a userdata partition below its need (`Not enough space to create userdata partition`), so a fresh AVD
cannot start. It did not cause this failure (freeing 4 GB changed nothing) but keep at least 15 GB free.

| Case (2026-12-08, `emulator-5556` of another session running) | Result |
|:---|:---|
| Healthy daemon, `-Force -Headless` | probe says "answers", emulator booted |
| Daemon suspended (`NtSuspendProcess`), probe | the probe still exits at once (it only reads the config): not detected |
| Same, watchdog with `-Force` | offline 45 s, `netsimd` ended, emulator started again and booted (about 3 min in total) |
| Same, without `-Force` (2026-12-09) | after 45 s it warned "emulator-5558 is still offline after 45 s and netsimd is running ... run again with -Force" and ended nothing; a run with `-Force` then brought the emulator back (booted) |
| Real hung `netsimd` (PID 39704), probe by hand | printed the timeout; ended by hand, then booted in about 30 s |

### Test record (2026-12-09, Windows): `stop-apps.ps1` keywords

| Case | Result |
|:---|:---|
| Dry run with the defaults | nothing matched: no Baidu, Copilot, JetBrains or llama-server process was running |
| `-Apps @() -Keywords notepad`, Notepad open | closed (117 MB) |
| `-Keywords PowerShell -DryRun` (the script's own shell) | nothing listed: protected |
| `-Keywords 'Microsoft Corporation' -DryRun` | at first it listed `lsass`, `winlogon`, `dwm` and `svchost`; after the guard (session 0 and the Windows folder skipped) only user apps such as `Widgets` and `msedgewebview2`. Use narrow keywords |
| Closing a real Baidu, Copilot or JetBrains app | not exercised: none was running |

### Test record (2026-12-12, Windows): run on the owner's order, forced restart of a busy emulator

The owner said that no emulator was being debugged. Before the run: no emulator, no `adb` device, `C:/w/heavy.lock` free, Obsidian,
Android Studio, Chrome, Edge and `llama-server` not running, no File Explorer window open, 205 GB free on `C:`. The section above was
read and run as written, no script was changed: `pwsh -File ./release-ram.ps1 -Apply -Force -RestartShell -Keep emulator-5556`.

| Case | Result |
|:---|:---|
| Dry run first | listed only the Copilot app (241 MB) and the two emulator starts |
| Copilot app (`copilotapp`, 9 processes) | asked to close, still alive after 8 s, killed |
| `explorer.exe` restart | pass |
| Android `emulator-5558` (`CYL_Second_API_37`) not running | started, `sys.boot_completed` 1 |
| HarmonyOS `Mate 70 Pro` not running | started; `hdc list targets` shows `127.0.0.1:5555`, `bootevent.boot.completed` true |
| Android emulator in use (`adb shell uiautomator events` running), `restart-emulators.ps1 -Platform android` without `-Force` | refused: "looks busy; nothing was stopped"; the emulator kept running |
| The same with `-Force` | `[busy]` reported, `emu kill` did not stop it within 20 s, the process was killed, the stale `multiinstance.lock` removed, started again and booted; 51 s in all |

After the run the owner's message was sent to the 16 interactive Windows sessions and the Remote Control macOS sessions that were
not offline (cloud sessions and offline ones were skipped). Not exercised: closing Obsidian, Android Studio, Chrome, Edge,
a Baidu or JetBrains app (none was running), a hung (suspended) emulator, an emulator of another session.

Not run: the `Free-RAM.ps1 -FreeDisk` commands that the owner pasted with this order. They belong to the CYLDeallocBlockExecutor
repository (`Free-RAM.ps1` in its worktree), delete models, Downloads and the Chrome cache (`-OneDrive` also the OneDrive folders)
and are not part of the Release RAM steps; they need the owner's explicit order.
