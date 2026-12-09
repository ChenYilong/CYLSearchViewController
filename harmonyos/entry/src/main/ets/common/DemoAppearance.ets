import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { CYLTagBackgroundStyle } from 'cyl-collection-view-classify-menu';
import { CYLSearchTagListStyle } from 'cyl-search-view-controller';

/**
 * The example's look (docs/instructions/example-demos.md, "Liquid Glass first", iOS `CYLDemoAppearance`): Liquid Glass
 * unless the style button on the Examples page chose the flat style. Kept in AppStorage (`pages/Index.ets` watches it)
 * and in preferences (kept across launches).
 */
export const CYL_DEMO_FLAT_STYLE_KEY: string = 'CYLDemoFlatStyle';

/** `--pi CYLDemoStillWaves 1` (and the UI tests): the waves of the backdrop stand still. */
export const CYL_DEMO_STILL_WAVES_KEY: string = 'CYLDemoStillWaves';

const CYL_DEMO_LOOK_PREFERENCES: string = 'CYLDemoAppearance';

export function cylDemoUsesLiquidGlass(): boolean {
  return !(AppStorage.get<boolean>(CYL_DEMO_FLAT_STYLE_KEY) ?? false);
}

/** The tag background of the look, for a style's `backgroundStyle` and `sectionBackgroundStyle`. */
export function cylDemoTagStyle(): CYLTagBackgroundStyle {
  return cylDemoUsesLiquidGlass() ? CYLTagBackgroundStyle.liquidGlass : CYLTagBackgroundStyle.flat;
}

/** The name `CYLSearchTagListStyle.applyBackgroundStyle` takes. */
export function cylDemoTagStyleName(): string {
  return cylDemoUsesLiquidGlass() ? 'liquidGlass' : 'flat';
}

// The core's own tag lists (suggestions as tags) follow the look; set before AppStorage, whose watchers rebuild pages.
function cylApplyDemoLook(flat: boolean): void {
  CYLSearchTagListStyle.tagBackgroundStyle = flat ? CYLTagBackgroundStyle.flat : CYLTagBackgroundStyle.liquidGlass;
  AppStorage.setOrCreate<boolean>(CYL_DEMO_FLAT_STYLE_KEY, flat);
}

/** Reads the kept choice, before any page is built. */
export function cylLoadDemoLook(context: common.Context): void {
  let flat = false;
  try {
    const store = preferences.getPreferencesSync(context, { name: CYL_DEMO_LOOK_PREFERENCES });
    flat = store.getSync(CYL_DEMO_FLAT_STYLE_KEY, false) as boolean;
  } catch (error) {
    flat = false;
  }
  cylApplyDemoLook(flat);
}

/** The one switch: keeps the choice and applies it now. */
export function cylSetDemoFlatStyle(context: common.Context, flat: boolean): void {
  try {
    const store = preferences.getPreferencesSync(context, { name: CYL_DEMO_LOOK_PREFERENCES });
    store.putSync(CYL_DEMO_FLAT_STYLE_KEY, flat);
    store.flush();
  } catch (error) {
    // Kept for this run only.
  }
  cylApplyDemoLook(flat);
}
