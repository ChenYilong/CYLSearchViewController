package com.cyl.search

import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Point
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Rect
import android.graphics.Shader
import android.graphics.drawable.GradientDrawable
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.ViewGroup
import android.view.ViewTreeObserver
import android.widget.FrameLayout
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsAnimationCompat
import androidx.core.view.WindowInsetsCompat

/**
 * The state of a BottomSearchBar (iOS `CYLSearchBottomBar`): its place above the tab bar and the keyboard, the fade behind it
 * and the bottom padding of the page's list. The design follows Orca's BottomSearchBar (MIT), written anew for Android views.
 */
internal class CYLSearchBottomBar(private val bar: CYLSearchBarView) {

    /** The page's color behind the bar, fading in from above it; null draws none. */
    var fadeColor: Int? = null
        set(value) {
            field = value
            fade?.color = value
        }

    /** True once the app set `fadeColor`: a light/dark switch then leaves it alone. */
    var hasOwnFadeColor = false

    private var container: FrameLayout? = null
    private var scrollView: ViewGroup? = null
    private var fade: CYLBottomFadeView? = null
    private var basePadding = 0
    private var addedPadding = 0
    private var clippedToPadding = true
    private var animatedKeyboard: Int? = null

    // The keyboard height of the last frame outside an animation: where the next one starts. Older systems (API 21 to 29,
    // the AndroidX backport) may already report the end height when the animation is prepared.
    private var settledKeyboard = 0
    private var geometry: CYLSearchBottomBarGeometry = object : CYLSearchBottomBarGeometry {}

    // The bottom inset the page got, not the window's: a tab bar floating over the pages (CYLTabBarController) tells its
    // height only in the insets it dispatches to them.
    private var dispatchedBottom: Int? = null

    // The system bars and notch at the page's sides (a landscape phone).
    private var dispatchedLeft = 0
    private var dispatchedRight = 0
    private var observed: ViewTreeObserver? = null

    private val preDraw = ViewTreeObserver.OnPreDrawListener {
        if (animatedKeyboard == null) {
            settledKeyboard = ViewCompat.getRootWindowInsets(bar)?.getInsets(WindowInsetsCompat.Type.ime())?.bottom ?: 0
        }
        place()
        true
    }

    fun install(container: FrameLayout, scrollView: ViewGroup?, geometry: CYLSearchBottomBarGeometry? = null) {
        release()
        geometry?.let { this.geometry = it }
        (bar.parent as? ViewGroup)?.removeView(bar)
        this.container = container
        this.scrollView = scrollView
        scrollView?.let {
            basePadding = it.paddingBottom
            clippedToPadding = it.clipToPadding
            it.clipToPadding = false
        }
        val fadeView = CYLBottomFadeView(container.context, dp(FADE_HEIGHT))
        fadeView.color = fadeColor
        fadeView.importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO
        // Above the rows and views a page adds later.
        fadeView.translationZ = dp(1f).toFloat()
        bar.translationZ = dp(2f).toFloat()
        fade = fadeView
        ViewCompat.setOnApplyWindowInsetsListener(fadeView) { _, insets ->
            dispatchedBottom = insets.getInsets(WindowInsetsCompat.Type.systemBars()).bottom
            val sides = insets.getInsets(WindowInsetsCompat.Type.systemBars() or WindowInsetsCompat.Type.displayCutout())
            dispatchedLeft = sides.left
            dispatchedRight = sides.right
            place()
            insets
        }
        container.addView(fadeView, FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, Gravity.BOTTOM))
        container.addView(bar, FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT, Gravity.BOTTOM))
        ViewCompat.setWindowInsetsAnimationCallback(bar, object : WindowInsetsAnimationCompat.Callback(DISPATCH_MODE_CONTINUE_ON_SUBTREE) {
            // Before the layout for the end state: hold the start height, so the bar does not jump there for a frame.
            override fun onPrepare(animation: WindowInsetsAnimationCompat) {
                if (animation.typeMask and WindowInsetsCompat.Type.ime() != 0) {
                    animatedKeyboard = settledKeyboard
                    place()
                }
            }

            override fun onProgress(insets: WindowInsetsCompat, running: MutableList<WindowInsetsAnimationCompat>): WindowInsetsCompat {
                if (running.any { it.typeMask and WindowInsetsCompat.Type.ime() != 0 }) {
                    animatedKeyboard = insets.getInsets(WindowInsetsCompat.Type.ime()).bottom
                    place()
                }
                return insets
            }

            override fun onEnd(animation: WindowInsetsAnimationCompat) {
                // A system bar's animation may end while the keyboard still moves.
                if (animation.typeMask and WindowInsetsCompat.Type.ime() == 0) return
                animatedKeyboard = null
                bar.invalidate()
            }
        })
        observe()
        place()
    }

    /** Follows the window's layouts while the bar is attached. */
    fun observe() {
        if (container == null || observed != null || !bar.isAttachedToWindow) return
        observed = bar.viewTreeObserver.also { it.addOnPreDrawListener(preDraw) }
        ViewCompat.requestApplyInsets(bar)
    }

    /** The bar left the window: stop following it, and take everything back when it also left its container. */
    fun detached() {
        observed?.let { if (it.isAlive) it.removeOnPreDrawListener(preDraw) }
        observed = null
        val host = container ?: return
        // A kept page may miss the keyboard animation's end: the next layout reads the window again.
        animatedKeyboard = null
        settledKeyboard = 0
        // At this point the bar still has its parent; one turn later it is known whether it was removed or the page was.
        // An install elsewhere in the same turn has its own container, which this post leaves alone.
        host.post { if (container === host && bar.parent !== host) release() }
    }

    fun release() {
        observed?.let { if (it.isAlive) it.removeOnPreDrawListener(preDraw) }
        observed = null
        fade?.let { (it.parent as? ViewGroup)?.removeView(it) }
        fade = null
        scrollView?.let {
            it.setPadding(it.paddingLeft, it.paddingTop, it.paddingRight, it.paddingBottom - addedPadding)
            it.clipToPadding = clippedToPadding
        }
        addedPadding = 0
        scrollView = null
        container = null
        animatedKeyboard = null
        settledKeyboard = 0
        dispatchedBottom = null
        dispatchedLeft = 0
        dispatchedRight = 0
        geometry = object : CYLSearchBottomBarGeometry {}
        ViewCompat.setWindowInsetsAnimationCallback(bar, null)
    }

    private fun place() {
        val host = container ?: return
        val params = bar.layoutParams as? FrameLayout.LayoutParams ?: return
        val insets = ViewCompat.getRootWindowInsets(host)
        // Layout positions, so a page that scales or slides while it opens or leaves keeps its place; a page drawn from an
        // overlay by a leaving transition keeps what it has.
        val location = layoutPosition(host) ?: return
        val below = (host.rootView.height - (location.y + host.height)).coerceAtLeast(0)
        val keyboard = animatedKeyboard ?: bottomOf(insets, WindowInsetsCompat.Type.ime())
        val side = geometry.bottomBarSideInset(host).toInt()
        val given = bar.contentInsets
        // Only what of the side insets the page does not already keep clear of (px; `contentInsets` are dp).
        val density = bar.resources.displayMetrics.density
        fun extra(px: Int) = (px.coerceAtLeast(0) / density + 0.5f).toInt()
        val left = side + extra(dispatchedLeft - location.x.coerceAtLeast(0) - host.paddingLeft)
        val right = side + extra(dispatchedRight - (host.rootView.width - location.x - host.width).coerceAtLeast(0) - host.paddingRight)
        // `contentInsets.left` and `right` are the start and the end of the row.
        val rtl = host.layoutDirection == View.LAYOUT_DIRECTION_RTL
        val start = if (rtl) right else left
        val end = if (rtl) left else right
        if (given.left != start || given.right != end) bar.contentInsets = Rect(start, given.top, end, given.bottom)
        val windowBars = bottomOf(insets, WindowInsetsCompat.Type.systemBars())
        // What a floating tab bar covers, measured from the page's bottom: the inset the page got when it is not just the
        // window's system bars, and the geometry's height (below API 35 the inset may never arrive).
        val dispatched = if (geometry.bottomBarCoveredHeightIsExact(host)) 0 else dispatchedBottom?.takeIf { it != windowBars } ?: 0
        // Before the page's first layout `below` says nothing: the window's bars it was told of count, for the first frame.
        val firstFrame = if (host.height == 0) minOf(dispatchedBottom ?: 0, windowBars) else 0
        val pageCover = maxOf(dispatched, dp(geometry.bottomBarCoveredHeight(host)), firstFrame)
        val restingGap = dp(geometry.bottomBarRestingGap(host))
        val margin = bottomMargin(
            Cover(
                keyboardVisible = insets?.isVisible(WindowInsetsCompat.Type.ime()) == true,
                keyboard = keyboard,
                systemBars = windowBars,
                below = below,
                hostPadding = host.paddingBottom,
                page = pageCover,
                keyboardAtEnd = bottomOf(insets, WindowInsetsCompat.Type.ime()),
            ),
            restingGap = restingGap,
            keyboardGap = dp(KEYBOARD_GAP),
            animating = animatedKeyboard != null,
        )
        if (params.bottomMargin != margin) {
            params.bottomMargin = margin
            bar.layoutParams = params
        }
        placeFade(host, margin, pageCover, restingGap)
        padList()
    }

    private fun placeFade(host: ViewGroup, margin: Int, pageCover: Int, restingGap: Int) {
        // Over a floating tab bar the fade ends where that begins, so nothing is painted under it; else it reaches the
        // bottom of the page, behind the keyboard too (iOS).
        fade?.let { view ->
            val overTabBar = (pageCover - host.paddingBottom).coerceAtLeast(0)
            val onTabBar = margin == overTabBar + restingGap || margin == overTabBar + dp(KEYBOARD_GAP)
            val under = if (overTabBar > 0 && onTabBar) overTabBar else 0
            val height = if (bar.height == 0) 0 else (dp(FADE_HEIGHT) + bar.height + margin - under).coerceAtLeast(0)
            val fadeParams = view.layoutParams as FrameLayout.LayoutParams
            if (fadeParams.height != height || fadeParams.bottomMargin != under) {
                fadeParams.height = height
                fadeParams.bottomMargin = under
                view.layoutParams = fadeParams
            }
        }
    }

    private fun bottomOf(insets: WindowInsetsCompat?, type: Int): Int = if (insets == null) 0 else insets.getInsets(type).bottom

    private fun padList() {
        val list = scrollView ?: return
        if (bar.height == 0 || !list.isAttachedToWindow) return
        // The host changed the padding itself: that is the new base.
        if (list.paddingBottom != basePadding + addedPadding) basePadding = list.paddingBottom
        val listAt = layoutPosition(list) ?: return
        val barAt = layoutPosition(bar) ?: return
        // The last row ends above the fade, not under it.
        val covered = listAt.y + list.height - barAt.y + if (fadeColor != null) dp(FADE_HEIGHT) else 0
        val added = (covered - basePadding).coerceAtLeast(0)
        if (added == addedPadding && list.paddingBottom == basePadding + added) return
        addedPadding = added
        list.setPadding(list.paddingLeft, list.paddingTop, list.paddingRight, basePadding + added)
    }

    // Where the view's layout puts it below its root, by the parents, whatever scales or slides them; null when they do not
    // end at the root (`ViewGroup.offsetDescendantRectToMyCoords` throws there).
    private fun layoutPosition(of: View): Point? {
        val root = of.rootView
        val position = Point()
        var at = of
        while (at !== root) {
            position.offset(at.left, at.top)
            val parent = at.parent as? View ?: return null
            position.offset(-parent.scrollX, -parent.scrollY)
            at = parent
        }
        return position
    }

    private fun dp(value: Float): Int = (value * bar.resources.displayMetrics.density + 0.5f).toInt()

    /**
     * What covers the bottom, px: the keyboard and the system bars from the window's bottom, `page` (a floating tab bar)
     * from the host's; the host ends `below` px above the window's bottom.
     */
    data class Cover(
        val keyboardVisible: Boolean,
        val keyboard: Int,
        val systemBars: Int,
        val below: Int,
        val hostPadding: Int = 0,
        val page: Int = 0,
        /** The height the keyboard moves to; only a moving keyboard reads it. */
        val keyboardAtEnd: Int = 0,
    )

    companion object {
        const val CONTROL_SIZE = 44f
        const val SIDE_MARGIN = 12f
        const val RESTING_GAP = 16f
        const val KEYBOARD_GAP = 8f
        const val FADE_HEIGHT = 36f

        // 44 dp, or more so that the field's text is not cut at a large system font size.
        fun fieldHeight(context: android.content.Context, fontSize: Float): Float {
            val metrics = context.resources.displayMetrics
            val text = android.util.TypedValue.applyDimension(android.util.TypedValue.COMPLEX_UNIT_SP, fontSize, metrics)
            return maxOf(CONTROL_SIZE, kotlin.math.ceil(text / metrics.density * 1.2f) + 12f)
        }

        fun fillColor(night: Boolean): Int = if (night) Color.rgb(38, 38, 38) else Color.rgb(245, 245, 245)

        fun borderColor(night: Boolean): Int = if (night) Color.argb(23, 250, 250, 250) else Color.argb(28, 10, 10, 10)

        /** A round button of the bar: the field's fill and hairline, so the bar reads as one set. */
        fun circle(context: Context, night: Boolean): GradientDrawable = GradientDrawable().apply {
            shape = GradientDrawable.OVAL
            setColor(fillColor(night))
            setStroke((context.resources.displayMetrics.density / 2).toInt().coerceAtLeast(1), borderColor(night))
        }

        /**
         * The bar's distance to the bottom of its host's content, px. The host ends `below` px above the window's bottom (a tab
         * bar under it, or a window resized for the keyboard); only what still covers the host counts.
         */
        fun bottomMargin(cover: Cover, restingGap: Int, keyboardGap: Int, animating: Boolean = false): Int {
            fun above(px: Int, gap: Int) = (px - cover.hostPadding).coerceAtLeast(0) + gap
            val rest = above(maxOf(cover.systemBars - cover.below, cover.page), restingGap)
            val overKeyboard = above(cover.keyboard - cover.below, keyboardGap)
            // While the keyboard moves, the window's insets already say where it ends: follow its height, never below rest.
            if (animating) {
                // A window already resized for the end state: the settled rule from the start, so nothing drops at the end.
                val resized = cover.keyboardAtEnd > cover.systemBars && cover.keyboardAtEnd <= cover.below
                return if (resized) maxOf(overKeyboard, above(cover.page, keyboardGap)) else maxOf(rest, overKeyboard)
            }
            // A floating keyboard or a hardware keyboard's strip covers no more than the system bars: the bar stays.
            if (!cover.keyboardVisible || cover.keyboard <= cover.systemBars) return rest
            // A keyboard or input strip over the page never takes the bar below its resting place (a low one would, under the
            // tab bar). A window resized for the keyboard already ends at it: the bar sits on that end, or on a floating tab bar
            // that rose with the window (CYLTabBarController below Android 15 before its keyboard fix).
            return if (cover.keyboard > cover.below) maxOf(rest, overKeyboard) else maxOf(overKeyboard, above(cover.page, keyboardGap))
        }
    }
}

/**
 * The fade behind a BottomSearchBar: clear at the top, `color` from `solidFrom` px down. Touches pass through the fading
 * part; the opaque part takes its own, so no row nobody can see answers there.
 */
internal class CYLBottomFadeView(context: Context, private val solidFrom: Int) : View(context) {

    var color: Int? = null
        set(value) {
            field = value
            shaderColor = null
            invalidate()
        }

    private val paint = Paint()
    private var shaderColor: Int? = null

    override fun onTouchEvent(event: MotionEvent): Boolean = color != null && event.y >= solidFrom

    override fun onDraw(canvas: Canvas) {
        val solid = color ?: return
        if (shaderColor != solid) {
            shaderColor = solid
            paint.shader = LinearGradient(0f, 0f, 0f, solidFrom.toFloat(), solid and 0x00FFFFFF, solid, Shader.TileMode.CLAMP)
        }
        canvas.drawRect(0f, 0f, width.toFloat(), height.toFloat(), paint)
    }
}
