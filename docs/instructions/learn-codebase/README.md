# Codebase memory: learn-codebase notes and claude-mem

> **AI agents: read this whole file before running `learn-codebase`** (`AGENTS.md`, tag `memory`). It is written in English only, at the owner's request; this is an exception to the bilingual documentation rule.
>
> The claude-mem behaviour below was checked against **claude-mem 17.0.2 on Windows and macOS on 2026-11-29**, from its minified source, logs and one real setup. It is not official documentation. Check it again after an upgrade.

Placeholders: `<repo>` is the repository root, `<project>` the claude-mem project name, `<version>` the installed claude-mem version, `~` your home folder.

## 0. Before every run: check the watch root (preflight)

Run this check **before the first file is read**. The notes only reach claude-mem if `~/.claude-mem/settings.json` has a watch root for this repository; a run without it writes notes that are never imported.

The field is `CLAUDE_MEM_MEMORY_WATCH_ROOTS`: a **string** that holds a JSON array, one entry per project on this computer. It must contain an entry for this repository, and an entry for another project does not count. Example with placeholders (paths and names are yours; this repository's entry is the second one):

```json
"CLAUDE_MEM_MEMORY_WATCH_ROOTS": "[{\"path\":\"<other-repo>/docs/instructions/learn-codebase\",\"project\":\"<other-project>\"},{\"path\":\"<repo>/docs/instructions/learn-codebase\",\"project\":\"CYLSearchViewController\"}]"
```

An entry belongs to this repository when **both** hold:

- its `path` resolves to `<repo>/docs/instructions/learn-codebase` (after `~` expansion), or to a folder that contains `OUTPUT_DIR` when the request names another output folder (section 3);
- its `project` is the project name of this repository (section 2, "Project name"; `CYLSearchViewController` by default).

Check it with this read-only script. Save it outside the repository, run it **from inside `<repo>`**, with the output folder as an optional first argument and the project name as an optional second one:

```python
import json, os, pathlib, subprocess, sys

repo = pathlib.Path(subprocess.check_output(["git", "rev-parse", "--show-toplevel"], text=True, encoding="utf-8").strip()).resolve()
out = (repo / (sys.argv[1] if len(sys.argv) > 1 else "docs/instructions/learn-codebase/notes")).resolve()
project = sys.argv[2] if len(sys.argv) > 2 else repo.name
data_dir = pathlib.Path(os.environ.get("CLAUDE_MEM_DATA_DIR") or pathlib.Path.home() / ".claude-mem")
settings = data_dir / "settings.json"
data = json.loads(settings.read_text(encoding="utf-8-sig"))
raw = data.get("CLAUDE_MEM_MEMORY_WATCH_ROOTS") or ""
roots = json.loads(raw) if raw.strip() else []
for r in roots:
    root = pathlib.Path(r["path"]).expanduser().resolve()
    if r.get("project") == project and (out == root or root in out.parents):
        print("OK:", r["project"], "->", root)
        sys.exit(0)
print("MISSING: no watch root for project", project, "that contains", out)
print("Other entries:", [r.get("project") for r in roots])
sys.exit(1)
```

What to do with the result:

1. **`OK`:** go on with the run.
2. **`MISSING`:** stop. Do not read the code yet. Add the entry with the script in section 4.1 (it appends, keeps the other projects' entries and backs the file up), restart the worker (section 4.2), verify (section 4.3), and run this check again. Tell the owner that the worker was restarted, because it affects every session that uses claude-mem.
3. **The file or the field is missing, or it is not valid JSON:** stop and tell the owner; do not create or repair `settings.json` yourself.
4. **The entry has the right path but another `project`:** do not add a second entry for the same path. Tell the owner, because records would be saved under a project name that this repository's sessions do not search.

The check reads a file outside the repository (`~/.claude-mem/settings.json`); the owner asked for it, so it is allowed for this one file. Do not print other projects' paths or names into notes, commits or pull requests: they are machine-specific (section 5).

## 1. Notes in this folder

**Decision (2026-12-16): keep one set of notes, not one folder per run.** The notes live in `docs/instructions/learn-codebase/notes/` with stable file names. Each run updates only the files whose area changed, and no date appears in a folder or file name. The reasons are in section 7.

- `notes/report.md` is the entry point: the commit that was read, the date, the state of each area, and the open leads.
- `notes/notes-<area>-<n>.md` are the per-area reading notes (one area per agent).
- `notes/CHANGES.md` is an append-only log with one short entry per run: date, commit range, areas re-read, skills updated. It is the only place where dates accumulate.
- **The notes are unverified.** Nothing was built, run or tested. Defect claims are leads (some are guesses). The ones listed in `docs/task-log.md` were checked again in the source but not reproduced. Check the current code before acting.
- Each note starts with a header: the commit read, the date, and "unverified". If that commit is far behind `HEAD`, re-read before you trust the note.
- **Migration (done 2026-12-16):** the first snapshot `learn-codebase-2026-11-29/` was deleted when `notes/` was first written; git history keeps it. The notes are English only.

## 2. A new computer

If the notes are already committed, you do **not** need to run `learn-codebase` again to get them into claude-mem:

1. Install claude-mem and [Bun](https://bun.sh). The claude-mem worker needs Bun; without it the worker does not start (`~/.claude-mem/CAPTURE_BROKEN` records why).
2. Clone the repository and pull the branch that has this folder.
3. Add the watch root (section 4), restart the worker and verify.

Run `learn-codebase` again only when you want fresh notes for newer code.

**Project name.** By default claude-mem names a project after the git repository's root folder, so a session started inside `<repo>` uses `CYLSearchViewController` if you kept that folder name. A session started in a non-git parent folder uses the parent folder's name (here it was `GitHub`). `CLAUDE_MEM_PROJECT_NAME_SOURCE=git-remote` uses `owner/repo` from the `origin` remote instead, and `CLAUDE_MEM_PROJECT_ENVIRONMENTS` can override the name. Start sessions in `<repo>`, and give the watch root the same project name. A session under another name does not see these records in its startup timeline; search with the `project` argument.

## 3. Running `learn-codebase`: where the output goes

The `learn-codebase` skill has no output path option, and no setting moves only the deliverables folder:

- claude-mem's deliverables bucket is `<data dir>/deliverables/<project>/`. The data folder is `CLAUDE_MEM_DATA_DIR` (default `~/.claude-mem`). Changing it moves **everything** (database, settings, logs), so do not change it for this.
- **So name the folder in your prompt.** The owner chooses it per request (see "Request format" below); with no path given, use `docs/instructions/learn-codebase/notes/`.

#### Request format

The owner's request carries two parameters. Both are read before the first file is read:

| Parameter | Meaning | Default |
| --- | --- | --- |
| `OUTPUT_DIR` | Folder, relative to the repository root (or absolute), where the notes, `report.md` and `CHANGES.md` are written | `docs/instructions/learn-codebase/notes/` |
| `SKILLS_DIR` | Folder of the skills that are updated while reading | `docs/instructions/skills/` |

Example request (replace the two values; a mode of `weekly` or `release <tag>` selects the routine in section 7):

```text
Read AGENTS.md and docs/instructions/learn-codebase/README.md, then run learn-codebase for this repository.
Mode: weekly            (or: release <tag>)
OUTPUT_DIR: docs/instructions/learn-codebase/notes/
SKILLS_DIR: docs/instructions/skills/
Update the notes in OUTPUT_DIR in place (stable file names, no dates in names); re-read only the areas changed since the commit in OUTPUT_DIR/report.md; append one entry to OUTPUT_DIR/CHANGES.md.
While reading, update the matching skill in SKILLS_DIR as soon as a change is verified (README section 8), not at the end.
Keep every file under 64 KB. Do not write into ~/.claude-mem/deliverables.
Do not commit the notes until I approve.
```

How an agent must handle the parameters:

- The `learn-codebase` skill has no output option of its own, so **every agent in the run gets `OUTPUT_DIR` and `SKILLS_DIR` in its own prompt**, verbatim. An agent never chooses another folder.
- Check `OUTPUT_DIR` before writing: it must stay inside the repository, must not be `~/.claude-mem/deliverables`, and must not be git-ignored (section 3 rules). If it is outside the repository, tell the owner that the memory watch root (section 4) points at `docs/instructions/learn-codebase` and will not import it.
- If `OUTPUT_DIR` is not `docs/instructions/learn-codebase/notes/`, say so in `report.md` and in `CHANGES.md`, and tell the owner to add a watch root for it (section 4.1) if the notes should reach claude-mem.
- Create `OUTPUT_DIR` when it is missing; never write dates into names.

Rules for the output:

| Rule | Reason |
| --- | --- |
| Update the same files in place; never create a dated folder | Git history is the record of old runs; a second copy only adds stale records to search (section 7) |
| Split files so each is at most 64 KB | The memory watcher skips larger files |
| Do not write into `~/.claude-mem/deliverables` yourself | Files written there are not recorded as deliverables: the Stop hook rejects paths outside the session folder and the temp folders, and nothing there is watched |
| Do not add this folder to `.gitignore` or `.git/info/exclude` | By the hook code, an ignored file inside the session folder counts as a deliverable and is copied into the bucket |
| Do not register the files as `work_product` (or as a work-state value that is just their path) | A registered file is copied into the bucket, which makes a second copy that does not stay in sync |
| Put the repository name in work-state list names | Sessions with the same project name share lists; a list named only `learn-codebase` was mistaken for another repository's |

How to run it:

- This repository is large (the 2026-11-29 snapshot needed 55 files and about 1.4 MB of notes). One context cannot hold it. Split it by area among read-only agents: iOS core, Android core, HarmonyOS core, Mini Program, Flutter plugin, React Native library, the example apps, tests, scripts and CI, Android ports.
- Check for saved progress first, and confirm it belongs to **this** repository.
- Leave out vendored copies and generated files, and list them with the reason. Check that the extension filter includes every source type (`.mjs` was missed once).
- Make each agent record, per file, the total lines and the lines read, and compare with the real line counts. This is a consistency check, not proof of reading.
- Read the newest code. If your checkout has unrelated uncommitted changes, leave them alone.
- Mark every defect claim as unverified, checked in the source, or reproduced.

## 4. Configure `CLAUDE_MEM_MEMORY_WATCH_ROOTS`

This setting makes claude-mem import the Markdown files of a folder as memory records. It is **per computer** and is never committed.

- File: `~/.claude-mem/settings.json` (or `settings.json` in your data folder).
- Value: a **string** that contains a JSON array, so it is JSON inside JSON:

```json
"CLAUDE_MEM_MEMORY_WATCH_ROOTS": "[{\"path\":\"~/code/CYLSearchViewController/docs/instructions/learn-codebase\",\"project\":\"CYLSearchViewController\"}]"
```

- Each entry needs `path` (absolute, or starting with `~/`) and `project`. At most **8** entries. Other projects may already have entries: **append, never replace**. Another session may edit the file at the same time, so read it right before you write.
- Point at `docs/instructions/learn-codebase`, not at all of `docs/`.
- Per root: only `.md` files, at most 64 KB each, up to 500 files, subfolders about 8 levels deep; symbolic links and names that start with a dot are skipped.

### 4.1 Add the entry

Save this as a temporary file outside the repository (for example `add_watch_root.py`) and run it **from inside `<repo>`**: `python3 <path>/add_watch_root.py` (on Windows `py -3`; plain `python3` may be a Microsoft Store stub). It backs the file up, keeps other entries and does nothing if the entry exists.

```python
import json, os, pathlib, re, subprocess, sys, time

repo = pathlib.Path(subprocess.check_output(["git", "rev-parse", "--show-toplevel"], text=True, encoding="utf-8").strip())
folder = repo / "docs" / "instructions" / "learn-codebase"
project = sys.argv[1] if len(sys.argv) > 1 else repo.name
data_dir = pathlib.Path(os.environ.get("CLAUDE_MEM_DATA_DIR") or pathlib.Path.home() / ".claude-mem")
settings = pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else data_dir / "settings.json"
assert folder.is_dir(), f"missing folder: {folder}"

raw = settings.read_bytes()
text = raw.decode("utf-8-sig")
data = json.loads(text)
current = data.get("CLAUDE_MEM_MEMORY_WATCH_ROOTS") or ""
roots = json.loads(current) if current.strip() else []
if any(pathlib.Path(r["path"]).expanduser() == folder for r in roots):
    sys.exit("already configured")
assert len(roots) < 8, "claude-mem allows at most 8 watch roots"
roots.append({"path": str(folder), "project": project})
value = json.dumps(json.dumps(roots, separators=(",", ":")))

pattern = r'("CLAUDE_MEM_MEMORY_WATCH_ROOTS"\s*:\s*)"(?:[^"\\]|\\.)*"'
new_text, count = re.subn(pattern, lambda m: m.group(1) + value, text)
if count != 1:  # the key is missing: rewrite the whole file with it added
    data["CLAUDE_MEM_MEMORY_WATCH_ROOTS"] = json.loads(value)
    new_text = json.dumps(data, indent=2, ensure_ascii=False) + "\n"
json.loads(new_text)

backup = settings.with_name(f"{settings.name}.bak-watchroots-{time.strftime('%Y%m%d-%H%M%S')}")
backup.write_bytes(raw)
bom = b"\xef\xbb\xbf" if raw.startswith(b"\xef\xbb\xbf") else b""
settings.write_bytes(bom + new_text.encode("utf-8"))
for r in roots:
    print(r["project"], "->", r["path"])
print("backup:", backup.name)
```

The first argument sets another project name; the second sets another settings file (useful for a trial run on a copy).

### 4.2 Restart the worker

The worker reads watch roots only when it starts. The restart affects every session that uses claude-mem.

```sh
bun "$HOME/.claude/plugins/cache/thedotmack/claude-mem/<version>/scripts/worker-service.cjs" restart
```

This is the path of a Claude Code plugin install. If `CLAUDE_MEM_WORKER_URL` is set, restart the worker where it runs. Do not kill the process by hand.

### 4.3 Verify

1. `~/.claude-mem/worker.pid` shows a new process ID and a port.
2. `http://127.0.0.1:<port>/api/health` returns HTTP 200.
3. `~/.claude-mem/logs/claude-mem-<date>.log` (the date may be the UTC date) has one line per file: `Manual observation saved {... project=<project>, title=Memory file: ...}`.
4. A memory search with `project=<project>` finds the notes.

Every later edit of a watched file is saved as a **new revision**. We saw no step that replaces the older record, so expect older revisions in searches. This also happens when `git pull` changes the files. We did not test whether deleting a file removes its records, so do not assume it does. Moving or deleting the notes does not remove the observations claude-mem made while the agents were reading code.

### 4.4 What reads the notes

- The watcher imports them into claude-mem's database. We found no sign that claude-mem scans the deliverables folder.
- An AI agent does not read these files by itself: open them when the task needs them, or name the path in your prompt.

## 5. Remove private information, then commit

**This repository is public. Get the owner's approval before the notes are committed.** A push cannot be reliably taken back.

1. **Follow the repository rules first:** add the `TODO` entry in `docs/task-log.md` and push it, read `docs/instructions/git.md` in full, and check the open pull request. Leave machine paths out of a quoted prompt and say that you did.
2. **Leave out machine-specific files.** Anything about your computer's setup (claude-mem settings, database or log contents, other projects, session names) stays local unless the owner asks for it; then remove those details first. On 2026-11-29 the owner asked for the whole folder, so `FAQ.md` (a Chinese question-and-answer record of the first setup) was committed in cleaned form.
3. **Clean the text:**

| Remove | Replace with |
| --- | --- |
| Home folder paths, user name, cloud-drive folder names | `<home>`, or a path relative to the repository |
| Temporary folders, scratchpads, temporary worktree paths | Paths relative to the repository |
| Email addresses, tokens, keys, passwords | Remove them; a real secret that was already pushed must be revoked |
| Session IDs, local pipe or socket addresses, process IDs | Remove them |
| Names and details of unrelated private projects | Remove them |

4. **Scan.** Save this outside the repository as `scan_notes.py` and run `python3 <path>/scan_notes.py docs/instructions/learn-codebase`. It reads every file type and exits with 1 when something matches.

```python
import pathlib, re, sys

home_name = re.escape(pathlib.Path.home().name)
patterns = {
    "user name": rf"(?i)(?<![\w.]){home_name}(?![\w])",
    "home path": r"(?i)(?:[A-Z]:[\\/]+Users[\\/]|/(?:Users|home)/\w)",
    "drive path": r"(?<![A-Za-z])[A-Za-z]:(?:\\+|/)(?=\w)",
    "temp path": r"(?i)(?:AppData[\\/]|[\\/]scratchpad[\\/]|/private/var/\w|/tmp/\w)",
    "email": r"[\w.+-]+@[\w-]+\.[A-Za-z]{2,}",
    "secret": r"(?:ghp_[A-Za-z0-9]{20,}|github_pat_\w{20,}|(?<![A-Za-z])sk-[A-Za-z0-9_-]{20,}|AKIA[0-9A-Z]{16}|BEGIN [A-Z ]*PRIVATE KEY)",
    "assignment": r"(?i)(?:password|passwd|secret|token)\s*[=:]\s*['\"]?[A-Za-z0-9+/_-]{8,}",
}
hits = 0
for path in sorted(pathlib.Path(sys.argv[1]).rglob("*")):
    if not path.is_file():
        continue
    for number, line in enumerate(path.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
        for name, pattern in patterns.items():
            match = re.search(pattern, line)
            if match:
                hits += 1
                print(f"{name}: {path}:{number}: {line[max(0, match.start() - 60):match.end() + 40]}")
    if path.suffix == ".md" and path.stat().st_size > 64 * 1024:
        print(f"over 64 KB (not ingested): {path}")
print("hits:", hits)
sys.exit(1 if hits else 0)
```

Check every hit by reading it. If your home folder name is a common word or your public GitHub handle, expect extra hits. Looser patterns gave these **false positives** on 2026-11-29: the `sk-` inside `task-log.md`, the field name `restartToken:`, and the public package name `io.github.chenyilong`. A path that the code itself uses (for example a build script's mirror folder) may stay.

**A clean scan is not a review.** Patterns miss things; also read the files.

5. **Mark the notes.** Put a notice at the top of every note: the commit that was read, that nothing was built or tested, and that the claims are unverified. List what was checked and how.
6. **Commit and push** by the `git` rules (English Commitizen message, the owner's author line). Run the repository's docs checks (this repository has no docs navigation script; `scripts/ci-docs-only.sh` only decides whether a change is docs-only). Never use `git add -A` here: add the reviewed files by name, so local-only files stay out. Then mark the `TODO` done.

### Avoid the pull trap

Write and commit the notes **in the same checkout** that the watch root points at. On 2026-11-29 the notes stayed untracked in the main checkout while cleaned copies were committed from a temporary worktree: `git pull` then refuses to overwrite the untracked files. To recover:

1. Copy `docs/instructions/learn-codebase` to a backup folder outside the repository, check the copy, then remove the folder from the checkout.
2. Save or commit any other local changes without discarding them.
3. Pull.
4. Copy back only files that exist nowhere on the remote and must stay local, and keep them out of every commit.

## 6. Checklist (every run; sections 9 and 10 are the mirror and plugin steps)

- [ ] Preflight (section 0) printed `OK` for this repository and project name; if it printed `MISSING`, the watch root was added and the worker restarted first.
- [ ] Session started in `<repo>`; project name known.
- [ ] `OUTPUT_DIR` and `SKILLS_DIR` given to every agent (section 3, request format); output folder: `docs/instructions/learn-codebase/notes/` (in place, no date in names); `CHANGES.md` entry added.
- [ ] Every `.md` file is at most 64 KB; the folder is not git-ignored or registered as `work_product`.
- [ ] Watch root appended (not replaced), worker restarted, import verified in the log.
- [ ] Owner approved publishing; machine-specific files left out; scan run and files read.
- [ ] Every note marked unverified; `task-log.md` updated; committed and pushed.
- [ ] Skills updated for every changed public API or integration step (section 8), or the entry in `CHANGES.md` says why none changed.
- [ ] `scripts/spm-mirror-README.md` (the mirror's front page) refreshed from the verified skills (section 9), then skill edits merged into the source branch and synced to the mirror `<project>-Swift` (section 9); mirror commit and `claude plugin validate .` result recorded in `CHANGES.md`.

## 7. Why one set of notes, not one folder per run (evaluation, 2026-12-16)

The plan is a run every week and one more before every release, which is 50+ runs a year. Option A is a dated folder per run (`learn-codebase-YYYY-MM-DD/`); option B is one stable set of files updated in place. Numbers: the one real snapshot of this repository (2026-11-29) is 55 files and about 1.4 MB.

| Criterion | A: dated folder per run | B: one set, updated in place |
| --- | --- | --- |
| Repository size | About 1.4 MB of notes per run, so about 70 MB a year in a public repository | About 1.4 MB, changing only where code changed |
| claude-mem search | Every run adds about 55 new records with the same file names; a search returns several runs of the same note, and old runs claim things the code no longer does | A file whose content did not change adds nothing; a changed file adds one revision, so the newest content is easy to find |
| Trust | The reader must pick the newest folder; an agent that opens an old one reads stale claims | One path, always the newest; the header names the commit |
| History | Kept in the folder names | Kept by git (`git log -p -- docs/instructions/learn-codebase/notes`) and by `CHANGES.md` |
| Review cost | The owner reviews the full set again every week | The diff shows only what changed |
| Reading cost | Several copies of every note compete for attention | One copy for the owner, the agents and the search results |

**Recommendation: B, one set updated in place.** It is smaller, it keeps the newest claims easy to find, and git already keeps the history.

Two cautions that apply to B too:

- claude-mem saves every edit of a watched file as a new revision and we saw no step that removes older ones (section 4.3). The same content was also saved twice under a Windows and a macOS path spelling (same revision hash), so keep the watch path and the file names stable across computers. In-place updates keep this noise small; they do not remove it.
- Do not rewrite a file that did not change. A cosmetic rewrite creates a new revision for nothing.

### Weekly and pre-release routine

1. **Weekly (cheap, incremental):** read the commit in `notes/report.md`, run `git diff --stat <that commit>..HEAD`, map the changed paths to areas, and re-read only those areas with the prompt in section 3. Update the matching notes in place and bump their header commit. Skip the run when nothing under the source folders changed.
2. **Before every release (full pass on the release candidate):** do the weekly steps on the release commit, then re-read every area whose public API, `Package.swift`, podspec, build scripts or example integration changed since the **previous release tag** (`git diff --stat <last tag>..HEAD`). Record the tag name in `report.md` and `CHANGES.md`. Do this before the tag is created, so the skills ship with the release.
3. Either run ends with section 8, section 9 and the checklist in section 6.

## 8. Update the skills while reading

The notes are for us; the skills in `SKILLS_DIR` (default `docs/instructions/skills/`) are what integrators and agents use to integrate the latest version. **Update the skills during the run, one area at a time, not in a batch at the end.**

Per area, the agent does this in order:

1. Read the area and write or update its note in `OUTPUT_DIR`.
2. For each fact that changed an integrator's view (a public symbol, a setting, a command, a requirement), **verify it** in the code or by running the check, then update the matching skill below right away.
3. Add a line to the run's `CHANGES.md` entry: the skill file, what changed, how it was verified. Unverified leads stay in the note and never go into a skill.

Ownership avoids edit conflicts: each skill has one owning area (the table's first column maps to it), and only the agent that reads that area edits that skill. A fact that belongs to another area's skill goes to `CHANGES.md` as a hand-off line, and the owner of that skill applies it. Skills are Markdown files, so keep every change small and local; never rewrite a whole skill.

If the sandbox or a hook blocks writes to `SKILLS_DIR` (the skills folder can be protected), do not work around it: write the intended edits as a patch file in `OUTPUT_DIR`, list it in `CHANGES.md`, and ask the owner to apply it from an unrestricted session.

Changed area and the skill to update (the skills marked **plugin** are listed in `.claude-plugin/plugin.json`; the others are maintainer skills, section 10):

| Changed area (from the run) | Skill to update |
| --- | --- |
| Public API of the core (`Sources/CYLSearchBar`, `CYLSearchBarView`, `CYLSearchView`, refresh, placeholders, new or removed symbols) | `cyl-api-map` (**plugin**), then `cyl-search-integration` (**plugin**, in `docs/instructions/integrator-skills/`) |
| `Package.swift`, podspec, platform and tools versions, mirror URLs and tags, traits | `cyl-search-integration` (**plugin**), `cyl-spm-example` |
| Accessibility labels, localization, UI tests that find controls by label | `cyl-accessibility-i18n` (**plugin**) |
| Xcode project, Podfile, deployment targets, schemes | `cyl-xcode-compat` |
| Build, test or CI commands, simulators, scripts | `cyl-verify`, `cyl-ci-wait`, `cyl-simulator-run` |
| Docs, README, instruction files | `cyl-docs` |
| Example screens and demo rules; tab bar and plus button in the example | `cyl-new-project`, `cyl-example-taglist`, `cyl-tabbar-integration`, `cyl-plus-button` |
| Search field rules; where a fix belongs; naming | `cyl-search-field`, `cyl-fix-in-core`, `cyl-naming` |
| Bundled resources, dark mode, licenses | `cyl-resources`, `cyl-dark-mode`, `cyl-license` |
| Sibling libraries and their pins | `cyl-sub-repositories` |
| Cross-platform parity tables | `cyl-api-parity` |
| HarmonyOS toolchain | `cyl-harmonyos-setup` |
| Commit, task and session rules | `cyl-commit`, `cyl-task-start` |

Rules:

- Update a skill only for a **verified** change: a lead from the notes is not enough. Check the code (or run the test) before you write it into a skill, and say in `CHANGES.md` which claims were checked. The run is not finished until every changed area has its skill updated or a `CHANGES.md` line says why none changed.
- A skill states the version or commit it was last checked against, so an integrator can see whether it matches the release they use.
- Prefer fixing a stale skill over adding a new one; keep each skill short and link to the code and docs rather than copying them.
- The third-party skills (`swift-*`, `uikit`, `uikit-layouting`) are pinned in `.agents/skills.json` and are never edited by a run.
- Skills are edited under the repository's own rules (branch, pull request); the skill edits of a run go in the same pull request as its notes, but the notes are committed only after the owner approves (section 5).

## 9. Sync the skills to the mirror repository

The skills integrators use are read from the **mirror repository**, not from the source repository. The mirror is named after the project plus `-Swift`: for `CYLSearchViewController` it is `ChenYilong/CYLSearchViewController-Swift` (it exists; its default branch is `master`, checked 2026-12-16; tags `0.1.0` to `0.1.5` exist and carry **no** skills). Any link, path or instruction written for integrators points at the mirror, never at the source repository.

- **Where the skills are:** edited in `docs/instructions/skills/` of the source repository (`SKILLS_DIR`, section 8), and the third-party integration guide in `docs/instructions/integrator-skills/cyl-search-integration/`; published at `https://github.com/ChenYilong/CYLSearchViewController-Swift/tree/<ref>/.agents/skills` in the mirror.
- **How they get there:** `scripts/sync-spm-mirror.sh <branch> [--tag <version>]` copies `.agents/skills`, `docs/skills` and `.claude-plugin` into the mirror together with the Swift package files, each only when the synced commit has it (so an old commit still syncs). `scripts/release.sh` and the `Release` workflow (`.github/workflows/release.yml`) call it for every release tag, so **every release pushes the skills**. It **replaces everything** in the mirror except `.git`, so never edit the mirror by hand and never copy files into it: the next sync deletes them. The mirror clone is about 4.5 MB because `.agents/skills` is 2.9 MB (the third-party `uikit` skill alone is 2.5 MB).
- **After a `learn-codebase` run:**
  1. Open the pull request with the skill edits and get it merged into the source branch (the script only syncs a branch that is already pushed to `origin`).
  2. Run the script from the repository root with the mirror URL carrying the token of the secret `SWIFT_MIRROR_TOKEN` (never print it): `CYL_SPM_MIRROR_URL="https://x-access-token:${SWIFT_MIRROR_TOKEN}@github.com/ChenYilong/CYLSearchViewController-Swift.git" bash scripts/sync-spm-mirror.sh master`. It never forces a push. Without the variable it uses the public URL and fails to push: stop and tell the owner instead of looking for another way.
  3. Verify: `gh api repos/ChenYilong/CYLSearchViewController-Swift/contents/.agents/skills --jq '.[].name'` lists the skills, and the latest mirror commit message names the source commit (`Sync from ChenYilong/CYLSearchViewController@<sha> (<branch>)`).
  4. Add the mirror commit to the run's `CHANGES.md` entry.
- **Update the mirror's README in the same run.** The mirror's `README.md` is generated at every sync from `scripts/spm-mirror-README.md` in the source repository (`@SHA@`, `@BRANCH@` and `@TAG@` are filled in; `@TAG@` is the `--tag` of that sync, or "no tag in this sync"); never edit the mirror's README directly. After the skills are updated, refresh its "Integrate with the agent skills" section so it shows how to integrate the component with the skills of this release:
  1. The skill table lists exactly the skills in `.claude-plugin/plugin.json`, each with the task it answers and one example request taken from its current `SKILL.md`.
  2. The install commands, the `#<tag>` pin, the update commands, the minimum iOS version and the Swift tools version match `Package.swift` as read in this run (iOS 15.0, swift-tools 6.1 on 2026-12-16).
  3. Nothing in it is a lead from the notes: every statement is checked in the code or the skill.
  4. It goes in the same pull request as the skill edits; after the sync, open the mirror's front page and check that the section renders and the commands match section 10.
- **Dry run without touching the real mirror** (used for this setup, 2026-12-16): push the branch to `origin`, then `git init --bare <tmp>/mirror.git` and run `CYL_SPM_MIRROR_URL=<tmp>/mirror.git bash scripts/sync-spm-mirror.sh <branch>` with the variable set inline in the same command, so it can never fall back to the real mirror; clone the result and run `claude plugin validate .` in the clone.
- **Pushing to the mirror is outside the repository and cannot be undone cleanly.** Do it only after the pull request is merged, and only with the owner's say-so.
- **Open points for the owner:** the mirror's GitHub description still says "Package.swift, sources, resource bundle only"; the third-party skills in `.agents/skills` (five `swift-*` skills under PolyForm-Perimeter-1.0.0, each folder with its `UPSTREAM-LICENSE`; `uikit`, `uikit-layouting` under MIT) are now redistributed by the mirror: confirm that this is wanted, or exclude them from the sync.

## 10. Use the skills with `claude plugin` (for integrators)

The repository is also a Claude Code plugin marketplace: `.claude-plugin/marketplace.json` lists one plugin, `cylsearchviewcontroller-skills`, whose `plugin.json` lists the **integrator-facing** skills one by one in `skills`: `./docs/skills/cyl-search-integration` (the third-party guide: an iOS app adds the mirror by Swift Package Manager), `./.agents/skills/cyl-api-map` and `./.agents/skills/cyl-accessibility-i18n`. The other skills in `.agents/skills/` are maintainer process for this repository (git, CI, session, script and release rules, example-app and HarmonyOS setup, resource and license upkeep) or are written for the example app's CocoaPods project, which a user of the mirror does not have: they still reach the mirror, but the plugin does not load them into an integrator's session. `plugin.json` keeps the `./.agents/skills/` and `./docs/skills/` paths on purpose: in the source repository they resolve through symlinks into `docs/instructions/`, in the mirror they are real folders and `docs/instructions/` does not exist, so do not repoint them. The split and its reasons are in `docs/task-log.md` (2026-12-16); the owner can change it. `claude plugin validate .` accepted the manifests and listed exactly those three (checked 2026-12-16, also in a clone made by the dry run in section 9); nothing has been installed from the real mirror yet. **A new skill is not exposed automatically:** when a run adds an integrator-facing skill, add its path to `.claude-plugin/plugin.json` in the same pull request.

```sh
# add the marketplace once, pinned to a tag (user scope by default; --scope project writes it into the project's settings)
claude plugin marketplace add ChenYilong/CYLSearchViewController-Swift#<tag>

# install the skills
claude plugin install cylsearchviewcontroller-skills@cylsearchviewcontroller

# check, update, remove
claude plugin list
claude plugin marketplace update cylsearchviewcontroller
claude plugin update cylsearchviewcontroller-skills@cylsearchviewcontroller
claude plugin uninstall cylsearchviewcontroller-skills@cylsearchviewcontroller
```

In Claude Code the skills appear as `/cylsearchviewcontroller-skills:<skill>`, for example `cyl-search-integration` (add the search page and a tab bar), `cyl-api-map` (where each API lives) and `cyl-accessibility-i18n`. Claude also picks one when the task matches its description. Restart the session after installing so the skills are loaded.

- **Match the release you integrate, and use a tag that has the plugin:** each release tag of the mirror carries the skills of the commit it was synced from. The tags `0.1.0` to `0.1.5` were synced before the skills were added and have no `.claude-plugin`, so `#0.1.5` cannot work. The first tag that can work is the first one synced after the pull request that adds the plugin is merged (for example `0.1.6` only if it is tagged after that merge). Then update the plugin after every upgrade of the library.
- **Without the plugin:** copy `.agents/skills/` (and `docs/skills/cyl-search-integration`) from the mirror at the same tag into your project (all skills, including the maintainer ones); other agents that read `.agents/skills` use it as it is.
- **Not verified:** installing from the real mirror, the `#<tag>` pin, and the plugin on a machine other than this one. Record the result in `CHANGES.md` after the first real sync.

## 11. Facts and tools kept from the first run (2026-11-29)

These parts of the earlier guide stay because they hold evidence and scripts that sections 0 to 10 do not repeat. Where one differs from sections 0 to 10, sections 0 to 10 win. Wherever it says `docs/instructions/learn-codebase/learn-codebase-<YYYY-MM-DD>/`, read `OUTPUT_DIR` (section 3).

### 11.1 Cloud sync and checking the import

**Cloud sync.** Before ingesting anything private, check whether claude-mem cloud sync is set up (setting names start
with `CLAUDE_MEM_CLOUD_SYNC_`). Check only whether a token is present; never print it. `<data dir>/sync-health.json`
has `state` and `lastSuccessAt` fields that show whether syncing currently succeeds (**Tried**). **With sync on, assume
everything ingested leaves the computer**, earlier revisions included:

- The upload takes every observation, summary, prompt and work-state row created on this computer; its query has no
  project filter. An observation is sent with its `narrative` (the file text) **and its `metadata`** (**Source**).
- For a watched file, `metadata.sourcePath` is the full local path, which holds the home folder name and any
  organization or cloud-folder name in it, even when the file text is clean (**Tried**: read in the local database).
- A positive `synced_at` on such a row is written when the hub acknowledges it (a one-time launch baseline also sets it,
  and lists those rows in `sync_launch_exclusions`) (**Source**). On the Windows computer, 117 of 117 memory-file rows of
  this project had it and none was in that list (**Tried**, 2026-11-29). The hub itself was not queried.
- `CLAUDE_MEM_EXCLUDED_PROJECTS` stops capture for matching session folders; its effect on the folder watcher is
  **Untested**.

**Verify the import.** Save as `check_memory.py` and run
`python3 -X utf8 check_memory.py <repo> <project>` (add the data folder as a third argument if it is not the default).
It only reads the database. The table layout is claude-mem 17.0.2's.

```python
import json, pathlib, sqlite3, sys

repo, project = pathlib.Path(sys.argv[1]).resolve(), sys.argv[2]
data = pathlib.Path(sys.argv[3]) if len(sys.argv) > 3 else pathlib.Path.home() / ".claude-mem"
db = sqlite3.connect((data / "claude-mem.db").resolve().as_uri() + "?mode=ro", uri=True)
latest = {}
for source, text in db.execute(
        "select json_extract(metadata,'$.sourcePath'), narrative from observations "
        "where project=? and title like 'Memory file:%' order by id", (project,)):
    latest[pathlib.Path(source)] = text.replace("\r\n", "\n").strip()  # a CRLF checkout is stored with CRLF
files = sorted((repo / "docs" / "instructions" / "learn-codebase").rglob("*.md"))
missing = [f for f in files if latest.get(f) != f.read_text(encoding="utf-8").strip()]
print(f"{len(files)} files, {len(files) - len(missing)} stored in their current version")
for f in missing:
    print("  not current:", f.relative_to(repo).as_posix(), f.stat().st_size, "bytes")
sys.exit(1 if missing else 0)
```

You can also search with the `mem-search` skill, passing `project`.

### 11.2 The longer cleaning list and `scan_private.py`

This repository is **public**, and Git history keeps whatever is pushed. Do this on the drafts, before they enter the
watched folder.

1. **Leave raw claude-mem observation dumps out** (a `memory/` folder). On 2026-11-29 they held almost all the local
   paths, they only repeat what the database already has, and the large ones exceeded the watcher limit. Keep a local
   copy outside the repository if wanted (**Tried**).
2. **Remove what identifies the computer or the person:** home folder paths; your local username, including 8.3 short
   names such as `ABCDEF~1`; organization or school names and cloud-sync folder names; temporary, session and
   scratchpad folders and session ids; `.claude` and `.claude-mem` locations under a home folder; host names, device
   serial numbers, private IP addresses; email addresses.
3. **Never include secrets.** Do not read keystores or environment files into notes. Review every keyword hit by hand
   and report file, line and verdict.
4. **Keep public facts:** the GitHub account and repository URLs, package and bundle ids, the copyright line, loopback
   addresses, placeholders such as `%APPDATA%`, and paths the repository's own documents already publish.
5. **Mark what was not verified, in every `.md` file.** A memory search returns one file, so a warning in an index is
   not enough. Put a notice at the top, for example:
   `> **UNVERIFIED.** Static reading at <commit>; nothing was built, run or tested.` Say who wrote it (a subagent's
   claims need their own warning) and label each unchecked finding, for example `R (not re-checked)`. A re-check by
   reading is not a reproduction.
6. **Keep each file at most 65,536 bytes, notice included.** Split larger files at headings into `name.md`,
   `name-part2.md`, ... with links both ways. Before adding the links, check that the joined parts equal the original
   (**Tried**).
7. **Check relative links** after every move, split or removal.
8. **Scan with a positive control** (below), then read samples yourself. A pattern scan is **not** a review of the text:
   say so when you publish.

Save as `scan_private.py` outside the repository. Pass your own extra terms (organization, cloud folder, host name) on
the command line, so they are never written into a file:

```sh
python3 -X utf8 scan_private.py <folder> "<organization>" "<cloud folder name>"
```

```python
import pathlib, re, sys

root, extra = pathlib.Path(sys.argv[1]), sys.argv[2:]
SEP = r"[\\/]+"
user = pathlib.Path.home().name
parts = [re.escape(p) for p in re.split(r"[ ._-]+", user) if p]
checks = {
    "home path": rf"(?i)(\b[A-Z]:{SEP}Users{SEP}\w|/c/Users/\w|(?<![\w.])/(Users|home)/\w)",
    "temp or session folder": rf"(?i)(AppData{SEP}Local{SEP}Temp|\.claude{SEP}projects|scratchpad{SEP}|\b\w{{6}}~\d\b)",
    "email": r"[\w.%+-]+@[\w-]+(\.[\w-]+)*\.[A-Za-z]{2,}\b",
    "secret value": r"(gh[pousr]_\w{20,}|github_pat_\w{20,}|\bsk-[\w-]{20,}|AKIA[0-9A-Z]{16}|BEGIN [A-Z ]*PRIVATE KEY)",
}
samples = {
    "home path": "C:" + "\\Users\\" + "someone",
    "temp or session folder": "ABCDEF" + "~1",
    "email": "someone" + "@" + "example.org",
    "secret value": "ghp_" + "a" * 24,
}
if len(parts) > 1:
    checks["user name"] = "(?i)" + r"[ ._%-]{1,3}".join(parts)
    samples["user name"] = user
else:
    print("note: one-word user name; it is only matched inside home paths")
for i, term in enumerate(extra, 1):
    checks[f"extra term {i}"] = "(?i)" + re.escape(term)
    samples[f"extra term {i}"] = term
broken = [k for k, v in checks.items() if not re.search(v, samples[k])]
if broken:
    sys.exit(f"positive control failed: {broken}")
review = r"(?i)(passw(or)?d|secret|api[_-]?key|private[_-]?key|credential|keystore|signing|bearer)"
files = [p for p in root.rglob("*") if p.is_file()]
if not files:
    sys.exit("nothing to scan")
found = 0
for f in files:
    for number, line in enumerate(f.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
        for name, pattern in list(checks.items()) + [("review by hand", review)]:
            match = re.search(pattern, line)
            if match:
                found += name != "review by hand"
                print(f"{name}: {f.relative_to(root).as_posix()}:{number}: "
                      f"{line[max(0, match.start() - 40):match.end() + 60]}")
print(f"scanned {len(files)} files; blocking hits: {found}")
sys.exit(1 if found else 0)
```

The output repeats the matched text: keep it out of the repository. A hit can be harmless (a type name such as
`textPassword`, an example address); decide each one and record why.

### 11.3 Lessons and the macOS follow-up

- A search whose quoting broke the pattern looked like a clean privacy scan. Hence the positive control.
- On Windows, Python output without `-X utf8` showed non-ASCII text garbled; the files were fine. Check before
  "fixing" a file.
- A claude-mem hook blocked full rereads of files it had already observed. Page through them with offset and limit.
- Subagent summaries speed up long documents, but their coverage and claims are self-reported. Label them.
- Line numbers copied from chunked reads drifted. Re-anchor them with `git grep -n`.
- A `cd` into a sibling repository moved the session's working folder. Prefer `git -C <repo>` and absolute paths.
- Compare checksums before deleting anything you moved.

#### Followed on macOS (2026-11-29, second computer)

- The earlier `add_watch_root.py` changed `settings.json` from `-rw-------` to `-rw-r--r--` (**Tried** on an invented
  settings file): its new temporary file got the default permissions. The script above now keeps them (**Tried** on an
  invented file and on the real one). Check with `ls -l` on Windows-made copies and old backups too.
- The restart command printed `Worker restart verified`, and `check_memory.py` reported 55 of 55 files stored in their
  current version about 90 seconds later, without running learn-codebase again (**Tried**).
- `scan_private.py` on `docs/instructions/learn-codebase` reported 2 blocking hits, both sample 8.3 short names. With a one-word user
  name it only matches that name inside home paths: pass the name as an extra term.
