# Reply greeting (tag: `reply-greeting`)

Added 2026-11-28 by the owner. Applies to every reply in this repository.

1. Start every reply with a greeting, then give the answer.
2. Format: `Hi, <OS>/<folder>:`
   - `<OS>`: the operating system of the session (`macOS`, `Windows`, `Linux`).
   - `<folder>`: the folder name of the Git project being worked in (clarified 2026-11-29).
     - Take the project at the current directory, after any `cd`: the last path component of
       `git rev-parse --show-toplevel`. In a subfolder of the project, still use the project's folder name.
     - In a linked worktree, use the main repository's folder name.
     - Do not use the folder the agent was launched in. Only when no Git project is in play, use the current folder's
       name.
3. Example: the agent is launched in `/Volumes/obsidian/chenyilong/chenyilong`, then changes into the Git project
   `CYLTabBarController` below it. The reply starts with `Hi, macOS/CYLTabBarController:`, not
   `Hi, macOS/chenyilong:`.
