---
name: cyl-resources
description: "Adding, changing, copying or comparing an image, an icon or another resource file of a core on any platform: iOS first, byte-identical copies in every other core, provenance and the consistency check."
---

# Resource files

Full rule: `docs/instructions/resources.md` (tag `resources`). Read it in full before the work.

## Steps

1. The source is `Resources/CYLSearchViewController.bundle`. A new or changed image lands there first (macOS session);
   never export or rasterize an SF Symbol.
2. Copy the same bytes into the Android, HarmonyOS and mini program cores; folders and names: the table in the tag file.
3. Make each core's name lookup find the new image; no own drawing, Material icon or system symbol in its place.
4. Update `ICON-SOURCES`, the notices and the license files beside every copy (skill `cyl-license`).
5. Run the check of rule 6 (no output) and the mini program's `npm test`.
6. Example files change only with the owner's permission (skill `cyl-fix-in-core`).
7. Before a git operation, read `docs/instructions/git.md` in full (skill `cyl-commit`).
