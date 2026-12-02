# Attachments and images (tag: `assets`)

Details of the `assets` tag of [AGENTS.md](../../AGENTS.md) and [instructions.md](../../instructions.md). Added 2026-12-02 by the owner.

## Where attachments live

Screenshots and other attachments (images, videos) are not stored in this repository. They live in the image repository
https://github.com/ChenYilong/ChenYilong, in the folder named like this repository:

| What | Value |
|:---|:---|
| Folder in the image repository | `CYLSearchViewController/docs/assets/` |
| Browse | https://github.com/ChenYilong/ChenYilong/tree/master/CYLSearchViewController/docs/assets |
| One file, web page | `https://github.com/ChenYilong/ChenYilong/blob/master/CYLSearchViewController/docs/assets/<name>` |
| One file, raw bytes (use this in Markdown image links) | `https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/<name>` |
| Local path (preferred) | `../ChenYilong/CYLSearchViewController/docs/assets/<name>` |

The pattern for any project: `<project>/docs/assets/` in the image repository, for example `CYLTabBarController/docs/assets/`.

## Loading order (downloading or loading an attachment, images above all)

1. Use the local path `../ChenYilong/CYLSearchViewController/docs/assets/`. Assume that a clone of the image repository sits
   beside this project (the parent folder of the project root holds both `CYLSearchViewController` and `ChenYilong`).
   In a linked worktree the path is relative to the project root, not to the worktree: use the folder that sits beside the
   main checkout.
2. If the file is not there, run `git pull` in `../ChenYilong` and look again.
3. Only if it is still missing, load the network resource (the `blob/master` or raw URL above).

Never commit an attachment to this repository. To add one, put it in the local clone of the image repository under
`CYLSearchViewController/docs/assets/`, commit it there (a normal commit; fetch and rebase first; other projects write to the same repository, so
touch only this project's folder; never force-push) and then link it from the document.

## Reading outside the project (file scope)

The owner authorized reading `../ChenYilong/CYLSearchViewController/docs/assets/` (and `git pull` in `../ChenYilong`) on 2026-12-02.
This is the only exception to [file-scope](file-scope.md); other paths outside the project still need the owner's authorization.

## Prompts

- Prompt (verbatim, 2026-12-02): "把截图移到图片仓库、改写历史（强推）。修改agent 相关文件告知附件存储位置： 图片仓库地址为：https://github.com/ChenYilong/ChenYilong 在该仓库新建本仓库同名文件夹 ，在文件夹下新家 文件夹 docs在再docs下文件文件夹 assets 存放本仓库截图。举例说明 如果本仓库叫CYLTabBarController 那么附件存储地址应为 https://github.com/ChenYilong/ChenYilong/CYLTabBarController/docs/assetsq"
- Prompt (English): "Move the screenshots to the image repository and rewrite history (force push). Change the agent files to say
  where attachments are stored: the image repository is https://github.com/ChenYilong/ChenYilong; create a folder with this
  repository's name in it, inside it a folder `docs`, inside that a folder `assets`, and keep this repository's screenshots
  there. For example, for a repository named CYLTabBarController the attachment location is
  https://github.com/ChenYilong/ChenYilong/CYLTabBarController/docs/assetsq" (the trailing `q` is a typo; GitHub also needs
  `/tree/master/` or `/blob/master/` in such a URL).
- Prompt (verbatim, 2026-12-02): "为agent 文档英文增加或者更新如下tag：assets。遵循如下原则：在下载、加载附件尤其是图片时，优先使用本地路径  ../ChenYilong/ CYLSearchViewController/docs/assets/ 路径替代https://github.com/ChenYilong/ChenYilong/blob/master/ CYLSearchViewController/docs/assets/  ，你应默认在本项目同级别目录下已经有https://github.com/ChenYilong/ChenYilong 仓库，如果无法在本地找到附件，对https://github.com/ChenYilong/ChenYilong 执行git pull 再次寻找附件，如果还是没有，再加载https://github.com/ChenYilong/ChenYilong 的网络资源。"
- Prompt (English): "Add or update this tag in the English agent documents: `assets`. Principle: when downloading or loading
  attachments, especially images, prefer the local path `../ChenYilong/CYLSearchViewController/docs/assets/` over
  `https://github.com/ChenYilong/ChenYilong/blob/master/CYLSearchViewController/docs/assets/`; assume the repository
  https://github.com/ChenYilong/ChenYilong is already checked out beside this project; if the attachment is not found
  locally, run `git pull` in that repository and look again; if it is still missing, load the network resource of that repository."

## Migration status (2026-12-02)

| Step | State |
|:---|:---|
| Upload the images to the image repository | Done: commit `ab7ec46` on its `master`, 800 files (740 at the branch head, 60 that exist only in this branch's history); sampled raw URLs return 200 (4 of 800 checked) |
| Agent files (`AGENTS.md`, `instructions.md`, this file) | Done in the commit that adds this file |
| Rewrite document links to the raw URLs (502 links in 20 files), the screenshot label checker (checks the raw-URL lines) | Done 2026-12-02 |
| The skills that mention `docs/assets` (`cyl-commit`, `cyl-verify`, `cyl-fix-in-core`; `cyl-docs` already said it) | Done 2026-12-02 (one appended line each). This repository has no generated docs navigation. The memory files: done in the agent's memory, outside this repository |
| Remove the images from this branch's history (force push of `feat/harmonyos-parity` only; `master` stays as it is) | Approved by the owner 2026-12-02 (prompt in docs/Release.md); in progress: freeze of the other sessions, backup bundle, dry run with the check that no content outside `docs/assets` changes, then the force push. Scope: the 1426 commits after the merge base `55022ba`; the 32 files that `master` already has under `docs/assets` stay |

## Missing-image check (2026-12-03, owner: "fix the lost image resources")

- Prompt (verbatim): "阅读agent文档assets tag 根据图片新规则 修复图片资源丢失问题"
- Prompt (English): "Read the assets tag of the agent documents and, following the new image rules, fix the lost image resources."
- Result at `master` `78496f2b` (pull request 11 is merged on 2026-12-02; the history rewrite of row "Remove the images from this branch's history" above no longer applies: `master` holds those commits and is never rewritten):
  1. Every Markdown image link (338) resolves: 506 raw links into the image repository checked against the exact, case-sensitive tree of its `origin/master` (801 files under `CYLSearchViewController/docs/assets`): 0 missing (the only unresolved text is the placeholder `<name>` in this file). Relative links: 0 missing.
  2. The 739 files still tracked here under `docs/assets` all exist in the image repository with identical content (blob ids compared): nothing is lost if they are removed from this tree later.
  3. One real defect: the README header GIF `CYLSearchViewController/it_is_effect_show__SearchBar.gif` was committed here and linked as a `blob/master` page URL. It is now in the image repository (commit `bcd7717`) and the README links its raw URL (HTTP 200).
- DONE 2026-12-03 (agent decision, owner may overrule): the 739 duplicates and the GIF are removed from the tree of `release/0.1.0` in their own commit (rule: never commit an attachment here; nothing reads them locally: the label checker and workflow only filter on the path). History keeps every file; `master`'s history is not rewritten (outside the approved scope: only `feat/harmonyos-parity` was approved for a rewrite, and no image is lost).
