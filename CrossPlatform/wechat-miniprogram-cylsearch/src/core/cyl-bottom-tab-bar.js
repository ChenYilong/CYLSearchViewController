// The room a BottomSearchBar keeps above CYLTabBarController's tab bar (docs/bottom-search-bar.md, "Room for the tab
// bar"; iOS CYLTabBarController as CYLSearchBottomBarGeometry). Optional: the cyl-search-bar component does not need the
// tab bar; a page with one passes these values as the component's properties.

/**
 * The bottomInset, bottomRestingGap and bottomSideInset of a cyl-search-bar above a tab bar of `styleType`, on a page
 * that runs behind it; `safeBottom` is the screen's bottom safe area (px).
 */
function cylBottomSearchBarRoom(styleType, safeBottom, tabBarHeight = 48) {
  // The Liquid Glass capsule is 62px high, max(8, safe - 13) over the bottom and 21px inside the sides.
  if (styleType === 'liquidGlass') {
    return { bottomInset: Math.max(8, safeBottom - 13) + 62, bottomRestingGap: 21, bottomSideInset: 21 };
  }
  // The flat bar; without a tab bar (no style) the safe area alone.
  return { bottomInset: styleType ? tabBarHeight + safeBottom : safeBottom, bottomRestingGap: 16, bottomSideInset: 12 };
}

module.exports = { cylBottomSearchBarRoom };
