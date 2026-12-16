# learn-codebase guide: where to write the output, and how to publish it safely

**Read this whole file before running claude-mem's learn-codebase, or before exporting or committing its output.**
Required by the `memory` tag in [AGENTS.md](../../AGENTS.md); tag file: [memory.md](../instructions/memory.md).

Written 2026-11-29 from one real run on this repository. Evidence labels:

- **Tried**: done on the machine of that run (Windows 11, claude-mem 17.0.2).
- **Source**: read in the claude-mem 17.0.2 plugin code; not exercised separately.
- **Untested**: not tried (including everything on Linux).
- Followed again on a second computer on 2026-11-29 (macOS, claude-mem 17.0.2): section 3 and the three scripts. See
  "Followed on macOS" in section 6.

Plugin behaviour can change between versions: check again after an upgrade.

Placeholders: `<repo>` the repository root; `<data dir>` claude-mem's data folder (`~/.claude-mem` by default, moved by
`CLAUDE_MEM_DATA_DIR`); `<plugin dir>` the installed plugin version folder
(`~/.claude/plugins/cache/thedotmack/claude-mem/<version>`); `<project>` the repository name,
`CYLSearchViewController` here. Use `py` on Windows where this guide says `python3` (**Tried**: `python3` in Git Bash
was a Microsoft Store stub).

## 0. Before every run: check the watch root (preflight)

Run this check **before the first file is read**. The notes only reach claude-mem if `<data dir>/settings.json` has a watch root for this repository; a run without it writes notes that are never imported.

The field is `CLAUDE_MEM_MEMORY_WATCH_ROOTS`: a **string** that holds a JSON array, one entry per project on this computer. It must contain an entry for this repository; an entry for another project does not count. An entry belongs to this repository when **both** hold:

- its `path` resolves to `<repo>/docs/learn-codebase` (after `~` expansion), or to a folder that contains `OUTPUT_DIR` when the request names another output folder (section 2);
- its `project` is `CYLSearchViewController` (the repository name, `<project>`).

Check it with this read-only script. Save it outside the repository, run it **from inside `<repo>`**, with the output folder as an optional first argument and the project name as an optional second one:

```python
import json, os, pathlib, subprocess, sys

repo = pathlib.Path(subprocess.check_output(["git", "rev-parse", "--show-toplevel"], text=True, encoding="utf-8").strip()).resolve()
out = (repo / (sys.argv[1] if len(sys.argv) > 1 else "docs/learn-codebase/notes")).resolve()
project = sys.argv[2] if len(sys.argv) > 2 else "CYLSearchViewController"  # not repo.name: a worktree folder has another name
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
2. **`MISSING`:** stop. Do not read the code yet. Add the entry with the script in section 3 (it appends, keeps the other projects' entries and backs the file up), restart the worker (section 3), verify (`check_memory.py`, section 3) and run this check again. Tell the owner that the worker was restarted, because it affects every session that uses claude-mem.
3. **The file or the field is missing, or it is not valid JSON:** stop and tell the owner; never create or repair `settings.json` yourself.
4. **The entry has the right path but another `project`:** do not add a second entry for the same path. Tell the owner, because records would be saved under a project name that this repository's sessions do not search.

The check reads one file outside the repository (`settings.json`); the owner asked for it. Never print other projects' paths or names into notes, commits or pull requests: they are machine-specific (section 4).

## 1. Layout

**Decision (2026-12-16): keep one set of notes, not one folder per run.** The notes live in `docs/learn-codebase/notes/` with stable file names. Each run updates only the files whose area changed, and no date appears in a folder or file name. The reasons are in section 7.

| Path | What |
|:---|:---|
| `docs/learn-codebase/README.md` | This guide |
| `docs/learn-codebase/notes/report.md` | Entry point: the commit that was read, the date, the state of each area, the open leads |
| `docs/learn-codebase/notes/notes-<area>-<n>.md` | Per-area reading notes (one area per agent) |
| `docs/learn-codebase/notes/CHANGES.md` | Append-only log, one short entry per run: date, commit range, areas re-read, skills updated, mirror commit. The only place where dates accumulate |
| `docs/learn-codebase/learn-codebase-2026-11-29/` | The first snapshot (commit `1ab14227`), kept until the next run migrates it |

- **The notes are unverified.** Nothing was built, run or tested; defect claims are leads. Each note starts with a header: the commit read, the date, and "unverified". If that commit is far behind `HEAD`, re-read before you trust the note.
- **Migration (TODO, next run):** move the 2026-11-29 snapshot into `notes/` with `git mv`, then update the files in place; git history keeps the old snapshot. It is not moved in the change that introduced this layout, because the move touches every link in it. The snapshot used numbered summaries at the top level plus `notes/`, `reference/`, `data/` and `docs-knowledge/`; its `FAQ.md` is a historical Chinese record, and where it differs from this guide, this guide wins.
- Keep each file under 64 KB (65,536 bytes; the watcher skips larger ones silently).

## 2. Say where the output goes

The learn-codebase skill asks the agent to read every source file in full. **It defines no output path** (**Tried**: the
skill text has none), and it has no option for the skills folder either. No claude-mem setting for a separate deliverables folder is known (**Untested**: reported from a
reading of the plugin code that was not repeated for this guide). So **the request names both folders**, and every agent gets them verbatim. Otherwise a session may keep notes in a temporary folder or create its own folder under
`<data dir>/deliverables/`.

### Request format

Every request carries two parameters and a mode. Read them before the first file is read:

| Parameter | Meaning | Default |
|:---|:---|:---|
| `OUTPUT_DIR` | Folder, relative to the repository root (or absolute), for the notes, `report.md` and `CHANGES.md` | `docs/learn-codebase/notes/` |
| `SKILLS_DIR` | Folder of the skills that are updated while reading | `.agents/skills/` |
| Mode | `weekly` or `release <tag>`: the routine of section 7 | `weekly` |

Run the command from the repository root with a prompt like this:

```text
/claude-mem:learn-codebase
Before you start, read docs/learn-codebase/README.md in full and follow it.
Mode: weekly            (or: release <tag>)
OUTPUT_DIR: docs/learn-codebase/notes/
SKILLS_DIR: .agents/skills/
Write every deliverable in English, using repository-relative paths only.
Update the notes in OUTPUT_DIR in place (stable file names, no dates in names); re-read only the areas changed since the commit in OUTPUT_DIR/report.md; append one entry to OUTPUT_DIR/CHANGES.md.
While reading, update the matching skill in SKILLS_DIR as soon as a change is verified (section 8), not at the end.
Draft outside docs/learn-codebase (a temporary folder) and move files in only after the cleanup in the guide.
Do not export raw claude-mem observations into the repository.
Do not commit until the cleanup and checks in the guide pass and the owner approves.
```

How an agent handles the parameters:

- **Every agent in the run gets `OUTPUT_DIR` and `SKILLS_DIR` in its own prompt**, verbatim. An agent never chooses another folder.
- Check `OUTPUT_DIR` before writing: it must be inside the repository, must not be `<data dir>/deliverables`, and must not be git-ignored.
- If `OUTPUT_DIR` is outside `docs/learn-codebase`, say so in `report.md` and `CHANGES.md`, and tell the owner to add a watch root for it (section 3) if the notes should reach claude-mem; the preflight (section 0) checks this.
- Create `OUTPUT_DIR` when it is missing; never write dates into names.

Notes on the output:

- **Draft outside the watched folder, then move in.** Once the folder is watched (section 3), every saved version of a file
  is stored as a new memory and old versions stay in the database (**Tried**: after one cleanup pass the database held 114
  rows for 55 paths, including text from before the cleanup). Do not rewrite a file that did not change.
- `~/.claude-mem/deliverables/<project>/` is not the repository. claude-mem's own deliverables feature is reported to
  **copy** certain files there and record them, and not to read a folder created there by hand (**Untested**: from the same
  unrepeated reading). If files are already there, check that no database record points at them, copy, compare checksums, then delete the originals
  (**Tried**).
- **Project names.** The 2026-11-29 session was started from the parent folder of all repositories, and claude-mem filed
  its work state under that folder's name, not under this repository (**Tried**). Starting from `<repo>` should give
  `<project>` (**Untested**). Always pass the right `project` to memory searches.

## 3. Let claude-mem ingest the folder (also on a new computer)

The committed folder travels with Git; claude-mem's local database does not travel with it. **To get the existing
knowledge on a new computer, you do not need to run learn-codebase again**: clone, add the watch root, restart the
worker. Re-run the skill only when you want a fresh reading; it updates the notes in place (section 1).

The setting is `CLAUDE_MEM_MEMORY_WATCH_ROOTS` in `<data dir>/settings.json`. Its value is a **string that contains
JSON**: a list of at most 8 objects with `path` (absolute, or starting with `~/`) and `project` (**Source**; used with
four entries, **Tried**). Watch `<repo>/docs/learn-codebase` only, never all of `docs/`.

Other sessions may edit the same file: merge your entry, never replace the list. `settings.json` can hold tokens: never
print it or commit it, or its backup. Save this as `add_watch_root.py` outside the repository and run
`python3 add_watch_root.py <repo> <project>`:

```python
import json, os, pathlib, shutil, sys, time

repo, project = pathlib.Path(sys.argv[1]).resolve(), sys.argv[2]
folder = repo / "docs" / "learn-codebase"
if not folder.is_dir():
    sys.exit(f"missing folder: {folder}")
data = pathlib.Path(os.environ.get("CLAUDE_MEM_DATA_DIR") or pathlib.Path.home() / ".claude-mem")
path = data / "settings.json"
raw = path.read_text(encoding="utf-8")
settings = json.loads(raw)
roots = json.loads(settings.get("CLAUDE_MEM_MEMORY_WATCH_ROOTS") or "[]")
if any(pathlib.Path(r["path"]).expanduser() == folder for r in roots):
    sys.exit("already present; nothing changed")
roots.append({"path": str(folder), "project": project})
if len(roots) > 8:
    sys.exit("claude-mem accepts at most 8 watch roots")
shutil.copy2(path, path.with_name(f"settings.json.bak-{int(time.time())}"))
settings["CLAUDE_MEM_MEMORY_WATCH_ROOTS"] = json.dumps(roots)
if path.read_text(encoding="utf-8") != raw:
    sys.exit("settings.json changed while running; run again")
temp = path.with_name("settings.json.tmp")
temp.unlink(missing_ok=True)
temp.touch(mode=0o600)
temp.write_text(json.dumps(settings, indent=2), encoding="utf-8")
shutil.copymode(path, temp)  # settings.json can hold tokens: keep its permissions
os.replace(temp, path)
print("watch roots:", ", ".join(r["project"] for r in roots))
```

Then restart the worker, which reads this setting when it starts (**Source**). All sessions on the computer share it.

```sh
cd "<plugin dir>"
node scripts/bun-runner.js scripts/worker-service.cjs restart
```

It prints `Worker restart verified` (**Tried**). Clear an old `CLAUDE_MEM_MEMORY_WATCH_ROOTS` entry that points at a
folder from another computer; merging does not remove it.

**What the watcher reads** (**Source**): only `.md` files of at most **65,536 bytes**; at most 500 files; folders at most
8 levels deep; names starting with a dot and symbolic links are skipped. Larger files are skipped **silently**. Each file
is stored as a memory titled `Memory file: <relative path> (revision ...)`. Deleting a file does not delete its memories.
Importing 55 files took under a minute, restart included (**Tried**).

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
files = sorted((repo / "docs" / "learn-codebase").rglob("*.md"))
missing = [f for f in files if latest.get(f) != f.read_text(encoding="utf-8").strip()]
print(f"{len(files)} files, {len(files) - len(missing)} stored in their current version")
for f in missing:
    print("  not current:", f.relative_to(repo).as_posix(), f.stat().st_size, "bytes")
sys.exit(1 if missing else 0)
```

You can also search with the `mem-search` skill, passing `project`.

## 4. Clean the output before it becomes public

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

## 5. Commit and push

Follow [git.md](../instructions/git.md) (read it in full first) and [docs.md](../instructions/docs.md). In addition:

1. Log the task in [task-log.md](../task-log.md) as `TODO` and push it before the work. Replace local paths in quoted
   prompts with `<local path>` and say that you did.
2. Stage by path (`git add -- docs/learn-codebase docs/task-log.md`), never `git add -A`; check
   `git diff --cached --name-only`.
3. Scan **both** the staged diff and everything the push will publish: `git diff --cached` and
   `git log -p origin/<branch>..HEAD`. A push also publishes older unpushed commits: on 2026-11-29 one of them, not
   written by that session, carried a local path (**Tried**).
4. Search what is already public too (`git grep` on each `origin/` branch) and tell the owner. Removing published text
   needs a history rewrite: only the owner decides that.
5. `touch .git/hooks/NO_AUTO_SYNC` (in a linked worktree: `touch "$(git rev-parse --git-path hooks)/NO_AUTO_SYNC"`),
   write the message as `git.md` requires, check it with
   `sh scripts/check-commit-message.sh <message file>` (the script is not executable), push without force.
6. Mark the task `DONE` with evidence and the unverified items as `TODO`. Run `check_memory.py` again.

## 6. Lessons from the 2026-11-29 run

- A search whose quoting broke the pattern looked like a clean privacy scan. Hence the positive control.
- On Windows, Python output without `-X utf8` showed non-ASCII text garbled; the files were fine. Check before
  "fixing" a file.
- A claude-mem hook blocked full rereads of files it had already observed. Page through them with offset and limit.
- Subagent summaries speed up long documents, but their coverage and claims are self-reported. Label them.
- Line numbers copied from chunked reads drifted. Re-anchor them with `git grep -n`.
- A `cd` into a sibling repository moved the session's working folder. Prefer `git -C <repo>` and absolute paths.
- Compare checksums before deleting anything you moved.

### Followed on macOS (2026-11-29, second computer)

- The earlier `add_watch_root.py` changed `settings.json` from `-rw-------` to `-rw-r--r--` (**Tried** on an invented
  settings file): its new temporary file got the default permissions. The script above now keeps them (**Tried** on an
  invented file and on the real one). Check with `ls -l` on Windows-made copies and old backups too.
- The restart command printed `Worker restart verified`, and `check_memory.py` reported 55 of 55 files stored in their
  current version about 90 seconds later, without running learn-codebase again (**Tried**).
- `scan_private.py` on `docs/learn-codebase` reported 2 blocking hits, both sample 8.3 short names. With a one-word user
  name it only matches that name inside home paths: pass the name as an extra term.

## 7. Why one set of notes, not one folder per run (evaluation, 2026-12-16)

The plan is a run every week and one more before every release, which is 50+ runs a year. Option A is a dated folder per run (`learn-codebase-YYYY-MM-DD/`); option B is one stable set of files updated in place.

| Criterion | A: dated folder per run | B: one set, updated in place |
|:---|:---|:---|
| Repository size | One full copy of the notes per run (the first snapshot is 55 files and about 1.5 MB on disk), so roughly 75 MB a year for 50 runs in a public repository | One copy, changing only where code changed |
| claude-mem search | Every run adds a new record per file with the same file name; a search returns several runs of the same note, and old runs claim things the code no longer does | A file whose content did not change adds nothing; a changed file adds one revision, so the newest content is easy to find |
| Trust | The reader must pick the newest folder; an agent that opens an old one reads stale claims | One path, always the newest; the header names the commit |
| History | Kept in the folder names | Kept by git (`git log -p -- docs/learn-codebase/notes`) and by `CHANGES.md` |
| Review cost | The owner reviews the full set again every week | The diff shows only what changed |
| Cost of a run | Re-reads everything | Re-reads only the changed areas (weekly) |

**Recommendation: B, one set.** Two cautions apply to B too: claude-mem keeps every revision of a watched file (section 3), so keep the watch path and the file names stable across computers, and never rewrite a file that did not change.

### Weekly and pre-release routine

1. **Weekly (incremental):** read the commit in `notes/report.md`, run `git diff --stat <that commit>..HEAD`, map the changed paths to areas, and re-read only those areas with the prompt of section 2. Update the matching notes in place and bump their header commit. Skip the run when nothing under the source folders changed.
2. **Before every release (full pass on the release commit):** do the weekly steps on the release commit, then re-read every area whose public headers, `Package.swift`, podspec, package manifests, build scripts or example integration changed since the **previous release tag** (`git diff --stat <last tag>..HEAD`). Record the tag in `report.md` and `CHANGES.md`. Do this **before the tag is created**, so the skills and the mirror front page ship with the release.
3. Either run ends with sections 8 to 10 and the checklist in section 11.

## 8. Update the skills while reading

The notes are for us; the skills in `SKILLS_DIR` (default `.agents/skills/`) are what agents and integrators use for the latest version. **Update the skills during the run, one area at a time, not in a batch at the end.** Per area, the agent does this in order:

1. Read the area and write or update its note in `OUTPUT_DIR`.
2. For each fact that changes an integrator's view (a public symbol, a setting, a command, a requirement), **verify it** in the code or by running the check, then edit the matching skill (table below) right away.
3. Add a line to the run's `CHANGES.md` entry: the skill file, what changed, how it was verified. **Unverified leads stay in the note and never go into a skill.**

Rules:

- **One owning agent per skill:** each skill has one owning area (the table's first column), and only the agent that reads that area edits that skill. A fact that belongs to another area's skill goes to `CHANGES.md` as a hand-off line, and the owner of that skill applies it.
- Keep each change small and local; never rewrite a whole skill. Prefer fixing a stale skill over adding a new one.
- A skill states the version or commit it was last checked against.
- If the sandbox or a hook blocks writes to `SKILLS_DIR` (the folder can be protected), do not work around it: write the intended edits as a patch file in `OUTPUT_DIR`, list it in `CHANGES.md`, and ask the owner to apply it from an unrestricted session.
- Skill edits go in the same pull request as the run's other changes (branch and pull request rules: [git.md](../instructions/git.md)); the notes are committed only after the owner approves (section 5).

| Changed area (from the run) | Skill to update |
|:---|:---|
| Public API of the search core (`Sources/CYLSearchBar`: `CYLSearchBarView`, `CYLSearchView`, load state, icon engines) and the same classes on the other platforms | `cyl-api-map`, `cyl-search-field` |
| Public APIs of CYLTableViewPlaceHolder and CYLTabBarController used by the example | `cyl-api-map` |
| `Package.swift`, podspec, Xcode project, deployment target, Podfile | `cyl-xcode-compat`, `cyl-spm-example` |
| Build, test, CI commands, simulators, scripts | `cyl-verify`, `cyl-simulator-run`, `cyl-ci-wait` |
| README and `docs/` rules | `cyl-docs` |
| Bundled resources, icons, animations, dark mode | `cyl-resources`, `cyl-dark-mode` |
| Example screens: tab bar, plus button, tag list, new example | `cyl-tabbar-integration`, `cyl-plus-button`, `cyl-example-taglist`, `cyl-new-project` |
| Sub-repository pins | `cyl-sub-repositories` |
| Package licenses | `cyl-license` |
| Accessibility or localization behaviour | `cyl-accessibility-i18n` |
| Naming, fix-in-core, parity tables, HarmonyOS setup, commit and task rules | `cyl-naming`, `cyl-fix-in-core`, `cyl-api-parity`, `cyl-harmonyos-setup`, `cyl-commit`, `cyl-task-start` |

## 9. Sync the skills to the mirror repository

Integrators read the skills from the **mirror repository**, not from the source repository. The mirror is named after the project plus `-Swift`: `ChenYilong/CYLSearchViewController-Swift`. It already exists and this account can write to it.

- **Where the skills are:** edited in `.agents/skills/` of the source repository (`SKILLS_DIR`); published at `https://github.com/ChenYilong/CYLSearchViewController-Swift/tree/<branch>/.agents/skills`. Every link, path or instruction written for integrators points at the mirror, never at the source repository.
- **How they get there:** `scripts/sync-spm-mirror.sh` copies `.agents/skills/` and `.claude-plugin/` into the mirror together with the package files (only when the synced commit has them, so old commits still sync), and `scripts/release.sh` runs it for every release tag. It **replaces everything** in the mirror except `.git`: never edit the mirror by hand and never copy files into it; the next sync and every release delete them. **Changing the script changes what every release pushes to the mirror.**
- **After a `learn-codebase` run:**
  1. Open the pull request with the skill edits and get it merged into `master` (the script only syncs a branch that is pushed to `origin`).
  2. From the repository root run `bash scripts/sync-spm-mirror.sh master`, with the mirror's push credentials in `CYL_SPM_MIRROR_URL` (a URL with a token; never print it). It never forces a push.
  3. Verify: `gh api repos/ChenYilong/CYLSearchViewController-Swift/contents/.agents/skills --jq '.[].name'` lists the skills, and the latest mirror commit message names the source commit.
  4. Add the mirror commit to the run's `CHANGES.md` entry.
- **Refresh the mirror's README in the same run.** It is generated at every sync from `scripts/spm-mirror-README.md` (`@SHA@` and `@BRANCH@` are filled in); never edit the mirror's README directly. Refresh its "Integrate with the agent skills" section from the verified skills, with four rules:
  1. The skill table equals the `skills` in `.claude-plugin/plugin.json`, each row with the task it answers and one example request taken from the skill's current `SKILL.md`.
  2. The install commands, the tag pin, the update commands, the minimum iOS version and the Swift tools version match `Package.swift` as read in this run.
  3. Nothing in it is a lead from the notes.
  4. It goes in the same pull request as the skill edits; after the sync, open the mirror's front page and check that the section renders and the commands match section 10.
- **Pushing to the mirror is outside this repository and cannot be undone cleanly.** Do it only after the pull request is merged, and only when the owner asked; if the credentials are missing, stop and tell the owner.

## 10. Use the skills with `claude plugin` (for integrators)

The repository is also a Claude Code plugin marketplace: `.claude-plugin/marketplace.json` lists one plugin, `cylsearchviewcontroller-skills`, whose `plugin.json` lists the **integrator-facing** skills one by one in `skills`: `cyl-api-map`, `cyl-search-field`, `cyl-accessibility-i18n`. The other skills in `.agents/skills/` (git and commit rules, CI waiting, sessions, scripts, docs upkeep, release, example and setup rules, resources, licenses, HarmonyOS setup) are maintainer process for this repository: they still reach the mirror, but the plugin does not load them into an integrator's session. The split is a judgment recorded in `docs/task-log.md`; the owner can change it. **A new skill is not exposed automatically:** when a run adds an integrator-facing skill, add its path to `.claude-plugin/plugin.json` in the same pull request.

```sh
# add the marketplace once (user scope by default; --scope project writes it into the project's settings)
claude plugin marketplace add ChenYilong/CYLSearchViewController-Swift#<tag>

# install the skills
claude plugin install cylsearchviewcontroller-skills@cylsearchviewcontroller

# check, update, remove
claude plugin list
claude plugin marketplace update cylsearchviewcontroller
claude plugin update cylsearchviewcontroller-skills@cylsearchviewcontroller
claude plugin uninstall cylsearchviewcontroller-skills@cylsearchviewcontroller
```

In Claude Code the skills appear as `/cylsearchviewcontroller-skills:<skill>`; Claude also picks one when the task matches its description. Restart the session after installing.

- **Match the release you integrate:** each release tag of the mirror carries the skills of that release; use the same tag for the library and the skills, and update the plugin after every upgrade of the library. The first tag that has `.claude-plugin/` is the first release after this change.
- **Without the plugin:** copy `.agents/skills/` from the mirror at the same tag into your project (all skills, including the maintainer ones).
- **Not verified:** installing from the real mirror, the `#<tag>` pin form (documented in the official Claude Code docs, not run against this mirror), and the plugin on another machine. Record the result in `CHANGES.md` after the first sync.

## 11. Checklist (every run)

- [ ] Preflight (section 0) printed `OK` for this repository; on `MISSING` the watch root was added and the worker restarted first.
- [ ] `OUTPUT_DIR` and `SKILLS_DIR` and the mode were given to every agent (section 2); the notes are updated in place in `docs/learn-codebase/notes/`, with no dates in names and a header (commit, date, "unverified") in each; `CHANGES.md` has this run's entry.
- [ ] Weekly runs were incremental; a release run was a full pass on the release commit, done before the tag exists (section 7).
- [ ] Every `.md` file is at most 64 KB; the folder is not git-ignored or registered as `work_product`.
- [ ] Watch root present, import verified (`check_memory.py`, section 3).
- [ ] Skills updated while reading, one owner per skill, only for verified facts; hand-offs and patch files listed in `CHANGES.md` (section 8).
- [ ] Mirror front page template refreshed from the verified skills (four rules, section 9); `.claude-plugin/plugin.json` lists exactly the integrator skills and `claude plugin validate .` passes (section 10).
- [ ] Cleanup and scan (section 4) done; the owner approved publishing; `docs/task-log.md` updated; committed and pushed on a branch with a pull request (section 5).
- [ ] After the pull request is merged: `scripts/sync-spm-mirror.sh` run, the mirror verified, its front page opened, the mirror commit recorded in `CHANGES.md` (section 9).
