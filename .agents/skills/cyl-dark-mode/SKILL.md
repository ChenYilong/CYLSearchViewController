---
name: cyl-dark-mode
description: Use for anything drawn in light and dark mode in this repository, and when placeholder art, an animation or an icon is invisible or not tinted in dark mode.
---

# Dark mode

Full rules: [docs/instructions/dark-mode.md](../../../docs/instructions/dark-mode.md).

1. Check light and dark, with a labeled screenshot of both.
2. One-color art relies on `CYLAnimatedItemView`'s `automatic` rendering mode; add no tint override in the core.
3. Not tinted? List the file's fill and stroke colors: more than one color (beyond +-2/255), a gradient or an image
   layer means `automatic` keeps the file's colors.
4. Prove it with a local, uncommitted change to the file, then have the file's owner fix it and move the pin.
5. The core's own icon images are templates; core colors are dynamic.
