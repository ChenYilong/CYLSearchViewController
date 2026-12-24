@file:OptIn(CYLBottomSearchBarComponentApi::class)

package com.cyl.search.bottombar

import android.os.Bundle
import android.os.Looper
import android.view.LayoutInflater
import android.view.View
import android.view.View.MeasureSpec
import android.view.ViewGroup
import android.widget.FrameLayout
import androidx.fragment.app.Fragment
import androidx.fragment.app.FragmentActivity
import com.cyl.search.CYLBottomSearchBarComponentApi
import com.cyl.tabbar.CYLConstants
import com.cyl.tabbar.CYLEnums
import com.cyl.tabbar.CYLTabBarController
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

/**
 * The bar on a page of a real CYLTabBarController in Liquid Glass: above the capsule, and down again when the app hides it.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CYLTabBarBottomSearchBarTest {

    class Page : Fragment() {
        override fun onCreateView(inflater: LayoutInflater, container: ViewGroup?, savedInstanceState: Bundle?): View =
            FrameLayout(requireContext())
    }

    @Test
    fun theBarStandsAboveTheCapsuleUntilTheTabBarHides() {
        val activity = Robolectric.buildActivity(FragmentActivity::class.java).also {
            it.get().setTheme(androidx.appcompat.R.style.Theme_AppCompat_Light_NoActionBar)
        }.setup().visible().get()
        val page = Page()
        val attributes = listOf(mapOf<String, Any?>(CYLConstants.CYLTabBarItemTitle to "Home", CYLConstants.CYLTabBarItemIdentifier to "home"))
        val controller = CYLTabBarController(activity, listOf(page), attributes, CYLEnums.CYLTabBarStyleType.LiquidGlass, null)
        activity.setContentView(controller.view)
        fun settle() = repeat(3) {
            shadowOf(Looper.getMainLooper()).idle()
            controller.view.measure(
                MeasureSpec.makeMeasureSpec(1080, MeasureSpec.EXACTLY),
                MeasureSpec.makeMeasureSpec(2400, MeasureSpec.EXACTLY),
            )
            controller.view.layout(0, 0, 1080, 2400)
            controller.view.viewTreeObserver.dispatchOnPreDraw()
        }
        settle()
        val host = page.requireView() as FrameLayout
        val bar = CYLTabBarBottomSearchBar.create(activity, "Search")
        CYLTabBarBottomSearchBar.install(bar, controller, host)
        settle()
        fun top(view: View) = IntArray(2).also { view.getLocationInWindow(it) }[1]
        fun px(value: Float) = (value * activity.resources.displayMetrics.density + 0.5f).toInt()
        fun margin() = (bar.layoutParams as FrameLayout.LayoutParams).bottomMargin
        val covered = top(host) + host.height - top(controller.tabBar)
        assertTrue("the capsule floats over the page", covered > 0)
        assertEquals(covered + px(21f), margin())
        assertEquals(16, bar.contentInsets.left)

        controller.tabBarHidden = true
        settle()
        assertEquals(px(16f), margin())
        assertEquals(12, bar.contentInsets.left)
    }
}
