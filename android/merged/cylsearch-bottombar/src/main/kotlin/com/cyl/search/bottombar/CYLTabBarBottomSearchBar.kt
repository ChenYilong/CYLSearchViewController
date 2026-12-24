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

    // Also before the bar has a height: a page set up at app start takes the glass margins at once.
    private val glass: Boolean
        get() = style() == CYLEnums.CYLTabBarStyleType.LiquidGlass && tabBar()?.isShown == true

    /** What was measured last: kept while a page leaves the window with a transition. */
    private var covered = 0f

    override fun bottomBarRestingGap(view: View): Float = if (glass) 21f else 16f

    override fun bottomBarSideInset(view: View): Float = if (glass) 16f else 12f

    // Measured from the layout, not the bar's height: a floating bar covers the bottom of the page, one that slides away or that the keyboard
    // covers does not. The page's insets cannot say: below API 35 they may never arrive, and they outlast a hidden bar.
    override fun bottomBarCoveredHeight(view: View): Float {
        val bar = shownTabBar
        val density = view.resources.displayMetrics.density
        covered = when {
            bar == null -> 0f
            // A page not laid out yet: what a floating bar is going to cover, so its first frame is not behind it.
            view.height == 0 -> if (floating) (bar.height - bar.translationY).coerceAtLeast(0f) / density else 0f
            else -> {
                // Layout positions: a page that scales or slides while it opens does not move the search bar. The tab
                // bar's own slide counts.
                val root = view.rootView
                val page = layoutTop(view, root) ?: return covered
                val top = layoutTop(bar, root) ?: return covered
                (page + view.height - top - bar.translationY).coerceAtLeast(0f) / density
            }
        }
        return covered
    }

    // The view's top below `root`'s, by the parents; null when they do not end at `root`: a page leaving with a transition
    // is drawn from an overlay, where `ViewGroup.offsetDescendantRectToMyCoords` would throw.
    private fun layoutTop(of: View, root: View): Int? {
        var top = 0
        var at = of
        while (at !== root) {
            top += at.top
            val parent = at.parent as? View ?: return null
            top -= parent.scrollY
            at = parent
        }
        return top
    }

    // A tab bar that is shown but not laid out yet says nothing: the inset the page got counts until it is.
    override fun bottomBarCoveredHeightIsExact(view: View): Boolean {
        val bar = tabBar() ?: return false
        return bar.height > 0 || bar.visibility != View.VISIBLE
    }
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
