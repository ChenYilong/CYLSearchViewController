package com.cyl.search

import android.util.TypedValue
import android.view.ViewGroup
import android.view.ViewGroup.LayoutParams.MATCH_PARENT
import com.cyl.placeholder.CYLPlaceholderAction
import com.cyl.placeholder.CYLPlaceholderActionHandler
import com.cyl.placeholder.CYLPlaceholderScenarioCatalog
import com.cyl.placeholder.CYLPlaceholderStackView

/**
 * UNVERIFIED (static, not compiled: written without a Gradle run; the CI `android` job compiles it).
 *
 * Covers `container` (the view that wraps the web page) with CYLTableViewPlaceHolder's `PageLoadFailed` components while the
 * state has failed (`CYLSearchPageLoadState.showsFailure`) and removes it when a load starts again or the page is left. Its
 * Retry action calls `CYLSearchPageLoadState.retryStarted()` (the page leaves at once) and then `retryHandler`, where the app
 * reloads (iOS `CYLSearchLoadErrorPage`; `CYLSearchPageLoadCoordinator` keeps its own copy of this for its callers).
 */
class CYLSearchLoadErrorPage(state: CYLSearchPageLoadState, container: ViewGroup) {

    /**
     * Called after the Retry action started the retry; the app reloads the page here.
     */
    var retryHandler: (() -> Unit)? = null

    /**
     * The error page's view while it shows, else null: the placeholder with the failure's description and address as detail.
     */
    var scenario: CYLPlaceholderStackView? = null
        private set

    /**
     * Whether the error page shows now.
     */
    val isShowing: Boolean
        get() = scenario != null

    private var state: CYLSearchPageLoadState? = state
    private var container: ViewGroup? = container
    private var token: Any? = state.addChangeObserver { follow(it) }
    private var shown: Pair<String?, String?>? = null

    init {
        follow(state)
    }

    private fun follow(state: CYLSearchPageLoadState) {
        val container = container ?: return
        val wanted = if (state.showsFailure) state.failureDescription to state.url else null
        if (wanted == shown) return
        hide()
        shown = wanted
        wanted ?: return
        val context = container.context
        val detail = listOfNotNull(wanted.first, wanted.second).filter { it.isNotEmpty() }.joinToString("\n")
        val retry: CYLPlaceholderActionHandler = { retry() }
        val background = TypedValue().also { context.theme.resolveAttribute(android.R.attr.colorBackground, it, true) }
        scenario = CYLPlaceholderStackView(
            context, CYLPlaceholderScenarioCatalog.componentsForPageLoadFailed(context, detail), mapOf(CYLPlaceholderAction.Retry to retry),
        ).also {
            it.setBackgroundColor(background.data)
            // Touches do not reach the page under it.
            it.isClickable = true
            container.addView(it, ViewGroup.LayoutParams(MATCH_PARENT, MATCH_PARENT))
        }
    }

    private fun hide() {
        scenario?.let { container?.removeView(it) }
        scenario = null
    }

    private fun retry() {
        state?.retryStarted()
        retryHandler?.invoke()
    }

    /**
     * Stops following the state and removes the error page.
     */
    fun stop() {
        token?.let { state?.removeChangeObserver(it) }
        token = null
        state = null
        hide()
        shown = null
        container = null
    }
}
