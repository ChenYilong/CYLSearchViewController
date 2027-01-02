@file:OptIn(CYLBottomSearchBarComponentApi::class)

package com.cyl.search

import android.app.Activity
import android.graphics.drawable.ColorDrawable
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.LayerDrawable
import android.view.MotionEvent
import android.view.View
import android.view.View.MeasureSpec
import android.view.ViewGroup
import android.view.WindowInsets
import android.view.WindowInsetsAnimation
import android.widget.FrameLayout
import android.widget.ScrollView
import androidx.core.graphics.Insets
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.shadows.ShadowLooper

/**
 * The BottomSearchBar style (docs/bottom-search-bar.md, iOS `CYLSearchBottomBarTests`).
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CYLSearchBottomBarTest {

    private val activity: Activity = Robolectric.buildActivity(Activity::class.java).setup().get().also {
        it.setTheme(androidx.appcompat.R.style.Theme_AppCompat_Light)
    }

    private fun bar() = CYLSearchBarView.bottomSearchBar(activity, "Search").also {
        it.navigationImage = ColorDrawable(0)
    }

    private fun page(): Pair<FrameLayout, ScrollView> {
        val page = FrameLayout(activity)
        val list = ScrollView(activity)
        list.setPadding(0, 0, 0, 5)
        page.addView(list, FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.MATCH_PARENT))
        activity.setContentView(page)
        return page to list
    }

    private fun layOut(view: View) {
        view.measure(MeasureSpec.makeMeasureSpec(1080, MeasureSpec.EXACTLY), MeasureSpec.makeMeasureSpec(2000, MeasureSpec.EXACTLY))
        view.layout(0, 0, 1080, 2000)
    }

    private fun margin(keyboardVisible: Boolean, keyboard: Int, systemBars: Int, below: Int, hostPadding: Int = 0) =
        CYLSearchBottomBar.bottomMargin(CYLSearchBottomBar.Cover(keyboardVisible, keyboard, systemBars, below, hostPadding), 16, 8)

    @Test
    fun theStyleTurnsOffTheSearchButtonAndTheNavigationEmbed() {
        val bar = bar()
        assertTrue(bar.isBottomSearchBar)
        assertFalse(bar.showsSearchButton)
        assertFalse(bar.embedsInNavigationBar)
        assertEquals(44f, bar.fieldHeight, 0f)
        assertEquals(CYLSearchBarCancelButtonStyle.Icon, bar.cancelButtonStyle)
    }

    @Test
    fun aBarThatWasInAToolbarKeepsTheTwelveDpSides() {
        val bar = CYLSearchBarView(activity)
        bar.embedInToolbar(androidx.appcompat.widget.Toolbar(activity))
        bar.applyBottomSearchBarStyle()
        bar.navigationImage = ColorDrawable(0)
        (bar.parent as ViewGroup).removeView(bar)
        assertFalse(bar.embedsInToolbar)
        layOut(bar)
        val plain = bar()
        layOut(plain)
        assertEquals(left(plain.textField, plain), left(bar.textField, bar))
    }

    @Test
    fun aThemeChangedOnTheContextRecolorsTheBar() {
        val context = android.view.ContextThemeWrapper(activity, androidx.appcompat.R.style.Theme_AppCompat_Light_NoActionBar)
        val bar = CYLSearchBarView.bottomSearchBar(context, "Search")
        fun colors() = Triple(bar.fieldBackgroundColor, bar.textField.currentTextColor, bar.textField.currentHintTextColor)
        val light = colors()
        // As the Flutter plugin switches: a new theme, not one style laid over the other.
        fun switchTo(style: Int) {
            val theme = context.resources.newTheme()
            theme.setTo(activity.theme)
            theme.applyStyle(style, true)
            context.theme.setTo(theme)
            bar.dispatchConfigurationChanged(context.resources.configuration)
        }
        switchTo(androidx.appcompat.R.style.Theme_AppCompat_NoActionBar)
        val dark = colors()
        assertEquals(CYLSearchBottomBar.fillColor(true), dark.first)
        assertTrue(dark.second != light.second && dark.third != light.third)
        switchTo(androidx.appcompat.R.style.Theme_AppCompat_Light_NoActionBar)
        // One line each: the CI log names only the failing line.
        val again = colors()
        assertEquals("fill", light.first, again.first)
        assertEquals("text", light.second, again.second)
        assertEquals("hint", light.third, again.third)
    }

    private fun left(view: View, root: View): Int {
        var x = 0
        var at: View = view
        while (at !== root) {
            x += at.left
            at = at.parent as View
        }
        return x
    }

    @Test
    fun aPageSlidingOutToTheLeftKeepsItsSideMargins() {
        val (page, list) = page()
        val bar = bar()
        bar.installAtBottom(page, list)
        settle(page, bar)
        page.translationX = -300f
        bar.viewTreeObserver.dispatchOnPreDraw()
        assertEquals(12, bar.contentInsets.left)
    }

    @Test
    fun aPageOpenedLaterStandsOverTheSystemBarInItsFirstFrame() {
        val page = KeyboardPage(activity)
        page.bars = 120
        val window = FrameLayout(activity)
        activity.setContentView(window)
        layOut(activity.window.decorView)
        val match = FrameLayout.LayoutParams.MATCH_PARENT
        window.addView(page, FrameLayout.LayoutParams(match, match))
        val bar = bar()
        bar.installAtBottom(page, null)
        val insets = WindowInsetsCompat.Builder().setInsets(WindowInsetsCompat.Type.systemBars(), Insets.of(0, 0, 0, 120)).build()
        ViewCompat.dispatchApplyWindowInsets(page, insets)
        assertEquals(120 + px(16f), bottomMarginOf(bar))
    }

    /** A page that ends 48 px above the window's bottom and reports the window's insets the test gives it. */
    private class KeyboardPage(context: android.content.Context) : FrameLayout(context) {
        var ime = 0
        var bars = 0

        override fun getRootWindowInsets(): WindowInsets = WindowInsets.Builder()
            .setInsets(WindowInsets.Type.systemBars(), android.graphics.Insets.of(0, 0, 0, bars))
            .setInsets(WindowInsets.Type.ime(), android.graphics.Insets.of(0, 0, 0, ime))
            .setVisible(WindowInsets.Type.ime(), ime > 0)
            .build()
    }

    @Test
    fun aSettledKeyboardAndATabBarThatRoseWithTheWindow() {
        val window = FrameLayout(activity)
        val page = KeyboardPage(activity)
        val match = FrameLayout.LayoutParams.MATCH_PARENT
        window.addView(page, FrameLayout.LayoutParams(match, match).apply { bottomMargin = 48 })
        activity.setContentView(window)
        var covered = 0f
        val bar = bar()
        bar.installAtBottom(page, null, object : CYLSearchBottomBarGeometry {
            override fun bottomBarCoveredHeight(view: View) = covered
            override fun bottomBarCoveredHeightIsExact(view: View) = true
        })
        fun margin(): Int {
            repeat(2) {
                layOut(activity.window.decorView)
                bar.viewTreeObserver.dispatchOnPreDraw()
            }
            return bottomMarginOf(bar)
        }
        // A keyboard over the page: what reaches above the page's end, and 8 dp.
        page.ime = 748
        assertEquals(700 + px(8f), margin())
        // A window already resized for the keyboard: on the tab bar that rose with it, or on the page's end without one.
        page.ime = 40
        covered = 200f
        assertEquals(px(200f) + px(8f), margin())
        covered = 0f
        assertEquals(px(8f), margin())
    }

    @Test
    fun aKeyboardOpeningOverAResizedWindowUsesTheSettledRuleFromTheStart() {
        fun moving(keyboard: Int, below: Int) = CYLSearchBottomBar.bottomMargin(
            CYLSearchBottomBar.Cover(true, keyboard, 0, below, page = 76, keyboardAtEnd = 800), 16, 8, animating = true,
        )
        assertEquals(84, moving(keyboard = 800, below = 800))
        assertEquals(84, moving(keyboard = 0, below = 800))
        // A page that ends above a classic tab bar is not resized for the keyboard: it follows from its resting place.
        assertEquals(92, moving(keyboard = 0, below = 150))
    }

    @Test
    fun aLargeSystemTextMakesTheFieldTaller() {
        assertEquals(44f, CYLSearchBottomBar.fieldHeight(activity, 17f), 0f)
        assertTrue(CYLSearchBottomBar.fieldHeight(activity, 34f) > 44f)
    }

    @Test
    fun theDefaultBarIsUnchanged() {
        val bar = CYLSearchBarView(activity)
        assertFalse(bar.isBottomSearchBar)
        assertTrue(bar.showsSearchButton)
        assertTrue(bar.embedsInNavigationBar)
        assertNull(bar.bottomFadeColor)
    }

    @Test
    fun aQuerySwapsTheLeadingButtonForTheCloseButton() {
        val bar = bar()
        assertTrue(bar.showsLeadingView)
        assertFalse(bar.showsCancelButton)
        bar.text = "ab"
        assertFalse(bar.showsLeadingView)
        assertTrue(bar.showsCancelButton)
        bar.cancelButton.performClick()
        assertEquals("", bar.text)
        assertTrue(bar.showsLeadingView)
        assertFalse(bar.showsCancelButton)
    }

    @Test
    fun focusAloneIsSearching() {
        val (page, list) = page()
        val bar = bar()
        bar.installAtBottom(page, list)
        bar.textField.requestFocus()
        ShadowLooper.idleMainLooper()
        assertFalse(bar.showsLeadingView)
        assertTrue(bar.showsCancelButton)
        bar.hideKeyboard()
        assertTrue(bar.showsLeadingView)
        assertFalse(bar.showsCancelButton)
    }

    @Test
    fun theRestingGapCountsOnlyWhatStillCoversTheHost() {
        // A host above the tab bar: nothing covers it.
        assertEquals(16, margin(false, 0, 48, below = 200))
        // A host behind the system bar.
        assertEquals(64, margin(false, 0, 48, below = 0))
        // The host already pads for it.
        assertEquals(16, margin(false, 0, 48, below = 0, hostPadding = 48))
    }

    @Test
    fun theKeyboardGapIsMeasuredFromTheKeyboardTop() {
        assertEquals(808, margin(true, 800, 48, below = 0))
        // A host that ends above a tab bar: the bar rises only by what the keyboard covers.
        assertEquals(608, margin(true, 800, 48, below = 200))
        // A window resized for the keyboard: the host already ends at it.
        assertEquals(8, margin(true, 800, 48, below = 800))
    }

    @Test
    fun whileTheKeyboardMovesTheBarFollowsItAndNeverDropsBelowRest() {
        fun moving(visible: Boolean, keyboard: Int) =
            CYLSearchBottomBar.bottomMargin(CYLSearchBottomBar.Cover(visible, keyboard, 48, 0), 16, 8, animating = true)
        // Showing and hiding: the insets already report the end state, the height is in between.
        for (visible in listOf(true, false)) {
            assertEquals(408, moving(visible, 400))
            assertEquals(64, moving(visible, 20))
        }
    }

    @Test
    fun aTabBarCoversThePageFromThePagesBottom() {
        fun at(visible: Boolean, keyboard: Int, below: Int) = CYLSearchBottomBar.bottomMargin(
            CYLSearchBottomBar.Cover(visible, keyboard, 48, below, page = 76), 16, 8)
        // A page that ends above the navigation bar (not edge to edge), with a tab bar over its bottom.
        assertEquals(92, at(false, 0, below = 48))
        // A floating keyboard or a hardware keyboard's strip: the bar stays above the tab bar.
        assertEquals(92, at(true, 0, below = 0))
        assertEquals(92, at(true, 40, below = 0))
        // A strip higher than the navigation bar and lower than the tab bar.
        assertEquals(92, at(true, 60, below = 0))
        assertEquals(808, at(true, 800, below = 0))
    }

    private fun settle(page: FrameLayout, bar: CYLSearchBarView) {
        repeat(2) {
            layOut(page)
            bar.viewTreeObserver.dispatchOnPreDraw()
        }
    }

    @Test
    fun aPageThatScalesAndSlidesKeepsTheBarsMarginAndTheListsPadding() {
        val (page, list) = page()
        val bar = bar()
        bar.installAtBottom(page, list, object : CYLSearchBottomBarGeometry {
            override fun bottomBarCoveredHeight(view: View) = 200f
        })
        settle(page, bar)
        val margin = bottomMarginOf(bar)
        val padding = list.paddingBottom
        page.scaleY = 0.9f
        page.translationY = 300f
        bar.viewTreeObserver.dispatchOnPreDraw()
        assertEquals(margin, bottomMarginOf(bar))
        assertEquals(padding, list.paddingBottom)
    }

    @Test
    fun aPageDrawnFromAnOverlayKeepsTheBarsMarginAndTheListsPadding() {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().visible().get()
        activity.setTheme(androidx.appcompat.R.style.Theme_AppCompat_Light)
        val window = FrameLayout(activity)
        val page = KeyboardPage(activity)
        val list = ScrollView(activity)
        val match = FrameLayout.LayoutParams.MATCH_PARENT
        page.addView(list, FrameLayout.LayoutParams(match, match))
        // The page ends above the window's bottom, so a wrong position would change what the keyboard covers.
        window.addView(page, FrameLayout.LayoutParams(match, match).apply { bottomMargin = 48 })
        activity.setContentView(window)
        page.ime = 748
        val bar = CYLSearchBarView.bottomSearchBar(activity, "Search")
        bar.installAtBottom(page, list)
        repeat(2) {
            layOut(activity.window.decorView)
            bar.viewTreeObserver.dispatchOnPreDraw()
        }
        val margin = bottomMarginOf(bar)
        val padding = list.paddingBottom
        // As androidx.transition does with a leaving page: its parents no longer reach the window.
        window.removeView(page)
        window.overlay.add(page)
        bar.viewTreeObserver.dispatchOnPreDraw()
        assertEquals(margin, bottomMarginOf(bar))
        assertEquals(padding, list.paddingBottom)
    }

    private fun bottomMarginOf(bar: View) = (bar.layoutParams as FrameLayout.LayoutParams).bottomMargin

    private fun px(value: Float) = (value * activity.resources.displayMetrics.density).let { (it + 0.5f).toInt() }

    @Test
    fun theBarRestsAboveATabBarThatOnlyTheDispatchedInsetsTellOf() {
        val (page, list) = page()
        val bar = bar()
        bar.installAtBottom(page, list)
        settle(page, bar)
        // CYLTabBarController hands its pages the tab bar's height as the systemBars bottom inset.
        val insets = WindowInsetsCompat.Builder().setInsets(WindowInsetsCompat.Type.systemBars(), Insets.of(0, 0, 0, 120)).build()
        ViewCompat.dispatchApplyWindowInsets(page, insets)
        settle(page, bar)
        assertEquals(120 + px(16f), bottomMarginOf(bar))
        // The fade, added before the bar, stops at the tab bar.
        assertEquals(120, bottomMarginOf(page.getChildAt(1)))
    }

    @Test
    fun aGeometryChangesTheSideInsetAndTheCoveredHeight() {
        val (page, list) = page()
        val bar = bar()
        bar.installAtBottom(page, list, object : CYLSearchBottomBarGeometry {
            override fun bottomBarSideInset(view: View) = 16f
            override fun bottomBarCoveredHeight(view: View) = 200f
        })
        settle(page, bar)
        assertEquals(px(200f) + px(16f), bottomMarginOf(bar))
        assertEquals(16, bar.contentInsets.left)
        assertEquals(16, bar.contentInsets.right)
    }

    @Test
    fun installInsetsTheListAndRemovalRestoresIt() {
        val (page, list) = page()
        val bar = bar()
        bar.installAtBottom(page, list)
        layOut(page)
        bar.viewTreeObserver.dispatchOnPreDraw()
        layOut(page)
        bar.viewTreeObserver.dispatchOnPreDraw()
        assertTrue(list.paddingBottom > 5)
        assertFalse(list.clipToPadding)
        assertEquals(3, page.childCount)
        page.removeView(bar)
        ShadowLooper.idleMainLooper()
        assertEquals(5, list.paddingBottom)
        assertTrue(list.clipToPadding)
        assertEquals(1, page.childCount)
    }

    @Test
    fun nilFadeColorIsKeptThroughAConfigurationChange() {
        val bar = bar()
        bar.bottomFadeColor = null
        bar.dispatchConfigurationChanged(activity.resources.configuration)
        assertNull(bar.bottomFadeColor)
    }

    @Test
    fun theStylesColorsFollowALightToDarkSwitch() {
        val bar = bar()
        assertEquals(CYLSearchBottomBar.fillColor(false), bar.fieldBackgroundColor)
        val night = android.content.res.Configuration(activity.resources.configuration).apply {
            uiMode = android.content.res.Configuration.UI_MODE_NIGHT_YES or android.content.res.Configuration.UI_MODE_TYPE_NORMAL
        }
        // The bar reads dark mode from the theme's background, which a real switch re-resolves.
        activity.theme.applyStyle(android.R.style.Theme_Material, true)
        bar.dispatchConfigurationChanged(night)
        assertEquals(CYLSearchBottomBar.fillColor(true), bar.fieldBackgroundColor)
        assertEquals(CYLSearchBottomBar.fillColor(true), bar.navigationBackgroundColor)
    }

    @Test
    fun theCloseButtonIsACircle() {
        val bar = bar()
        bar.text = "a"
        bar.measure(MeasureSpec.makeMeasureSpec(1080, MeasureSpec.EXACTLY), MeasureSpec.makeMeasureSpec(0, MeasureSpec.UNSPECIFIED))
        bar.layout(0, 0, bar.measuredWidth, bar.measuredHeight)
        assertTrue(bar.cancelButton.measuredWidth > 0)
        assertEquals(bar.cancelButton.measuredHeight, bar.cancelButton.measuredWidth)
    }

    private fun keyboardMovesTo(bar: View, height: Int) {
        val animation = WindowInsetsAnimation(WindowInsets.Type.ime(), null, 250L)
        bar.dispatchWindowInsetsAnimationPrepare(animation)
        val insets = WindowInsets.Builder().setInsets(WindowInsets.Type.ime(), android.graphics.Insets.of(0, 0, 0, height)).build()
        bar.dispatchWindowInsetsAnimationProgress(insets, mutableListOf(animation))
    }

    @Test
    fun theBarFollowsTheKeyboardsAnimation() {
        val (page, list) = page()
        val bar = bar()
        bar.installAtBottom(page, list)
        settle(page, bar)
        keyboardMovesTo(bar, 800)
        assertEquals(800 + px(8f), bottomMarginOf(bar))
        bar.dispatchWindowInsetsAnimationEnd(WindowInsetsAnimation(WindowInsets.Type.ime(), null, 250L))
        settle(page, bar)
        assertEquals(px(16f), bottomMarginOf(bar))
    }

    @Test
    fun aPageThatLeftDuringTheKeyboardsAnimationComesBackAtRest() {
        val (page, list) = page()
        val bar = bar()
        bar.installAtBottom(page, list)
        settle(page, bar)
        keyboardMovesTo(bar, 800)
        // The page leaves the window and returns; the animation's end never arrives.
        val content = page.parent as ViewGroup
        content.removeView(page)
        ShadowLooper.idleMainLooper()
        content.addView(page)
        settle(page, bar)
        assertEquals(px(16f), bottomMarginOf(bar))
    }

    @Test
    fun aMoveToAnotherPageKeepsTheNewInstall() {
        val (first, firstList) = page()
        val bar = bar()
        bar.installAtBottom(first, firstList)
        val second = FrameLayout(activity)
        val secondList = ScrollView(activity)
        second.addView(secondList)
        (first.parent as ViewGroup).addView(second)
        first.removeView(bar)
        bar.installAtBottom(second, secondList)
        ShadowLooper.idleMainLooper()
        settle(second, bar)
        assertEquals(3, second.childCount)
        assertTrue(secondList.paddingBottom > 0)
    }

    @Test
    fun aSideCutoutStaysOnItsSideInARightToLeftLayout() {
        val (page, list) = page()
        val bar = bar()
        bar.installAtBottom(page, list)
        val insets = WindowInsetsCompat.Builder().setInsets(WindowInsetsCompat.Type.displayCutout(), Insets.of(100, 0, 0, 0)).build()
        ViewCompat.dispatchApplyWindowInsets(page, insets)
        settle(page, bar)
        assertTrue(bar.contentInsets.left > bar.contentInsets.right)
        // Before the direction is set: an app without RTL support resolves every direction to left-to-right.
        activity.applicationInfo.flags = activity.applicationInfo.flags or android.content.pm.ApplicationInfo.FLAG_SUPPORTS_RTL
        page.layoutDirection = View.LAYOUT_DIRECTION_RTL
        layOut(page)
        assertEquals(View.LAYOUT_DIRECTION_RTL, page.layoutDirection)
        ViewCompat.dispatchApplyWindowInsets(page, insets)
        settle(page, bar)
        assertTrue(bar.contentInsets.right > bar.contentInsets.left)
    }

    @Test
    fun onlyTheOpaquePartOfTheFadeTakesTouches() {
        val fade = CYLBottomFadeView(activity, 36)
        fun tap(y: Float) = MotionEvent.obtain(0, 0, MotionEvent.ACTION_DOWN, 10f, y, 0).let { fade.onTouchEvent(it) }
        assertFalse(tap(50f))
        fade.color = android.graphics.Color.WHITE
        assertFalse(tap(10f))
        assertTrue(tap(50f))
    }

    @Test
    fun aButtonTheAppHidStaysHiddenAfterASearch() {
        val bar = bar()
        bar.setShowsLeadingView(false, false)
        bar.text = "ab"
        bar.text = ""
        assertFalse(bar.showsLeadingView)
    }

    @Test
    @Config(qualifiers = "night")
    fun aLightThemeKeepsALightCloseButtonInDarkMode() {
        val bar = bar()
        bar.text = "a"
        val circle = (bar.cancelButton.background as LayerDrawable).getDrawable(0) as GradientDrawable
        assertEquals(CYLSearchBottomBar.fillColor(false), circle.color?.defaultColor)
    }

    @Test
    fun anAppsOwnColorsAreKeptThroughAConfigurationChange() {
        val bar = bar()
        bar.fieldBackgroundColor = android.graphics.Color.RED
        bar.navigationBackgroundColor = android.graphics.Color.BLUE
        bar.dispatchConfigurationChanged(activity.resources.configuration)
        assertEquals(android.graphics.Color.RED, bar.fieldBackgroundColor)
        assertEquals(android.graphics.Color.BLUE, bar.navigationBackgroundColor)
    }
}
