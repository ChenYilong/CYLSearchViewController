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
 * and the raised plus button may overlap the bar; the flat bar keeps 16 / 12. The tab bar's height comes with the page's insets.
 */
class CYLTabBarBottomBarGeometry internal constructor(
    private val style: () -> CYLEnums.CYLTabBarStyleType?,
) : CYLSearchBottomBarGeometry {

    constructor(controller: CYLTabBarController?) : this({ controller?.tabBarStyleType })

    private val glass: Boolean
        get() = style() == CYLEnums.CYLTabBarStyleType.LiquidGlass

    override fun bottomBarRestingGap(view: View): Float = if (glass) 21f else 16f

    override fun bottomBarSideInset(view: View): Float = if (glass) 16f else 12f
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
