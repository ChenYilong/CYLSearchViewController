@file:OptIn(CYLBottomSearchBarComponentApi::class)

package com.cyl.search.bottombar

import android.content.Context
import android.view.View
import android.view.ViewGroup
import android.widget.FrameLayout
import com.cyl.search.CYLBottomSearchBarComponentApi
import com.cyl.search.CYLSearchBarView
import com.cyl.search.CYLSearchBottomBarGeometry
import com.cyl.tabbar.CYLEnums
import com.cyl.tabbar.CYLTabBarController

/**
 * The room a BottomSearchBar keeps above a CYLTabBarController (iOS `CYLTabBarController` as `CYLSearchBottomBarGeometry`):
 * the Liquid Glass capsule floats 16 dp inside the screen, so the bar takes the same side margin and a 21 dp gap above it,
 * and the raised plus button may overlap the bar; the flat bar keeps 16 / 12. A floating bar's height is covered height; the
 * classic bar is under the pages.
 */
class CYLTabBarBottomBarGeometry internal constructor(
    private val style: () -> CYLEnums.CYLTabBarStyleType?,
    private val barHeightPx: () -> Int,
) : CYLSearchBottomBarGeometry {

    constructor(controller: CYLTabBarController?) : this(
        { controller?.tabBarStyleType },
        { controller?.tabBar?.takeIf { it.isShown }?.height ?: 0 },
    )

    private val glass: Boolean
        get() = style() == CYLEnums.CYLTabBarStyleType.LiquidGlass

    override fun bottomBarRestingGap(view: View): Float = if (glass) 21f else 16f

    override fun bottomBarSideInset(view: View): Float = if (glass) 16f else 12f

    // A floating bar covers the bottom of the page. Its height also comes with the page's insets, but not below API 35 in a
    // window that is not edge to edge: the decor consumes the system bars there, and a page added later gets nothing.
    override fun bottomBarCoveredHeight(view: View): Float =
        if (glass || style() == CYLEnums.CYLTabBarStyleType.FlatDesign) barHeightPx() / view.resources.displayMetrics.density else 0f
}

/**
 * The BottomSearchBar on a page of a CYLTabBarController (iOS `bottomSearchBar(placeholder:)`, `installAtBottom(of:scrollView:)`).
 */
object CYLTabBarBottomSearchBar {

    /**
     * A search bar of the BottomSearchBar style; place it with `install` (iOS `bottomSearchBar(placeholder:)`).
     */
    @JvmStatic
    fun create(context: Context, placeholder: String?): CYLSearchBarView = CYLSearchBarView.bottomSearchBar(context, placeholder)

    /**
     * Puts `bar` at the bottom of `container` with the room `controller`'s tab bar needs; `geometry` replaces that room
     * (iOS `installAtBottom(of:scrollView:)`).
     */
    @JvmStatic
    @JvmOverloads
    fun install(
        bar: CYLSearchBarView,
        controller: CYLTabBarController?,
        container: FrameLayout,
        scrollView: ViewGroup? = null,
        geometry: CYLSearchBottomBarGeometry? = null,
    ) {
        bar.installAtBottom(container, scrollView, geometry ?: CYLTabBarBottomBarGeometry(controller))
    }
}
