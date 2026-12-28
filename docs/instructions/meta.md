# How the instruction files are organized (tag: `meta`)

Details of the `meta` tag of [AGENTS.md](../../AGENTS.md) and [instructions.md](../../instructions.md).

## Instruction files: categories, tags, 200 lines (added 2026-11-22)

- Prompt (verbatim): "找到本项目instructions 相关文件以及skills相关文件，如果没有就新增文件保证写入成功，全英文写入，并且在本次任务中就执行一次下面的指令：将项目的instructions相关文件，可能包含agent Claude文件， 首先将文件进行归类， 以及使用关键词管理，关键词可以称之为称作 tag， 使用标题形式将所有内容归类， 比如测试场景， windows场景， macos专属场景， 文档场景， 等等等等， 将现有的所有文件按照分类，并打上tag， 以标题形式展示。  每个分类标题不能隐藏， 将文件限制在200行以内，如果tag内的内容过多导致超出， 那么就将 超出的部分， 在docs文件夹中新建文件夹， 为instructions文件夹， 按照tag新建文件，将每个分类超出的部分放进去。以相对路径链接形式进行引用， 保证触发关键词，触发tag的时候才去看更详细的描述。"
- Prompt (English): "Find this project's instruction files and skill files (add files when missing, make sure the write
  succeeds), write in English, and carry out the following once in this task: sort the project's instruction files
  (including the agent and Claude files) into categories managed by keywords, called tags; group all content under
  headings, for example the testing scenario, the Windows scenario, the macOS-only scenario, the documentation scenario,
  and so on; tag every existing file by category and show the categories as headings. No category heading may be
  hidden. Keep each file within 200 lines; when a tag's content makes a file longer, create a folder `instructions` in
  `docs`, one file per tag, and move the overflow of each category there. Reference it with relative links, so the
  detailed text is read only when its keyword, its tag, is triggered."
- Rules:
  1. The instruction files are `AGENTS.md`, `instructions.md` and `CLAUDE.md` (which only imports `AGENTS.md`). Each stays
     within 200 lines (`wc -l`).
  2. Their content is grouped under one heading per category, the heading naming the category and its tag:
     `## <Category> (tag: `tag`)`. Every category heading is always present and visible (no folding, no `<details>`),
     even when its summary is one line.
  3. Under each heading: the few rules an agent must always know, then a relative link to the tag's file,
     `docs/instructions/<tag>.md`, which holds the full text (prompts, reasons, procedures). Read the tag file when the
     task touches that tag (its keyword: testing, Windows, macOS, HarmonyOS, commits, screenshots, …).
  4. A new rule goes into its tag's file in full and, when every agent must know it, as one line under the tag's
     heading. A new category gets a new tag, a heading in both instruction files and a new tag file. When a file
     would pass 200 lines, move text from it into the tag files; never drop a rule.
  5. The first category is always `behavioral` (`docs/instructions/behavioral.md`: the behavioral guidelines, read in full first; added 2026-11-22).
  6. `AGENTS.md` and `instructions.md` keep the same tags and headings. Skills live in `docs/instructions/skills` (moved 2026-12-27; `.agents/skills` links there) and
     are listed in the `skills` category; a skill that repeats a rule links the tag file.
- First reorganization: 2026-11-22 (`docs/task-log.md`, "sort the instruction files by tag"). Skill: `cyl-docs`.

## Category and platform record (added 2026-12-27)

- Prompt (verbatim, the original is English): "Confirm the category of each piece of content first." and "Platform rule:
  when you categorize, add the platform (iOS, Android, HarmonyOS, Flutter, React Native, mini program, web, Mac) whenever
  the content names one. If nothing matches, do not add a platform."
- Rule: a new instruction, skill or learn-codebase file gets a row here, with its category (tag) and the platforms its
  content names; the cell stays empty when it names none. "Web page" and "web view" do not name the web platform.
- `docs/instructions/skills` is also reached through `.agents/skills` and `.claude/skills`. No SOUL-like agent file exists.

| Content | Category (tag) | Platform |
|:---|:---|:---|
| [AGENTS.md](../../AGENTS.md) | agent file, all tags | iOS, Android, HarmonyOS, Flutter, React Native, mini program, Mac |
| [instructions.md](../../instructions.md) | agent file, all tags | iOS, Android, HarmonyOS, mini program, Mac |
| [CLAUDE.md](../../CLAUDE.md) | agent file, import only |  |
| [accessibility-i18n.md](accessibility-i18n.md) | `accessibility-i18n` | iOS, Android, HarmonyOS |
| [animation.md](animation.md) | `animation` | iOS, Android, HarmonyOS, Flutter, React Native, mini program |
| [assets.md](assets.md) | `assets` | HarmonyOS |
| [behavioral.md](behavioral.md) | `behavioral` |  |
| [ci-cd.md](ci-cd.md) | `ci-cd` | iOS, Android, HarmonyOS, Flutter, React Native, mini program, Mac |
| [code-style.md](code-style.md) | `code-style` | Android |
| [commit-readiness.md](commit-readiness.md) | `commit-readiness` |  |
| [core.md](core.md) | `core` | iOS, Android, HarmonyOS, Flutter, React Native, mini program |
| [cyl-tabbar.md](cyl-tabbar.md) | `cyl-tabbar` | iOS |
| [dark-mode.md](dark-mode.md) | `dark-mode` | iOS, Android, HarmonyOS, mini program, Mac |
| [dependencies.md](dependencies.md) | `dependencies` | iOS, Android, HarmonyOS, Flutter, React Native, mini program, Mac |
| [docs-lookup.md](docs-lookup.md) | `docs-lookup` |  |
| [docs.md](docs.md) | `docs` | iOS, Android, HarmonyOS, Flutter, React Native, mini program, Mac |
| [example-demos.md](example-demos.md) | `example-demos` | iOS, Android, HarmonyOS, Flutter, React Native, mini program, Mac |
| [file-scope.md](file-scope.md) | `file-scope` |  |
| [git.md](git.md) | `git` | iOS, Android, HarmonyOS, mini program, Mac |
| [harmonyos.md](harmonyos.md) | `harmonyos` | iOS, Android, HarmonyOS, Mac |
| [issue-1317.md](issue-1317.md) | `issue-1317` | iOS |
| [licenses.md](licenses.md) | `licenses` | iOS, Android, mini program |
| [macos.md](macos.md) | `macos` | iOS, Mac |
| [memory.md](memory.md) | `memory` |  |
| [meta.md](meta.md) | `meta` | HarmonyOS, Mac |
| [miniprogram.md](miniprogram.md) | `miniprogram` | iOS, mini program |
| [project-rules.md](project-rules.md) | `project-rules` |  |
| [public-api-comments.md](public-api-comments.md) | `public-api-comments` | Android |
| [reply-greeting.md](reply-greeting.md) | `reply-greeting` | Mac |
| [resources.md](resources.md) | `resources` | iOS, Android, HarmonyOS, Flutter, React Native, mini program, Mac |
| [scripts.md](scripts.md) | `scripts` | iOS, Android, HarmonyOS, Flutter, React Native, mini program, Mac |
| [search-bar-placement.md](search-bar-placement.md) | `search-bar-placement` | iOS |
| [skills.md](skills.md) | `skills` | iOS, HarmonyOS, mini program |
| [task-log.md](task-log.md) | `task-log` |  |
| [testing.md](testing.md) | `testing` | iOS, Android, HarmonyOS, Mac |
| [verification.md](verification.md) | `verification` | iOS, Mac |
| [windows.md](windows.md) | `windows` | HarmonyOS, Mac |
| [workflow.md](workflow.md) | `workflow` | iOS, Android, HarmonyOS, Flutter, React Native, mini program, Mac |
| [xcode-project.md](xcode-project.md) | `xcode-project` | iOS |
| [skill cyl-accessibility-i18n](skills/cyl-accessibility-i18n/SKILL.md) | `skills`, `accessibility-i18n` | iOS, Android, HarmonyOS |
| [skill cyl-api-map](skills/cyl-api-map/SKILL.md) | `skills`, `core` | Android, Flutter, React Native |
| [skill cyl-api-parity](skills/cyl-api-parity/SKILL.md) | `skills`, `docs` | iOS, Android |
| [skill cyl-ci-wait](skills/cyl-ci-wait/SKILL.md) | `skills`, `ci-cd` | iOS, Android, Flutter |
| [skill cyl-commit](skills/cyl-commit/SKILL.md) | `skills`, `git` |  |
| [skill cyl-dark-mode](skills/cyl-dark-mode/SKILL.md) | `skills`, `dark-mode` |  |
| [skill cyl-docs](skills/cyl-docs/SKILL.md) | `skills`, `docs` | iOS, Android, HarmonyOS, mini program, Mac |
| [skill cyl-example-taglist](skills/cyl-example-taglist/SKILL.md) | `skills`, `example-demos` | Android |
| [skill cyl-fix-in-core](skills/cyl-fix-in-core/SKILL.md) | `skills`, `core` | iOS, Android, HarmonyOS, Flutter, React Native, mini program |
| [skill cyl-harmonyos-setup](skills/cyl-harmonyos-setup/SKILL.md) | `skills`, `harmonyos` | iOS, HarmonyOS, Mac |
| [skill cyl-license](skills/cyl-license/SKILL.md) | `skills`, `licenses` | iOS, Android, HarmonyOS, Flutter, React Native, mini program |
| [skill cyl-naming](skills/cyl-naming/SKILL.md) | `skills`, `code-style` | Android, HarmonyOS, Flutter, React Native, mini program |
| [skill cyl-new-project](skills/cyl-new-project/SKILL.md) | `skills`, `example-demos` | iOS, Android, mini program |
| [skill cyl-plus-button](skills/cyl-plus-button/SKILL.md) | `skills`, `dependencies` | iOS, Android |
| [skill cyl-resources](skills/cyl-resources/SKILL.md) | `skills`, `resources` | iOS, Android, HarmonyOS, mini program, Mac |
| [skill cyl-scripts](skills/cyl-scripts/SKILL.md) | `skills`, `scripts` |  |
| [skill cyl-search-field](skills/cyl-search-field/SKILL.md) | `skills`, `core` | iOS, Android, HarmonyOS, Flutter, React Native, mini program |
| [skill cyl-simulator-run](skills/cyl-simulator-run/SKILL.md) | `skills`, `testing` | iOS, Android, HarmonyOS |
| [skill cyl-spm-example](skills/cyl-spm-example/SKILL.md) | `skills`, `example-demos` | iOS, Flutter, React Native |
| [skill cyl-sub-repositories](skills/cyl-sub-repositories/SKILL.md) | `skills`, `dependencies` | iOS, Android, HarmonyOS, Flutter, React Native, mini program, Mac |
| [skill cyl-tabbar-integration](skills/cyl-tabbar-integration/SKILL.md) | `skills`, `dependencies` | iOS, Android |
| [skill cyl-task-start](skills/cyl-task-start/SKILL.md) | `skills`, `workflow` | iOS, Android, HarmonyOS, Mac |
| [skill cyl-verify](skills/cyl-verify/SKILL.md) | `skills`, `testing` | iOS, Android, HarmonyOS, Flutter, React Native, mini program, Mac |
| [skill cyl-xcode-compat](skills/cyl-xcode-compat/SKILL.md) | `skills`, `macos` | iOS, Android |
| [skill swift-api-design-guidelines](skills/swift-api-design-guidelines/SKILL.md) | `skills`, `code-style` (third-party) |  |
| [skill swift-architecture](skills/swift-architecture/SKILL.md) | `skills`, `code-style` (third-party) |  |
| [skill swift-concurrency](skills/swift-concurrency/SKILL.md) | `skills`, `code-style` (third-party) | iOS |
| [skill swift-language](skills/swift-language/SKILL.md) | `skills`, `code-style` (third-party) | iOS |
| [skill swift-testing](skills/swift-testing/SKILL.md) | `skills`, `code-style` (third-party) | iOS, Mac |
| [skill uikit-layouting](skills/uikit-layouting/SKILL.md) | `skills`, `code-style` (third-party) |  |
| [skill uikit](skills/uikit/SKILL.md) | `skills`, `code-style` (third-party) | iOS |
| [skill cyl-search-integration](integrator-skills/cyl-search-integration/SKILL.md) | `skills`, integrator | iOS |
| [learn-codebase guide](learn-codebase/README.md) | `memory` | iOS, Android, HarmonyOS, Flutter, React Native, mini program, Mac |
| [old-path pointer](../learn-codebase/README.md) | `memory` |  |
| [notes: report and change list (2)](learn-codebase/notes/) | `memory` | iOS, Android, HarmonyOS, Flutter, React Native, mini program |
| [notes: iOS core and search (4)](learn-codebase/notes/) | `memory` | iOS, Android, HarmonyOS, Flutter, React Native, mini program |
| [notes: iOS example and tests (5)](learn-codebase/notes/) | `memory` | iOS, Android, HarmonyOS, Flutter, React Native, mini program |
| [notes: Android (4)](learn-codebase/notes/) | `memory` | iOS, Android, HarmonyOS, Flutter, React Native |
| [notes: Flutter (3)](learn-codebase/notes/) | `memory` | iOS, Android, Flutter, React Native, mini program, web, Mac |
| [notes: HarmonyOS (4)](learn-codebase/notes/) | `memory` | iOS, Android, HarmonyOS, Flutter, React Native |
| [notes: React Native (3)](learn-codebase/notes/) | `memory` | iOS, Android, HarmonyOS, Flutter, React Native, mini program, web, Mac |
| [notes: mini program (5)](learn-codebase/notes/) | `memory` | iOS, Android, HarmonyOS, Flutter, mini program, Mac |
| [notes: scripts, CI, docs (3)](learn-codebase/notes/) | `memory` | iOS, Android, HarmonyOS, Flutter, React Native, mini program, Mac |

## Reference files merged from `master` (2026-11-30, pull request 18)

Written for the older Objective-C tree: where one differs from the rules of this branch or from the code, those win.

- `project-rules`: [project-rules.md](project-rules.md)
- `public-api-comments`: [public-api-comments.md](public-api-comments.md)
- `xcode-project`: [xcode-project.md](xcode-project.md)
- `search-bar-placement`: [search-bar-placement.md](search-bar-placement.md)
- `issue-1317`: [issue-1317.md](issue-1317.md)
- `cyl-tabbar`: [cyl-tabbar.md](cyl-tabbar.md)
- `verification`: [verification.md](verification.md)
- `task-log`: [task-log.md](task-log.md)
- `commit-readiness`: [commit-readiness.md](commit-readiness.md)
