package com.cyl.search

import android.content.Context
import android.graphics.Rect
import android.util.AttributeSet
import androidx.appcompat.widget.Toolbar
import androidx.core.content.ContextCompat
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat

/**
 * A toolbar the core creates for a screen that has none, holding the search bar in the space the navigation icon leaves
 * (iOS `CYLSearchNavigationBar`, a `UINavigationBar` holding the search bar as its title view). `CYLSearchBarView.embedInToolbar`
 * makes one when the activity has no action bar; the cross-platform bridges use `holding` as the content of their native
 * view. A bar at the top of an edge-to-edge window (Android 15 and later draw under the status bar) keeps its content below the
 * status bar and the display cutout by itself, as the iOS navigation bar sits below the safe area: the host does nothing.
 */
class CYLSearchNavigationBar @JvmOverloads constructor(
    context: Context,
    attrs: AttributeSet? = null,
) : Toolbar(context, attrs) {

    /**
     * Called when the back button is tapped (a bar made with `showsBackButton`); the bar itself never navigates, the host
     * decides (a Flutter route pops, a React Native screen closes).
     */
    var backHandler: (() -> Unit)? = null

    init {
        minimumHeight = (STANDARD_HEIGHT * resources.displayMetrics.density + 0.5f).toInt()
        setNavigationOnClickListener { backHandler?.invoke() }
        ViewCompat.setOnApplyWindowInsetsListener(this) { _, insets ->
            applyStatusBarInset(insets.getInsets(WindowInsetsCompat.Type.statusBars() or WindowInsetsCompat.Type.displayCutout()).top)
            insets
        }
        addOnLayoutChangeListener { _, _, top, _, _, _, _, _, _ -> if (top != lastTop) { lastTop = top; updateTopPadding() } }
    }

    private var topInset = 0

    /**
     * The height of the status bar and the display cutout (px), as the window's insets give it. Called by the core's own insets
     * listeners (this bar's, and `CYLSearchBarView.embedInToolbar`'s, which replaces it): a host never calls it.
     */
    internal fun applyStatusBarInset(top: Int) {
        topInset = top
        updateTopPadding()
    }
    private var lastTop = Int.MIN_VALUE
    private var topPadding = 0

    // The part of the status bar that covers this bar: all of it at the top of the window, none when the bar sits lower (a
    // Flutter or React Native view below the host's own bar, a page under another toolbar).
    private fun updateTopPadding() {
        val location = IntArray(2)
        getLocationInWindow(location)
        val covered = topPaddingFor(topInset, location[1])
        if (covered == topPadding) return
        post {
            setPadding(paddingLeft, paddingTop - topPadding + covered, paddingRight, paddingBottom)
            topPadding = covered
        }
    }

    companion object {

        /**
         * How much of the status bar and cutout (`topInset`, px) covers a bar whose top is `topInWindow` px below the window's top:
         * the part below the bar's top edge, never negative.
         */
        @JvmStatic
        fun topPaddingFor(topInset: Int, topInWindow: Int): Int = (topInset - topInWindow).coerceAtLeast(0)

        /**
         * The height of a toolbar in dp, 56 (iOS `standardHeight`, 44 pt).
         */
        const val STANDARD_HEIGHT: Int = 56

        /**
         * A toolbar holding `searchBar`, with the bar set up for it (36 dp field, 4 dp above and below, `embedsInToolbar`).
         * The bridges use it as the content of their native view.
         */
        @JvmStatic
        fun holding(searchBar: CYLSearchBarView): CYLSearchNavigationBar = holding(searchBar, false)

        /**
         * As `holding(searchBar)`, and with `showsBackButton` the toolbar has the back arrow of a second-level page at its
         * start (the search bar takes the width that is left). A tap on it calls `backHandler`.
         */
        @JvmStatic
        fun holding(searchBar: CYLSearchBarView, showsBackButton: Boolean): CYLSearchNavigationBar {
            val context = searchBar.context
            val bar = CYLSearchNavigationBar(context)
            searchBar.fieldHeight = 36f
            searchBar.contentInsets = Rect(0, 4, 0, 4)
            searchBar.embedInToolbar(bar)
            if (showsBackButton) {
                bar.setNavigationIcon(ContextCompat.getDrawable(context, R.drawable.cyl_search_ic_arrow_back))
                bar.setNavigationContentDescription(CYLSearchResources.localizedString(context, "navigationBar.back"))
            }
            return bar
        }
    }
}

/**
 * The looks of a search bar the core ships, one per tab of the example (`CYLSearchBarView.applyPreset`); the same names on
 * every platform (iOS `CYLSearchBarPreset`).
 */
enum class CYLSearchBarPreset {
    /** The navigation field, the Discover look (bordered capsule radius 18, soft shadow, no magnifier, opaque fill). */
    NavigationField,

    /** A borderless full capsule with a magnifier. */
    Pill,

    /** A borderless rounded rectangle (radius 10) with a magnifier. */
    Rounded,

    /** A bordered rounded rectangle (radius 8) with a magnifier. */
    Outlined,

    /** A bordered full capsule with a magnifier, a soft shadow and a centered placeholder. */
    CenteredCapsule,
}
