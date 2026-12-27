# cyl-search-web

CYLSearchViewController for the web: the [BottomSearchBar style](https://github.com/ChenYilong/CYLSearchViewController/blob/master/docs/bottom-search-bar.md) of the search bar as
a custom element, in two looks. Plain ES modules and shadow DOM: no dependency, no build step. Not published to npm
(`"private": true`).

| Element / module | iOS | What it is |
| --- | --- | --- |
| `<cyl-search-bar>` | `CYLSearchBarView.bottomSearchBar` | A bar floating at the bottom of the page: a round button, the field, a round close button while searching |
| `<cyl-search-tags>` | the tag list of the suggestions | Capsule tags under a header, folded to 3 rows; the last tag (a chevron) expands |
| `core/CYLSearchPageLoadState.js` | `CYLSearchPageLoadState` | The load of a page; bound to the bar it shows the progress and a stop button |
| `core/CYLSearchResources.js` | `CYLSearchResources` | Strings in English, Japanese, Simplified and Traditional Chinese; the iOS bundle's images |

## Demo and tests

The demo and the tests are not in the npm package. In a clone of
[the repository](https://github.com/ChenYilong/CYLSearchViewController), folder `CrossPlatform/web-cylsearch`:

```sh
npm start   # python3 -m http.server 8123; open http://127.0.0.1:8123/example/
npm test    # node --test
```

The demo has a Liquid Glass / Flat switch. Submit `error` to see a failed load and Retry.

## Use

```html
<cyl-search-bar background-style="liquidGlass" navigation-image="filter.svg" navigation-label="Filter"></cyl-search-bar>
<script type="module">
  import { CYLSearchPageLoadState } from './src/index.js';
  const bar = document.querySelector('cyl-search-bar');
  const load = new CYLSearchPageLoadState();
  bar.bindLoadState(load);
  bar.addEventListener('submit', (event) => load.pageStarted(event.detail.text));
  bar.addEventListener('stoptap', () => load.pageLeft());
  bar.addEventListener('bottominsetchange', (event) => { document.body.style.paddingBottom = `${event.detail.inset}px`; });
</script>
```

Give the page `<meta name="viewport" content="..., viewport-fit=cover">`, so that the bar sees the safe area.

## The one look option: `background-style`

| Value | Look |
| --- | --- |
| `liquidGlass` (default) | A translucent fill over `backdrop-filter: blur(16px) saturate(180%)`, a bright rim and a shadow |
| `flat` | A plain fill and a hairline (`#f5f5f5`, dark `#262626`) |

Liquid glass falls back to a nearly opaque fill where `backdrop-filter` is not supported, and to the flat fill for a
person who asks the system to reduce transparency (`prefers-reduced-transparency`; a macOS with "Reduce transparency"
on shows this). The glass is a blur, a rim and a shadow; it does not refract as the reference's WebGL lens does.

An ancestor of the bar with `filter`, `opacity` below 1, a mask or its own `backdrop-filter` stops the glass from
seeing the page behind it.

## `<cyl-search-bar>`

| Attribute | Default | Meaning |
| --- | --- | --- |
| `placeholder`, `lang` | localized "Search", the browser's language | The field's texts |
| `navigation-image`, `navigation-label` | none | The round button before the field and its screen reader label |
| `bottom-resting-gap`, `bottom-side-inset` | 16, 12 (px) | The gap under the bar at rest and its distance from the sides |
| `bottom-inset` | the bottom safe area | What covers the bottom of the page, for example your own tab bar (px) |
| `bottom-fade-color` | `Canvas` (the system page color) | The color fading in behind the bar; taps on the opaque strip below the fade are the bar's. `none` draws none, and content runs under the glass |

Properties: `value`, `backgroundStyle`, `bottomContentInset`. Methods: `focus()`, `bindLoadState(state)`.
Events: `textchange` and `submit` `{ text }`, `focuschange` `{ focused }`, `cancel`, `navigationtap`, `stoptap`,
`bottominsetchange` `{ inset }`.

The bar is 8 px above the on-screen keyboard, read from `window.visualViewport`. iOS Safari scrolls the page when the
field takes the focus; for 1.5 s, or until the next touch, the bar puts the page back where it was. Seen in the iOS 26.5
Simulator's Safari, not yet on a physical phone.

`<cyl-search-tags>`: attributes `background-style`, `heading`, `lang`; property `tags`; event `tagselect` `{ tag }`.

## Not ported

The navigation bar style and its default search button, `CYLSearchView` (results, cache, pull-to-refresh, placeholders),
the multiple mode, the load error page as a component (the demo draws its own from the state), tag long press, and the
room above a tab bar (there is no web CYLTabBarController). The tags are this package's own: CollectionViewClassifyMenu
has no web tag list yet.

## Design reference and license

The look and the structure (a field with round buttons, glass surfaces) were informed by
[`glass-search.tsx`](https://github.com/bilalgursen/liquid-glass/blob/main/src/components/liquid-glass/glass-search.tsx)
of bilalgursen/liquid-glass (MIT, Copyright (c) 2026 Bilal Abdullah Gürşen). No code of it is copied.

MIT, see `LICENSE`. The images in `src/images/` are byte-identical copies of the iOS core bundle, with their notices
there.
