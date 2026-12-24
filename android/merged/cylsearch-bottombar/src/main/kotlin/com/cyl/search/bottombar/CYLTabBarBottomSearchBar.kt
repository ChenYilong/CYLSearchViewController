@file:OptIn(CYLBottomSearchBarComponentApi::class)

package com.cyl.search.bottombar

import android.content.Context
import android.graphics.Rect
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
 * and the raised plus button may overlap the bar; the flat bar, and a hidden one, keep 16 / 12. Covered height is what the
 * shown tab bar overlaps the page: nothing for a hidden bar, one behind the keyboard or the classic bar under the pages.
 */
class CYLTabBarBottomBarGeometry internal constructor(
    private val style: () -> CYLEnums.CYLTabBarStyleType?,
    private val tabBar: () -> View?,
) : CYLSearchBottomBarGeometry {

    constructor(controller: CYLTabBarController?) : this({ controller?.tabBarStyleType }, { controller?.tabBar })

    private val shownTabBar: View?
        get() = tabBar()?.takeIf { it.isShown && it.height > 0 }

    private val floating: Boolean
        get() = style() == CYLEnums.CYLTabBarStyleType.LiquidGlass || style() == CYLEnums.CYLTabBarStyleType.FlatDesign

    private val glass: Boolean
        get() = style() == CYLEnums.CYLTabBarStyleType.LiquidGlass && shownTabBar != null

    override fun bottomBarRestingGap(view: View): Float = if (glass) 21f else 16f

    override fun bottomBarSideInset(view: View): Float = if (glass) 16f else 12f

    // Measured from the layout, not the bar's height: a floating bar covers the bottom of the page, one that slides away or that the keyboard
    // covers does not. The page's insets cannot say: below API 35 they may never arrive, and they outlast a hidden bar.
    override fun bottomBarCoveredHeight(view: View): Float {
        val bar = shownTabBar ?: return 0f
        val density = view.resources.displayMetrics.density
        // A page not laid out yet: the height a floating bar is going to cover, so its first frame is not behind it.
        if (view.height == 0) return if (floating) bar.height / density else 0f
        val root = view.rootView as? ViewGroup ?: return 0f
        if (bar.rootView !== root) return 0f
        // Layout positions: a page that scales or slides while it opens does not move the search bar. The tab bar's own
        // slide counts.
        fun top(of: View) = Rect(0, 0, of.width, of.height).also { root.offsetDescendantRectToMyCoords(of, it) }.top
        val pageBottom = top(view) + view.height
        return (pageBottom - top(bar) - bar.translationY).coerceAtLeast(0f) / density
    }

    override fun bottomBarCoveredHeightIsExact(view: View): Boolean = tabBar() != null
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
