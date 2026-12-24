package com.cyl.search

import android.view.View

/**
 * The room a BottomSearchBar keeps for what floats at the bottom of its page (iOS `CYLSearchBottomBarGeometry`), in dp.
 * Pass one to `installAtBottom` for a floating tab bar of another shape, such as CYLTabBarController's Liquid Glass capsule.
 */
interface CYLSearchBottomBarGeometry {
    /** The gap above whatever covers the bottom of the page; 16 by default. */
    fun bottomBarRestingGap(view: View): Float = CYLSearchBottomBar.RESTING_GAP

    /** The distance from the page's sides; 12 by default. */
    fun bottomBarSideInset(view: View): Float = CYLSearchBottomBar.SIDE_MARGIN

    /** How much of the bottom of the page is covered, when the window insets do not say; 0 by default. */
    fun bottomBarCoveredHeight(view: View): Float = 0f

    /**
     * True when `bottomBarCoveredHeight` measures the cover itself, so that it replaces the bottom inset the page got instead
     * of only raising it: a hidden tab bar then leaves no room behind. False by default.
     */
    fun bottomBarCoveredHeightIsExact(view: View): Boolean = false
}
