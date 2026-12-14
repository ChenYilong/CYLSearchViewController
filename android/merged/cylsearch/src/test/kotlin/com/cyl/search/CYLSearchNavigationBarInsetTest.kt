package com.cyl.search

import android.app.Activity
import android.view.View
import androidx.core.graphics.Insets
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.shadows.ShadowLooper

/**
 * A `CYLSearchNavigationBar` at the top of an edge-to-edge window keeps its content below the status bar by itself (the host does
 * nothing); a bar lower in the window adds nothing.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CYLSearchNavigationBarInsetTest {

    private val activity: Activity = Robolectric.buildActivity(Activity::class.java).setup().get().also {
        it.setTheme(androidx.appcompat.R.style.Theme_AppCompat_Light)
    }

    private fun statusBar(height: Int) = WindowInsetsCompat.Builder()
        .setInsets(WindowInsetsCompat.Type.statusBars(), Insets.of(0, height, 0, 0)).build()

    @Test
    fun theStatusBarCoversTheTopOfABarAtTheTopOfTheWindowOnly() {
        assertEquals(63, CYLSearchNavigationBar.topPaddingFor(63, 0))
        assertEquals(13, CYLSearchNavigationBar.topPaddingFor(63, 50))
        assertEquals(0, CYLSearchNavigationBar.topPaddingFor(63, 63))
        assertEquals(0, CYLSearchNavigationBar.topPaddingFor(0, 0))
    }

    @Test
    fun aBarAtTheTopOfTheWindowPadsItsContentByTheStatusBar() {
        val bar = CYLSearchNavigationBar(activity)
        (activity.window.decorView as android.view.ViewGroup).addView(bar) // the window's top, where an edge-to-edge activity's toolbar is
        bar.measure(View.MeasureSpec.makeMeasureSpec(1080, View.MeasureSpec.EXACTLY), View.MeasureSpec.makeMeasureSpec(0, View.MeasureSpec.UNSPECIFIED))
        bar.layout(0, 0, 1080, bar.measuredHeight)

        ViewCompat.dispatchApplyWindowInsets(bar, statusBar(63))
        ShadowLooper.idleMainLooper()

        assertEquals(63, bar.paddingTop)

        ViewCompat.dispatchApplyWindowInsets(bar, statusBar(0))
        ShadowLooper.idleMainLooper()

        assertEquals(0, bar.paddingTop)
    }

    @Test
    fun aBarThatHoldsTheSearchBarKeepsThePaddingToo() {
        val bar = CYLSearchNavigationBar(activity)
        (activity.window.decorView as android.view.ViewGroup).addView(bar)
        CYLSearchBarView(activity).embedInToolbar(bar)
        bar.measure(View.MeasureSpec.makeMeasureSpec(1080, View.MeasureSpec.EXACTLY), View.MeasureSpec.makeMeasureSpec(0, View.MeasureSpec.UNSPECIFIED))
        bar.layout(0, 0, 1080, bar.measuredHeight)

        ViewCompat.dispatchApplyWindowInsets(bar, statusBar(63))
        ShadowLooper.idleMainLooper()

        assertEquals(63, bar.paddingTop)
    }
}
