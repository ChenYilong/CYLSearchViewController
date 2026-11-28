# Task Log

Tasks that have no better home in `docs/` are logged here (`AGENTS.md`,
"Task log before every task"). A task that belongs to a feature is logged in
that feature's document instead. Each entry starts as `TODO` before the work
begins and becomes `DONE` when it ends.

## DONE (2026-11-12): log every task in docs/ before starting it

- Context: the user runs several Claude sessions on this repository at once,
  and a session can stop mid-task (context limits, restarts, another session
  taking over a branch or the simulator). The next session needs to find
  what was asked and how far it got.
- Requirements:
  - Write the rule into the instruction files (`AGENTS.md`,
    `instructions.md`, folder `instructions.md` files) and the skills, in
    English.
  - Before any task: find the most suitable document in `docs/`, add the
    task there marked `TODO`, with the detailed context, the user's
    requirements and the user's prompt; then start the task.
  - When the task ends, mark it done.
  - Purpose: no context is lost when a task is interrupted.
- Prompt (verbatim): "写入instructions相关文件，skills相关文件，开始任何任务前总是找到docs里的合适文档，现将任务标记为TODO ，给出任务详细上下文以及我的要求，我的提示词，再开始任务，目的是防止任务中断后，丢失上下文，无法找到上下文。任务结束后再标记TODO为已完成。"
- Prompt (English): "Write into the instruction files and the skill files:
  before starting any task, always find a suitable document in docs/, first
  mark the task as TODO with the task's detailed context, my requirements
  and my prompt, then start the task. The purpose is to avoid losing the
  context when a task is interrupted. When the task ends, mark the TODO as
  done."
- Result: the rule is in `AGENTS.md` ("Task log before every task"),
  `instructions.md`, `docs/instructions.md`, the folder `instructions.md`
  files (`CYLSearchExample/`, `CYLSearchExampleTests/`,
  `Sources/CYLSearchViewController/`, `scripts/`) and all seven `cyl-*`
  skills; `cyl-docs` adds how to pick the document. This entry was logged
  first (commit `eb0ce70`), as the rule requires. Branch
  `feat/search-bar-view`.

## DONE (2026-11-29): merge PR #6, then PR #5, after CI (merged 2026-11-11 UTC)

- Context: PR #6 (`docs/todo-sweep` → `feat/search-bar-view`) holds one
  commit, `29fdf24`: the scene life cycle (the example did not launch when
  built with the iOS 27 SDK), page titles that renamed their tabs, and
  `scripts/public-api-doc-coverage.sh`. PR #5 (`feat/search-bar-view` →
  `master`) holds CYLSearchBarView, the CYLTabBarController example and the
  search bar placement rule. The duplicate tab bar integration that was on
  `docs/todo-sweep` was dropped (local tag `backup/todo-sweep-935da41`).
- Requirements: wait until CI has finished, merge #6 into
  `feat/search-bar-view`, then wait for #5's CI and merge #5 into `master`.
- Prompt (verbatim): "CI结束后，合并分支，以下分支 #5 feat/search-bar-view → master … #6 docs/todo-sweep → feat/search-bar-view (its source)"
- Prompt (English): "After CI finishes, merge these branches: #5
  feat/search-bar-view → master, and #6 docs/todo-sweep →
  feat/search-bar-view."
- Status: #6 passed CI (6/6 jobs, run 43112176663) and was merged into
  `feat/search-bar-view` (merge commit `51a0e39`). #5 is merged too (`gh pr view` 2026-11-29: #6 merged
  2026-11-11T22:58:08Z, #5 merged 2026-11-11T23:36:53Z).

## DONE (2026-11-29): commit the unfinished `instructions.md` rewrite as work in progress

- Context: on `docs/agents-tag-format` (PR #18), `AGENTS.md` is already in the tag format (`65d3558`, `52c6bed`). The root
  `instructions.md` rewrite was started but not finished, and was left uncommitted.
- Prompt (verbatim): "提交本地未完成的代码，commit push pr中写好为什么没写完就commit了，别人应该从哪里写。"
- Prompt (English): "Commit the unfinished local code and push; in the PR, explain why it was committed unfinished and where
  others should continue."
- Status: committed as work in progress. Remaining work:
  1. Add the `docs-lookup` and `reply-greeting` headings to `instructions.md` (`AGENTS.md` has them).
  2. Use the `AGENTS.md` layout: `## <Heading> (tag: ...)` with bullets, links only in a final tag table.
  3. Check that every rule removed from the old `instructions.md` exists in a `docs/instructions/<tag>.md` file. Check these first:
     the Podfile header and `post_install` snippets, the comment form for each language, the AppIcon and launch screen rule,
     the Issue #1317 inset details, and the CYLTabBarController integration steps. Move anything missing into its tag file
     instead of deleting it.
  4. Keep `instructions.md` under 200 lines (87 now).

## DONE (2026-11-29): finish the WIP `instructions.md` rewrite

- Context: continues the entry of 2026-11-28 above, on `docs/agents-tag-format` (PR #18), from commit `2e3c1fa`.
- Requirements: do the four remaining items of that entry; move missing rules into tag files instead of deleting them.
- Prompt (verbatim): "finish the WIP"
- Prompt (English): "finish the WIP"
- Status: done in `0f72b62`. `instructions.md` uses the `AGENTS.md` layout with all 12 tags, links only in the final table,
  104 lines. Rules dropped by the WIP rewrite were appended to six tag files. Checked by comparing the old
  `instructions.md` (`2e3c1fa^`) with the tag files, and with `git diff --check`; no build run (documents only).

## TODO (2026-11-29): merge PR #11 first, then bring PR #18 up to date

- Context: PR #11 (`feat/harmonyos-parity` → `master`) and PR #18 (this branch → `master`) both change the agent files.
- Requirements: PR #11 merges first. This entry sets the order only; merging needs the owner's go-ahead.
- Prompt (verbatim): "先合 #11"
- Prompt (English): "Merge #11 first."
- Status (checked 2026-11-29): #11 is mergeable with `master` (clean); its iOS run on `4998019` was still pending. A trial
  merge of this branch onto `feat/harmonyos-parity` conflicts in `AGENTS.md`, `instructions.md`,
  `docs/instructions/skills.md` and `docs/task-log.md`.
- Remaining: after #11 is merged, merge `master` into this branch and resolve the four files, keeping the rules of both
  sides (including the `memory` tag). PR #16 is based on `feat/harmonyos-parity`: keep that branch until #16 is
  retargeted.

## DONE (2026-11-29): the reply greeting names the Git project folder

- Context: the `reply-greeting` rule says `<folder>` is the session's working folder. A reply read that as the folder the
  agent was launched in (`Hi, macOS/chenyilong:`), but the owner starts the agent there and then changes into a project.
- Requirements: `<folder>` is the name of the project's Git folder.
- Prompt (verbatim):

  > Fixing an ambiguity in the agent documentation; the bug is described as follows:
  > The agent documentation requires that every response begin with a greeting, but this is only partially correct...
  > ⏺ Hi, macOS/chenyilong:
  > The macOS part is correct, but the second half is incorrect. ‘chenyilong’ refers to the path where the agent process was
  > launched. I always use the ‘cd’ command to navigate to the directory containing the actual Git project when the agent
  > starts up; I would expect you to use the name of the Git project folder instead.
  > For example: ⏺ Hi, macOS/CYLTabBarController:
  > In this case, ‘CYLTabBarController’ should be replaced with the name of this project’s Git folder.

- Prompt (English): the original is English.
- Status: done. The rule is fixed in `AGENTS.md`, `instructions.md` and `docs/instructions/reply-greeting.md`; a search
  of `.agents` found no copy of the rule. Documents only. Other repositories with this rule were not changed.

## DONE (2026-11-29): limit file reads to this repository (`read-scope`)

- Context: while looking for copies of the `reply-greeting` rule, an agent script read instruction files all over the
  folder above this repository, far outside the project, until the owner stopped it.
- Requirements: state in the agent documents that file reads are limited to this repository by default; anything outside
  needs the owner's authorization; the boundary is the Git project named in the reply greeting; write it in English.
- Prompt (verbatim): "修复该问题， 在agent 文档中，标注， 默认文件读取操作限制在本仓库路径下的文件，避免超过 本项目范围， 超过的话， 需要我的授权。 禁止不经允许超出我的git仓库所在范围进行文件阅读操作。 具体git仓库范围，以 本agent文件中打招呼时候追加的文件夹， 项目名为准。 全英文写入agent 合适章节"
- Prompt (English): "Fix this problem. State in the agent documents that file reads are limited by default to files under
  this repository's path, so they do not go beyond this project; going beyond needs my authorization. Reading files
  outside the scope of my Git repository without permission is forbidden. The Git repository's scope is the folder, the
  project name, that this agent file appends to the greeting. Write it in English in a suitable section of the agent
  file."
- Status: done. New `read-scope` tag in `AGENTS.md` and `instructions.md`, full rule in
  `docs/instructions/read-scope.md`. Documents only. This is a written rule; no hook or permission setting enforces it.

## DONE (2026-11-29): enforce `read-scope` (now `file-scope`) with a hook; stop parent `instructions.md` injection

- Context: `read-scope` is only a written rule, and the vault's existing prompt hook can still put parent
  `instructions.md` files into the conversation.
- Requirements: add a hook or permission setting that enforces the read limit; when `.git/NO_AUTO_SYNC` exists, the
  existing hook must not put parent `instructions.md` files into the conversation. The owner's request names that hook,
  so reading and changing it (and the settings that register the hooks) is authorized.
- Prompt (verbatim): "fix 添加用来强制限制读取的 hook 或权限设置。笔记库现有的 hook 还可能自动把上级 instructions.md 送进对话。 根据 .git/NO_AUTO_SYNC; 来进行判断， 如果有 该文件，就禁止 自动把上级 instructions.md 送进对话"
- Prompt (English): "Fix: add a hook or permission setting that enforces the read limit. The note vault's existing hook may also put
  parent instructions.md files into the conversation. Decide by .git/NO_AUTO_SYNC: if that file exists, forbid putting
  parent instructions.md into the conversation automatically."
- Status: done. The vault already had both changes when this session read it (file times 11:22:58 to 11:23:06; not
  written by this session, author not identified), so no vault file was edited here. In this repository the tag was
  renamed from `read-scope` to `file-scope`, which `file_scope.py` looks for.
- Evidence (hooks run with invented input): an inside Read gets no prompt; an outside Read, Grep, `cat` and `cd ..` get
  `ask`; `instructions_hook.py` injected only this repository's two files for an inside Read and nothing for an outside
  one.
- The same tests showed no prompt with the working directory at the vault root. Fixed in the vault's `file_scope.py`
  (additive change by this session: remember the session's last repository; backup kept outside the repository). Seven
  invented-input cases passed, including an outside Read after the working directory returned to the vault root.
- Remaining gaps: paths inside scripts such as `python3 -c`; checkouts whose `AGENTS.md` lacks the tag.

## TODO (2026-11-29): merge PR #11 (go-ahead given)

- Context: follows "merge PR #11 first, then bring PR #18 up to date" above.
- Requirements: merge PR #11 into `master` after its CI passes; keep `feat/harmonyos-parity` (PR #16 is based on it).
- Prompt (verbatim): "合并 #11"
- Prompt (English): "Merge #11."
- Status: started.

## TODO (2026-11-29): retest the read-scope hooks

- Context: other sessions changed the vault's `file_scope.py` and `instructions_hook.py` after the last test.
- Requirements: test both hooks again as they are now; do not change them.
- Prompt (verbatim): "retest the hooks"
- Prompt (English): the original is English.
- Status: done; the hooks were not changed (SHA-1 prefixes `a03785dc` `file_scope.py`, `be036463`
  `instructions_hook.py`).
- Evidence (invented input, throwaway repositories, removed afterwards): 21 of 21 expected-behavior cases passed
  (outside reads ask, also after the working directory moves; owner `cd`; scratchpad, memory folder, linked worktree,
  malformed input). 4 known gaps confirmed: a session never in a repository, `python3 -c`, `$(...)`, bare `cd`. 1 false
  prompt: a path in heredoc text. Injection: without `NO_AUTO_SYNC` a test repository got its parent's
  `instructions.md`; with it only its own; this repository got nothing from outside. A session at the vault root still
  gets outside `instructions.md` files. No live permission prompt was verified.
- `docs/instructions/file-scope.md` was corrected to this behavior.
