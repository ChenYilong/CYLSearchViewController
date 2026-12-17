---
name: cyl-scripts
description: "Before running, writing, changing or deleting any script of this project: read the scripts tag file in full, check its registry for an existing script, keep scripts in the root scripts folder, and after the task delete the script or register it with when, how and which parameters."
---

# Scripts

Full rule: `docs/instructions/scripts.md` (tag `scripts`). **Read it in full, every line, before any script operation.**

1. Search the registry in that file, then `ls scripts`, before creating a script; extend an existing one when it nearly fits.
2. Every script of the project lives in the root `scripts/` folder; a throwaway one stays in the session's scratchpad.
3. After the task, decide: delete it, or keep it because a later task (CI, tests, release, a repeated check) needs it.
4. A kept script gets, in the same commit: a registry row (purpose, when to use it, parameters, how to change it), a header
   comment with a `Usage:` line, a clean `shellcheck` for `.sh`.
5. Run `bash scripts/check-scripts-registry.sh` before committing any change under `scripts/`; it fails for a script missing
   from the registry and for a row whose script does not exist.
