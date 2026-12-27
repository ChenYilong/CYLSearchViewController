# H5 (web) port of CYLSearch

The web port lives in [CrossPlatform/h5-cylsearch](../CrossPlatform/h5-cylsearch/README.md).

## TODO (2026-12-27): H5 port with a liquid glass and a flat style

### Context

- Branch `ChenYilong/cylsearchviewcontroller-task`, cut from `master` at `044fd11`. Orca task `task_6bf7427553cb`.
- Design reference for the look and structure only:
  [glass-search.tsx](https://github.com/bilalgursen/liquid-glass/blob/main/src/components/liquid-glass/glass-search.tsx).
  License: MIT, Copyright (c) 2026 Bilal Abdullah Gürşen. No code is copied.
- Conventions followed: `CrossPlatform/wechat-miniprogram-cylsearch` and
  [bottom-search-bar.md](bottom-search-bar.md).

### Requirements

1. An H5 version of cylsearch under `CrossPlatform/`, with a liquid glass style and a flat style.
2. A search field with a round button; the bottom search bar behaviour; page-load and tag concepts where they apply.
3. Two styles selectable by one option; liquid glass uses `backdrop-filter`, with a fallback without it.
4. A demo page that shows both styles.
5. Tests for the logic.
6. Verified in a real browser: labelled screenshots of both styles, light and dark, in the image repository.
7. One draft pull request, never merged or marked ready.

### Prompt (verbatim; English)

> Owner request: implement an H5 (web) version of cylsearch with a liquid glass style and a flat design style.
> Reference: https://github.com/bilalgursen/liquid-glass/blob/main/src/components/liquid-glass/glass-search.tsx Read it
> for the look and the structure only. Check that repo's license first. Write our own code; do not copy its source
> verbatim. Where: put the H5 version next to the other cross-platform ports under CrossPlatform/. Look at how
> CrossPlatform/wechat-miniprogram-cylsearch is laid out and follow its conventions, including the bottom search bar
> behaviour and the page-load and tag concepts where they apply. Scope: 1. A search field with a round button. 2. Two
> styles selectable by one option. Liquid glass uses backdrop-filter, with a fallback when it is not supported. Flat uses
> plain surfaces. 3. A demo page that shows both styles. 4. Tests for the logic, if the folder has a test setup. Keep to
> the existing conventions and to CLAUDE.md and AGENTS.md. Verify in a real browser: serve the demo, take screenshots of
> both styles in light and dark, label them, and put the pictures in ChenYilong/ChenYilong under
> CYLSearchViewController/docs/assets/. Open one draft PR. Never merge it and never mark it ready for review. Report: the
> PR link, the file list, the license finding, and the screenshot links.

### Acceptance

- 100: every requirement above, `npm test` passes, both styles and the no-`backdrop-filter` fallback seen in a browser
  with no console error, screenshots labelled and linked here, the draft pull request open, H5 tests run in CI, and the
  on-screen keyboard placement seen on a phone.
- 60: requirements 1 to 7 with passing tests and the labelled screenshots.

### Status

Started 2026-12-27.
