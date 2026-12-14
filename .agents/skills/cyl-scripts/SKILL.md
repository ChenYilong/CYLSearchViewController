---
name: cyl-scripts
description: "Running, creating, changing, keeping or deleting any script of this project: read the scripts tag file in full first, look in its registry, keep every script in the root scripts folder, and document a kept script."
---

# Scripts

Rules and the registry of every script: [docs/instructions/scripts.md](../../../docs/instructions/scripts.md).
**Read that file in full, every line, before any script operation** (a summary does not count).

Steps:

1. Read the tag file. Look in its registry (and `ls scripts`) for a script that already does the job; extend it with a flag
   instead of adding a near-duplicate.
2. Scripts live only in the root `scripts/` folder (families in sub-folders such as `scripts/release-ram/`). A throwaway script
   goes in the session scratchpad and is deleted when the task ends.
3. Run with the right shell (`bash` on macOS, not zsh); anything that changes the world outside the working tree is a dry run
   until `--apply` / `--publish`.
4. After the task, decide: delete a one-task script; keep one that CI, tests, releases or documents will reuse, and in the same
   commit add its registry row (when to use, command, how to change it, every parameter) and a `Usage:` comment on top.
5. Check: `ls scripts scripts/release-ram` against the registry, `shellcheck scripts/*.sh`.
