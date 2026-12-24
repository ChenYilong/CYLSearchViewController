package com.cyl.search.bottombar

import android.app.Activity
import android.view.View
import android.widget.FrameLayout
import com.cyl.tabbar.CYLEnums
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/**
 * The default room above a CYLTabBarController in each tab bar style (docs/bottom-search-bar.md, "Room for the tab bar").
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CYLTabBarBottomBarGeometryTest {

    // A 200 px high page whose last 76 px lie under the tab bar.
    private fun room(style: CYLEnums.CYLTabBarStyleType?, shown: Boolean = true): Triple<Float, Float, Float> {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().visible().get()
        val window = FrameLayout(activity)
        val page = View(activity)
        val tabBar = View(activity)
        window.addView(page, FrameLayout.LayoutParams(100, 200))
        window.addView(tabBar, FrameLayout.LayoutParams(100, 76))
        activity.setContentView(window)
        page.layout(0, 0, 100, 200)
        tabBar.layout(0, 124, 100, 200)
        if (!shown) tabBar.visibility = View.GONE
        val geometry = CYLTabBarBottomBarGeometry({ style }, { tabBar })
        val covered = geometry.bottomBarCoveredHeight(page) * activity.resources.displayMetrics.density
        return Triple(geometry.bottomBarRestingGap(page), geometry.bottomBarSideInset(page), covered)
    }

    @Test
    fun liquidGlassLinesUpWithTheCapsuleAndStandsFurtherOff() =
        assertEquals(Triple(21f, 16f, 76f), room(CYLEnums.CYLTabBarStyleType.LiquidGlass))

    @Test
    fun theFlatBarKeepsTheCoreValues() =
        assertEquals(Triple(16f, 12f, 76f), room(CYLEnums.CYLTabBarStyleType.FlatDesign))

    @Test
    fun aHiddenTabBarLeavesNoRoomAndNoGlassMargins() =
        assertEquals(Triple(16f, 12f, 0f), room(CYLEnums.CYLTabBarStyleType.LiquidGlass, shown = false))
}
