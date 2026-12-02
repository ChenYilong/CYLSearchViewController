---
name: cyl-example-taglist
description: "Use when a demo or example needs a table-view-like grouped list (sections): show it as CollectionViewClassifyMenu's tag list instead, with sections, adaptive tag width, wrapping titles, 3-row fold with the tail control (last tag, icon only), tap = cell tap, long-press subtitle bubble."
---

# Grouped example lists as tag lists

Full rule: [docs/instructions/example-demos.md](../../../docs/instructions/example-demos.md) (tag: `example-demos`).

## Steps

1. Find the grouped list (table view with sections, settings-style rows) in the example of the platform.
2. Replace it with the platform's tag list: each cell is a tag (main title and icon), each section has a header with a
   non-empty title. Default initialization first; adaptive tag width, so a row holds as many tags as possible.
3. Allow the tag title to wrap (ClassifyMenu's title wrapping API). Fold after 3 rows; the fold control is the tail control: the last tag of the list, the chevron icon only, never title text, no `more` / `less` labels, no header trailing button; set position tail and content icon EXPLICITLY wherever the pinned core default is not already tail + icon (Android defaults to icon-and-title).
4. A tag tap behaves like the cell tap. A long press shows the subtitle in a small floating bubble with an arrow, through the
   tag list's long-press API.
5. A missing capability is added to the core or bridge first, never worked around in the example (`cyl-fix-in-core`).
6. The tag list uses the Liquid Glass background through the core's one parameter (`backgroundStyle` `liquidGlass`), no custom fills.
7. Put a gradient behind the glass tag list (page background gradient, list background clear; example-demos.md rule 7).
8. Build and screenshot the page before reporting (`cyl-verify`).
9. `sh scripts/check-example-taglist.sh` fails when a demo menu is a plain cell list or a tag list lacks the glass style or the explicit tail icon.
10. Liquid Glass is the preferred style, not the only one: one example switch makes the tag lists and the tab bar flat,
    and the untouched switch shows liquid (example-demos.md, rules 11 and 12). Step 6 describes the liquid side.
11. The gradient uses the two colors `#00033F` and `#00FFBC` (rule 13).
12. The gradient moves in two waves and is pale in light mode, deep in dark mode, switching live (example-demos.md rules
    13 and 14: copy the stops and wave values; still with reduce motion).
