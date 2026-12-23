package com.cyl.search.bottombar

import android.view.View
import androidx.test.core.app.ApplicationProvider
import com.cyl.tabbar.CYLEnums
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/**
 * The default room above a CYLTabBarController in each tab bar style (docs/bottom-search-bar.md, "Room for the tab bar").
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CYLTabBarBottomBarGeometryTest {

    private fun room(style: CYLEnums.CYLTabBarStyleType?): Triple<Float, Float, Float> {
        val view = View(ApplicationProvider.getApplicationContext())
        // A 76 dp high tab bar.
        val geometry = CYLTabBarBottomBarGeometry({ style }, { (76 * view.resources.displayMetrics.density).toInt() })
        return Triple(geometry.bottomBarRestingGap(view), geometry.bottomBarSideInset(view), geometry.bottomBarCoveredHeight(view))
    }

    @Test
    fun liquidGlassLinesUpWithTheCapsuleAndStandsFurtherOff() =
        assertEquals(Triple(21f, 16f, 76f), room(CYLEnums.CYLTabBarStyleType.LiquidGlass))

    @Test
    fun theFlatBarAndNoControllerKeepTheCoreValues() {
        assertEquals(Triple(16f, 12f, 76f), room(CYLEnums.CYLTabBarStyleType.FlatDesign))
        assertEquals(Triple(16f, 12f, 0f), room(CYLEnums.CYLTabBarStyleType.Default))
        assertEquals(Triple(16f, 12f, 0f), room(null))
    }
}
