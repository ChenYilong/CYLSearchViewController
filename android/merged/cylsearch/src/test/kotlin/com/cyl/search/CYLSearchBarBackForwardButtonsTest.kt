package com.cyl.search

import android.app.Activity
import android.graphics.drawable.GradientDrawable
import android.view.View
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/**
 * The URL style's back and forward buttons (`showsBackForwardButtons`, `canGoBack`, `canGoForward`,
 * `backForwardButtonStyle`): hidden by default, own delegate callbacks, enabled state, and the Flat / LiquidGlass switch.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CYLSearchBarBackForwardButtonsTest {

    private val activity: Activity = Robolectric.buildActivity(Activity::class.java).setup().get().also {
        it.setTheme(androidx.appcompat.R.style.Theme_AppCompat_Light)
    }

    private class Recorder : CYLSearchBarViewDelegate {
        var back = 0
        var forward = 0
        override fun searchBarViewBackButtonClicked(searchBarView: CYLSearchBarView) { back++ }
        override fun searchBarViewForwardButtonClicked(searchBarView: CYLSearchBarView) { forward++ }
    }

    @Test
    fun hiddenByDefault() {
        val bar = CYLSearchBarView(activity)
        assertFalse(bar.showsBackForwardButtons)
        assertEquals(View.GONE, bar.backButton.visibility)
        assertEquals(View.GONE, bar.forwardButton.visibility)
        assertEquals(CYLSearchBarBackForwardButtonStyle.Flat, bar.backForwardButtonStyle)
    }

    @Test
    @Config(sdk = [34], qualifiers = "ja")
    fun screenReaderTextsComeFromTheStringTable() {
        val bar = CYLSearchBarView(activity)
        assertEquals("戻る", bar.backButton.contentDescription)
        assertEquals("進む", bar.forwardButton.contentDescription)
    }

    @Test
    fun showingTheButtonsAndTheirCallbacks() {
        val bar = CYLSearchBarView(activity)
        val recorder = Recorder()
        bar.delegate = recorder
        bar.showsBackForwardButtons = true
        assertEquals(View.VISIBLE, bar.backButton.visibility)
        assertEquals(View.VISIBLE, bar.forwardButton.visibility)
        bar.backButton.performClick()
        bar.forwardButton.performClick()
        bar.forwardButton.performClick()
        assertEquals(1, recorder.back)
        assertEquals(2, recorder.forward)
    }

    @Test
    fun disabledButtonsIgnoreTaps() {
        val bar = CYLSearchBarView(activity)
        val recorder = Recorder()
        bar.delegate = recorder
        bar.showsBackForwardButtons = true
        bar.canGoBack = false
        bar.canGoForward = false
        assertFalse(bar.backButton.isEnabled)
        assertFalse(bar.forwardButton.isEnabled)
        assertTrue(bar.backButton.alpha < 1f)
        bar.backButton.performClick()
        bar.forwardButton.performClick()
        assertEquals(0, recorder.back)
        assertEquals(0, recorder.forward)
        bar.canGoBack = true
        assertTrue(bar.backButton.isEnabled)
        assertEquals(1f, bar.backButton.alpha, 0f)
        bar.backButton.performClick()
        assertEquals(1, recorder.back)
    }

    @Test
    fun flatAndLiquidGlassLooksSwitch() {
        val bar = CYLSearchBarView(activity)
        bar.showsBackForwardButtons = true
        val flat = (bar.backButton.background as GradientDrawable).color!!.defaultColor
        assertEquals(0xFF, android.graphics.Color.alpha(flat))
        bar.backForwardButtonStyle = CYLSearchBarBackForwardButtonStyle.LiquidGlass
        val glass = (bar.backButton.background as GradientDrawable).color!!.defaultColor
        assertTrue(android.graphics.Color.alpha(glass) < 0xFF)
        assertEquals(glass, (bar.forwardButton.background as GradientDrawable).color!!.defaultColor)
        bar.backForwardButtonStyle = CYLSearchBarBackForwardButtonStyle.Flat
        assertEquals(flat, (bar.backButton.background as GradientDrawable).color!!.defaultColor)
    }
}
