package com.cyl.search.bottombar

import android.app.Activity
import android.view.View
import android.widget.FrameLayout
import com.cyl.tabbar.CYLEnums
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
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
    private fun room(
        style: CYLEnums.CYLTabBarStyleType?,
        shown: Boolean = true,
        tabBarTop: Int = 124,
        arrange: (page: View, tabBar: View) -> Unit = { _, _ -> },
    ): Triple<Float, Float, Float> {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().visible().get()
        val window = FrameLayout(activity)
        val page = View(activity)
        val tabBar = View(activity)
        window.addView(page, FrameLayout.LayoutParams(100, 200))
        window.addView(tabBar, FrameLayout.LayoutParams(100, 76))
        activity.setContentView(window)
        page.layout(0, 0, 100, 200)
        tabBar.layout(0, tabBarTop, 100, tabBarTop + 76)
        arrange(page, tabBar)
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
    fun aClassicBarUnderThePageCoversNothing() =
        assertEquals(Triple(16f, 12f, 0f), room(CYLEnums.CYLTabBarStyleType.Default, tabBarTop = 200))

    @Test
    fun aSlidingTabBarCoversLess() =
        assertEquals(36f, room(CYLEnums.CYLTabBarStyleType.LiquidGlass) { _, tabBar -> tabBar.translationY = 40f }.third)

    @Test
    fun aPageThatScalesAndSlidesDoesNotMoveTheCover() = assertEquals(
        76f,
        room(CYLEnums.CYLTabBarStyleType.LiquidGlass) { page, _ ->
            page.translationY = 300f
            page.scaleY = 0.9f
        }.third,
    )

    @Test
    fun aPageNotLaidOutYetKeepsAFloatingBarsHeightFree() =
        assertEquals(76f, room(CYLEnums.CYLTabBarStyleType.LiquidGlass) { page, _ -> page.layout(0, 0, 0, 0) }.third)

    @Test
    fun aPageLeavingThroughTheOverlayKeepsTheCoverMeasuredLast() {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().visible().get()
        val window = FrameLayout(activity)
        val page = View(activity)
        val tabBar = View(activity)
        window.addView(page, FrameLayout.LayoutParams(100, 200))
        window.addView(tabBar, FrameLayout.LayoutParams(100, 76))
        activity.setContentView(window)
        page.layout(0, 0, 100, 200)
        tabBar.layout(0, 124, 100, 200)
        val geometry = CYLTabBarBottomBarGeometry({ CYLEnums.CYLTabBarStyleType.LiquidGlass }, { tabBar })
        val covered = geometry.bottomBarCoveredHeight(page)
        // As androidx.transition does with a leaving page: its parents no longer reach the window.
        window.removeView(page)
        window.overlay.add(page)
        assertEquals(covered, geometry.bottomBarCoveredHeight(page), 0f)
    }

    @Test
    fun aPageNotLaidOutYetCountsTheTabBarsSlide() = assertEquals(
        36f,
        room(CYLEnums.CYLTabBarStyleType.LiquidGlass) { page, tabBar ->
            page.layout(0, 0, 0, 0)
            tabBar.translationY = 40f
        }.third,
    )

    @Test
    fun aTabBarNotLaidOutYetLeavesTheCoverToTheInsets() {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().visible().get()
        val tabBar = View(activity)
        val geometry = CYLTabBarBottomBarGeometry({ CYLEnums.CYLTabBarStyleType.LiquidGlass }, { tabBar })
        assertFalse(geometry.bottomBarCoveredHeightIsExact(tabBar))
        tabBar.visibility = View.GONE
        assertTrue(geometry.bottomBarCoveredHeightIsExact(tabBar))
    }

    @Test
    fun withoutAControllerTheCoreValuesStayAndTheInsetsDecide() {
        val view = View(Robolectric.buildActivity(Activity::class.java).setup().get())
        val geometry = CYLTabBarBottomBarGeometry(null)
        assertEquals(
            Triple(16f, 12f, 0f),
            Triple(geometry.bottomBarRestingGap(view), geometry.bottomBarSideInset(view), geometry.bottomBarCoveredHeight(view)),
        )
        assertFalse(geometry.bottomBarCoveredHeightIsExact(view))
    }

    @Test
    fun aHiddenTabBarLeavesNoRoomAndNoGlassMargins() =
        assertEquals(Triple(16f, 12f, 0f), room(CYLEnums.CYLTabBarStyleType.LiquidGlass, shown = false))
}
