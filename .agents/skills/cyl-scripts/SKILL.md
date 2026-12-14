---
name: cyl-scripts
description: "Use before running, creating, changing or deleting any script in this repository: read the scripts tag file in full, keep every script in the root scripts folder, search its catalog first, and decide after the task whether to keep the script (documented) or delete it."
---

> **Before any script operation, read [docs/instructions/scripts.md](../../../docs/instructions/scripts.md) in full**, every
> line (again when it changed). Read-only listing of `scripts/` is excepted.

# Scripts

1. Find the script in the catalog of the tag file (purpose, when to use it, how to run it and pass parameters, how to change it).
2. None fits: extend the closest script, or create a new one in `scripts/` (a subfolder for a family), with a header comment
   (what, `Usage:`, environment, exit status, platform, `UNVERIFIED` when never run). Never leave a script in the repository root,
   in `docs/` or in a platform folder.
3. Changing, publishing or deleting scripts are dry runs first; act only with the explicit flag (`--apply`, `--publish`).
4. After the task, decide keep or delete. Keep: add or update its catalog row in the same commit (scenario, command and parameters,
   how to change). Delete: remove it and its row in the same task.
5. Run `bash scripts/check-instruction-files.sh` after editing `AGENTS.md`, `instructions.md`, `CLAUDE.md` or a tag file.
