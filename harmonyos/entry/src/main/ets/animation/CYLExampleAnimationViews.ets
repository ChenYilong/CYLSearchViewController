/**
 * The example's animation engines: `cylRegisterExampleAnimationEngines()` registers CYLTabBarController's engine views
 * (`CYLAnimatedItemLottie`, `CYLAnimatedItemPAG`, `CYLAnimatedItemRive`, `CYLAnimatedItemGIF`, `CYLAnimatedItemSVGA`), so
 * every search bar item's animated icon plays through `CYLAnimatedItemView`'s default engine view. The example's own
 * players are gone: engine fixes live in CYLTabBarController and are shared by every app that uses it. Same as
 * CollectionViewClassifyMenu's example (`harmony/entry/src/main/ets/animation`, the pinned
 * `collectionViewClassifyMenuCommit`). Example layer only; `cylsearch` depends on no animation library.
 */
import { CYLAnimatedItemEngines, CYLAnimatedItemGIF, CYLAnimatedItemSVGA } from 'cyl-animated-item';
import { CYLAnimatedItemLottie } from 'cyl-animated-item-lottie';
import { CYLAnimatedItemPAG } from 'cyl-animated-item-pag';
import { CYLAnimatedItemRive } from 'cyl-animated-item-rive';
import { CYLAnimatedItemEnginePlaceholderAnimator } from 'cyl-table-view-place-holder';

/**
 * Registers the engines the example plays (Lottie, PAG, Rive, GIF, SVGA), for the items and for CYLTableViewPlaceHolder's
 * placeholders. Called once, before any item is shown (`EntryAbility.onCreate`). With the ability's context, the x86_64
 * engine kit is read first (PAG and Rive then play on the x86_64 emulator).
 *
 * The placeholder core registers GIF only; without the Lottie animator an empty cache showed the static icon where
 * Android plays the cactus (`CYLPlaceholderNoDrafts.json`, docs/task-log.md, "sweep every open TODO", item 4).
 */
export function cylRegisterExampleAnimationEngines(context?: Context): void {
  if (context !== undefined) {
    CYLAnimatedItemEngines.loadX86_64DebugEngines(context);
  }
  CYLAnimatedItemLottie.register();
  CYLAnimatedItemPAG.register();
  CYLAnimatedItemRive.register();
  CYLAnimatedItemGIF.register();
  CYLAnimatedItemSVGA.register();
  for (const type of ['Lottie', 'PAG', 'Rive', 'SVGA']) {
    CYLAnimatedItemEnginePlaceholderAnimator.registerForType(type);
  }
}
