package com.cyl.search.example

import android.graphics.Color
import androidx.test.core.app.ApplicationProvider
import com.cyl.classifymenu.CYLTagBackgroundStyle
import com.cyl.search.CYLSearchTagListStyle
import com.cyl.search.example.contacttags.CYLContactTagsStyle
import com.cyl.tabbar.CYLEnums
import org.junit.After
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

/** "Liquid Glass first" (docs/instructions/example-demos.md): the default look, the one switch, the gradient. */
@RunWith(RobolectricTestRunner::class)
class CYLDemoAppearanceTest {

    private val context: android.content.Context = ApplicationProvider.getApplicationContext<android.app.Application>()
    private var coreStyle = CYLSearchTagListStyle.tagBackgroundStyle

    @Before
    fun keepTheCoreStyle() {
        coreStyle = CYLSearchTagListStyle.tagBackgroundStyle
        context.getSharedPreferences("CYLDemoAppearance", 0).edit().clear().commit()
    }

    @After
    fun restore() {
        CYLDemoAppearance.setFlat(context, false)
        CYLSearchTagListStyle.tagBackgroundStyle = coreStyle
    }

    @Test
    fun theUntouchedSwitchIsLiquidGlassAndTheSwitchMakesEverythingFlat() {
        CYLDemoAppearance.load(context)
        assertLook(glass = true)
        CYLDemoAppearance.setFlat(context, true)
        assertLook(glass = false)
        // The choice is kept: reading it again changes nothing.
        CYLDemoAppearance.load(context)
        assertLook(glass = false)
        CYLDemoAppearance.setFlat(context, false)
        assertLook(glass = true)
    }

    private fun assertLook(glass: Boolean) {
        val tags = if (glass) CYLTagBackgroundStyle.CYLTagBackgroundStyleLiquidGlass else CYLTagBackgroundStyle.CYLTagBackgroundStyleFlat
        assertEquals(if (glass) CYLEnums.CYLTabBarStyleType.LiquidGlass else CYLEnums.CYLTabBarStyleType.FlatDesign, CYLDemoAppearance.tabBarStyle)
        assertEquals(tags, CYLSearchTagListStyle.tagBackgroundStyle)
        assertEquals(tags, CYLContactTagsStyle.tagStyle().backgroundStyle)
    }

    @Test
    fun theGradientUsesTheTwoColors() {
        assertArrayEquals(intArrayOf(Color.rgb(0x00, 0x03, 0x3F), Color.rgb(0, 91, 107)), CYLDemoAppearance.gradientColors(night = true))
        assertArrayEquals(intArrayOf(Color.rgb(166, 255, 232), Color.rgb(184, 184, 201)), CYLDemoAppearance.gradientColors(night = false))
    }
}
