// The room a BottomSearchBar keeps above CYLTabBarController's tab bar (docs/bottom-search-bar.md, "Room for the tab
// bar"). Optional: import it from `cyl-search-view-controller-react-native/bottom-tab-bar`; the package itself does not
// need the tab bar.

import { Platform } from 'react-native';

/** The `installAtBottom` options the tab bar decides. */
export type CYLSearchBottomBarRoom = {
  restingGap: number;
  sideInset: number;
  bottomInset: number;
};

/**
 * The room above a CYLTabBar of `styleType`, for a page that runs behind it (iOS `CYLTabBarController` as
 * `CYLSearchBottomBarGeometry`); `safeBottom` is the screen's bottom safe area. Liquid Glass: the 64 high capsule stands
 * `max(safeBottom, 12)` over the bottom, 16 inside the sides, and the raised plus button may overlap the search bar.
 * Flat: `tabBarHeight` plus the safe area. No `styleType` (a page without a tab bar): the safe area alone. On iOS the
 * covered height is that of UIKit's tab bar (49 plus the safe area) in both styles, and Liquid Glass stands 21 inside the
 * sides.
 */
export function cylBottomSearchBarRoom(
  styleType: string | undefined,
  safeBottom: number,
  tabBarHeight: number = Platform.OS === 'ios' ? 49 : 64
): CYLSearchBottomBarRoom {
  if (styleType === 'liquidGlass') {
    return Platform.OS === 'ios'
      ? { restingGap: 21, sideInset: 21, bottomInset: 49 + safeBottom }
      : {
          restingGap: 21,
          sideInset: 16,
          bottomInset: 64 + Math.max(safeBottom, 12),
        };
  }
  return {
    restingGap: 16,
    sideInset: 12,
    bottomInset:
      styleType === undefined ? safeBottom : tabBarHeight + safeBottom,
  };
}
