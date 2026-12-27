# Web port of CYLSearch

The web port lives in [CrossPlatform/web-cylsearch](../CrossPlatform/web-cylsearch/README.md).

## DONE (2026-12-27): Web port with a liquid glass and a flat style

### Context

- Branch `ChenYilong/cylsearchviewcontroller-task`, cut from `master` at `044fd11`. Orca task `task_6bf7427553cb`.
- Design reference for the look and structure only:
  [glass-search.tsx](https://github.com/bilalgursen/liquid-glass/blob/main/src/components/liquid-glass/glass-search.tsx).
  License: MIT, Copyright (c) 2026 Bilal Abdullah Gürşen. No code is copied.
- Conventions followed: `CrossPlatform/wechat-miniprogram-cylsearch` and
  [bottom-search-bar.md](bottom-search-bar.md).

Renamed 2026-12-27 (owner rule, relayed by the coordinator): "do not put h5 in the name of the web/html/h5 version of
this component; use web instead". The package is `cyl-search-web`; npm publishing waits for the owner. The prompt
below is a verbatim quote and keeps its wording.

### Requirements

1. A web version of cylsearch under `CrossPlatform/`, with a liquid glass style and a flat style.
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
  with no console error, screenshots labelled and linked here, the draft pull request open, web tests run in CI, and the
  on-screen keyboard placement seen on a phone.
- 60: requirements 1 to 7 with passing tests and the labelled screenshots.

### Status

Done except what is listed under "Open" (2026-12-27). Code: `956b8e0` and `eba3eb3`, draft pull request
[#110](https://github.com/ChenYilong/CYLSearchViewController/pull/110).

- `npm test` in `CrossPlatform/web-cylsearch`: 15 passed. `scripts/check-licenses.sh`: OK (10 files).
- Driven in Chrome with real pointer and text input: focus, close, Escape, the round button, tag tap, fold and unfold,
  submit, stop, failure, Retry, the style switch and its stored choice; no console error.
- This Mac has "Reduce transparency" on: there the glass style shows its opaque fill, as intended. The screenshots
  emulate that preference off.
- License of the reference: MIT, Copyright (c) 2026 Bilal Abdullah Gürşen. No code is copied.

- `eba3eb3`, after review: `document.createElement('cyl-search-bar')` works, taps in the fade reach the list (only the
  opaque strip takes them; checked in Chrome, light and dark), and tag widths are rounded up.
- `8478e3e`: renamed to web. The screenshots below were retaken at this commit.

### Screenshots

- ![Liquid glass, light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/web-search-bar-liquid-glass-chrome159-20261227.png) Liquid glass. Web, Google Chrome 159.0.8154.113 headless, 390x844 @3x, macOS 27.4; commit 8478e3e, 2026-12-27 NZDT.
- ![Flat, light and dark](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/web-search-bar-flat-chrome159-20261227.png) Flat. Web, Google Chrome 159.0.8154.113 headless, 390x844 @3x, macOS 27.4; commit 8478e3e, 2026-12-27 NZDT.
- ![Page load, empty states and fallback](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/web-search-bar-states-fallback-chrome159-20261227.png) Page load, no results, and the fallback without `backdrop-filter`. Web, Google Chrome 159.0.8154.113 headless, 390x844 @3x, macOS 27.4; commit 8478e3e, 2026-12-27 NZDT.

### Open

Score 87 of 100.

- TODO (8): the web tests are not in CI (`platforms.yml`, `scripts/ci-platforms.sh`, `scripts/local-ci.sh`): pull
  request #108 has merged, #109 still edits these files. Add a `web` job after it merges.
- TODO (3): the keyboard placement is not seen on a physical phone; desktop Safari is not tried.
- TODO (2): the suggestion tags are this package's own; a web tag list belongs in CollectionViewClassifyMenu. No long
  press.

## DONE (2026-12-27): Safari, Firefox and phone keyboard tests; publish blockers

### Context

Same branch and draft pull request #110. Orca task `task_d4e6fa0fea9e`. The owner wants these tests done before a publish.

### Requirements

1. Safari test of the web component (iOS Simulator Safari, iPhone 17, iOS 26.5, when no real Safari is free).
2. Firefox test (Playwright) of the same demo.
3. Phone keyboard: in the Simulator's Safari the bar stays above the keyboard and the page pans, in both styles.
4. Labelled screenshots of each in the image repository.
5. Fix the publish blockers in the README (a link leaving the package; `npm start` and `npm test` of folders that are
   not shipped). `"private": true` stays until the owner says publish. No real `npm publish`.
6. The pull request stays a draft.

### Prompt (verbatim; English)

> The owner answered: first finish Safari, Firefox and phone keyboard tests, then publish. Please do, on the PR 110
> branch: (1) Safari: test the web component in Safari, using the iOS Simulator Safari (iPhone 17, iOS 26.5) if no real
> Safari is free on the Mac; (2) Firefox: test in Firefox (Playwright) on the same demo; (3) phone keyboard: in the iOS
> Simulator Safari, open the search field and check the bar stays above the keyboard and the page pans, in both styles.
> Screenshot each, label it, and put the pictures in ChenYilong/ChenYilong under CYLSearchViewController/docs/assets/.
> Also fix the three publish blockers on the branch, but keep private true until the owner says publish: the README links
> to a file outside the package, and the README names npm start and npm test whose folders are not shipped. Report the
> results per browser. Keep PR 110 a draft: do not merge, do not mark it ready. Do not run a real npm publish.

### Acceptance

- 100: requirements 1 to 6, every behaviour checked in each browser, screenshots labelled and linked.
- 60: a screenshot and a stated result per browser, keyboard case included.

### Status

DONE (2026-12-27), code `0688078`. Publishing still waits for the owner; `"private": true` stays.

| Browser | Result |
| --- | --- |
| Firefox 162.0.1 (Playwright, headless) | 64 behaviour checks passed: both styles, light and dark; no console error. The blur is not verified (below) |
| Chrome 159.0.8154.113 (headless) | Rerun on `0688078`: both styles, light and dark, and the fallback; no console error |
| iOS 26.5 Safari (Simulator, iPhone 17), software keyboard | Passed after a fix: bar 8 px above the keyboard, suggestions shown, both styles, light and dark |
| iOS 26.5 Safari, touches | Round button, unfold, tag tap, close, typing and Return passed with touches, the failed load with a scripted submit; a swipe with the keyboard open reaches the last tags in both styles |
| iOS 26.5 Safari, look | The glass blurs what is behind the field |
| Desktop Safari | Not tested; `safaridriver` gave no session on this Mac |

- Bug found and fixed: on a page's first focus Safari scrolled by the keyboard height. The suggestions left the screen
  and `innerHeight` shrank with the keyboard, so the computed inset was 0.
- Left: not tried on a physical phone.
- Firefox: the Playwright build draws no `backdrop-filter` at all, not even on a plain `div`, headless or headed, so
  it neither confirms nor rejects the glass there. Its computed style accepts it, so the translucent fill applies.
- README: no link leaves the package, and it says that the demo and tests are only in the repository. A publish dry
  run does not check `"private"`; a real publish would fail until it is removed.

- `872c5e7`: `master` gained a Lint workflow (#108); merged, and ESLint now reads the web files as ES modules.
  Local CI `--quick` there: 33 passed, `pwsh` not installed, macOS jobs not run.

### Screenshots (commit `0688078`)

- ![Safari keyboard](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/web-search-bar-keyboard-safari-ios265-20261227.png) Web, iOS Safari 26.5, iOS Simulator iPhone 17, iOS 26.5, host macOS 27.4; commit 0688078, 2026-12-27 NZDT.
- ![Safari touches](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/web-search-bar-touch-safari-ios265-20261227.png) Web, iOS Safari 26.5, iOS Simulator iPhone 17, iOS 26.5, host macOS 27.4; commit 0688078, 2026-12-27 NZDT.
- ![Firefox](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/web-search-bar-firefox162-20261227.png) Web, Firefox 162.0.1 (Playwright), 390x844 @3x, host macOS 27.4; commit 0688078, 2026-12-27 NZDT.

## DONE (2026-12-27): 8 px above the keyboard after a swipe

- Context: same branch and draft pull request #110, Orca task `task_a0505fb99c76`.
- Requirements: the bar sits 8 px above the keyboard also after a swipe; rerun the iOS 26.5 Safari keyboard check with a
  screenshot; the pull request stays a draft, `"private": true` stays, nothing is published.
- Prompt (verbatim; English): "Owner rule: the bar sits a fixed 8 px above the keyboard. Your report: after a swipe with
  the keyboard open the bar sits 16 px above the visible bottom. Fix it to 8 px, rerun the iOS 26.5 Safari keyboard check
  with a screenshot, and keep PR 110 a draft with private true. Publish nothing."
- Acceptance: 100: 8 px measured before and after a swipe, both styles, screenshot linked; 60: measured in one style.
- Status: DONE (2026-12-27), code `20016c1`. In the Simulator the bar is 8 px over the keyboard when it opens, after a
  swipe to the end and part way back, in both styles (measured, and seen). Two causes: a panned Safari reports the scroll
  as a viewport offset, which also hid the bar behind the keyboard part way through a scroll; a swipe past the page's end
  shrinks the visible area, which the component now scrolls back. Desktop Safari and a physical phone: untested. Firefox
  blur: unverified.

![8 px over the keyboard](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLSearchViewController/docs/assets/web-search-bar-keyboard-gap-safari-ios265-20261227.png) Web, iOS Safari 26.5, iOS Simulator iPhone 17, iOS 26.5, host macOS 27.4; commit 20016c1, 2026-12-27 NZDT.
