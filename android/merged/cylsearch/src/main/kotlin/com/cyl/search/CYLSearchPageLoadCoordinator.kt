package com.cyl.search

import android.util.TypedValue
import android.view.View
import android.view.ViewGroup
import android.view.ViewGroup.LayoutParams.MATCH_PARENT
import com.cyl.placeholder.CYLPlaceholderAction
import com.cyl.placeholder.CYLPlaceholderActionHandler
import com.cyl.placeholder.CYLPlaceholderHUD
import com.cyl.placeholder.CYLPlaceholderHUDProgressStyle
import com.cyl.placeholder.CYLPlaceholderScenarioCatalog
import com.cyl.placeholder.CYLPlaceholderStackView
import com.cyl.refresh.CYLRefreshTriggerMode

/**
 * Drives what a page shows while it loads, together: the address field (`CYLSearchBarView`: its text, its stop button, its
 * back and forward buttons), the progress (CYLTableViewPlaceHolder's `CYLPlaceholderHUD` as a bar along the top edge), the
 * error page (its `PageLoadFailed` placeholder with Retry) and pull to refresh (its CYLRefresh, through
 * `CYLSearchView.setRefreshHandler`, started at the top edge only). The owner of the page (a web view's container) reports
 * the page's events: `pageStarted`, `progressChanged`, `pageFinished`, `pageFailed`, `pageLeft`, and `addressChanged` /
 * `historyChanged` for the field. The coordinator knows no web view class and sets no delegate: the owner stays the
 * field's delegate, and reloads or stops in `retryHandler`, `refreshHandler` and `searchBarViewStopButtonClicked`.
 *
 * `container` is the view around the page; the progress bar and the error page are laid over it, so it is a `FrameLayout`
 * (or another layout whose children overlap). `scrollView` is the view that scrolls the page (the web view); it needs a
 * parent before `refreshHandler` is set, because pull to refresh wraps it there. Call every method on the main thread.
 */
class CYLSearchPageLoadCoordinator @JvmOverloads constructor(
    /**
     * The view around the page: the progress bar and the error page are added to it.
     */
    val container: ViewGroup,
    /**
     * The view that scrolls the page, for pull to refresh; null for a page without it.
     */
    val scrollView: View? = null,
    searchBarView: CYLSearchBarView? = null,
) {

    /**
     * The address field, or null: its text follows the page's address (not while the person edits it), its `isLoading`
     * the load, and `historyChanged` sets its `canGoBack` and `canGoForward`.
     */
    var searchBarView: CYLSearchBarView? = searchBarView
        set(value) {
            field = value
            shownURL = null
            render()
        }

    /**
     * The state the views show: the phase, the address, the progress, the failure.
     */
    val state = CYLSearchPageLoadState()

    /**
     * The progress HUD over `container`, with `CYLPlaceholderHUDProgressStyle.TopBar`; change its look here (`topBarHeight`,
     * `graceTimeInterval`, `progressStyle`, the colors of the `Custom` style).
     */
    val progressHUD: CYLPlaceholderHUD = CYLPlaceholderHUD(container.context, container).apply {
        progressStyle = CYLPlaceholderHUDProgressStyle.TopBar
    }

    /**
     * The error page while the load failed, else null: CYLTableViewPlaceHolder's `PageLoadFailed` components (an icon, the
     * title, the failure's description and address, a Retry button) on the theme's background, over `container`.
     */
    var failureView: CYLPlaceholderStackView? = null
        private set

    /**
     * Called by the error page's Retry button and by `retry()`: load the failed address again here (a web view's `reload`).
     */
    var retryHandler: (() -> Unit)? = null

    /**
     * Non-null adds pull to refresh to `scrollView` (`CYLSearchView.setRefreshHandler` with `CYLRefreshTriggerMode.OnEdge`),
     * null removes it. Called on each pull: reload the page here; the indicator ends with `pageFinished`, `pageFailed` or
     * `pageLeft`. No progress bar shows during a pull, which has its own indicator.
     */
    var refreshHandler: (() -> Unit)? = null
        set(value) {
            field = value
            val view = scrollView ?: return
            if (value == null) {
                CYLSearchView.setRefreshHandler(null, view)
            } else {
                CYLSearchView.setRefreshHandler({ pulled() }, view, CYLRefreshTriggerMode.OnEdge)
            }
        }

    private var failureShown: Pair<String?, String?>? = null
    private var progressShown = false
    private var shownURL: String? = null

    /**
     * A page starts to load, a reload too (a web view's `onPageStarted`): the error page goes away, the field shows `url` and
     * its stop button, the progress bar starts. A start that follows a failure of the same address reported before it (an
     * HTTP error arrives before the page starts) keeps the error page.
     */
    fun pageStarted(url: String?) {
        state.pageStarted(url)
        render()
    }

    /**
     * The load progress, 0 to 1 (a web view's `onProgressChanged` divided by 100). Progress below 1 that arrives before
     * `pageStarted` starts the loading state too. Ignored while the error page shows.
     */
    fun progressChanged(progress: Float) {
        state.progressChanged(progress)
        render()
    }

    /**
     * The load ended (a web view's `onPageFinished`): the progress bar and the refresh indicator end, the field shows its
     * search button again. After `pageFailed` the error page stays.
     */
    fun pageFinished(url: String?) {
        state.pageFinished(url)
        render()
    }

    /**
     * The page could not be loaded (a web view's `onReceivedError` or `onReceivedHttpError` for the main frame): the error
     * page covers `container` with `description` and `url`; its Retry button calls `retry()`.
     */
    fun pageFailed(url: String?, description: String?) {
        state.pageFailed(url, description)
        render()
    }

    /**
     * The page is gone and nothing loads (the web view is destroyed or hidden): the progress bar, the error page and the
     * refresh indicator go away and the field leaves its loading state. The field keeps its text.
     */
    fun pageLeft() {
        state.pageLeft()
        render()
    }

    /**
     * The address of the page changed without a new load being reported (a web view's `doUpdateVisitedHistory`: a redirect,
     * Back, a change of the fragment): the field shows it, unless the person is editing.
     */
    fun addressChanged(url: String?) {
        state.addressChanged(url)
        render()
    }

    /**
     * Whether the page can go back and forward in its history (a web view's `canGoBack()` and `canGoForward()`): enables
     * the field's back and forward buttons (`showsBackForwardButtons`).
     */
    fun historyChanged(canGoBack: Boolean, canGoForward: Boolean) {
        val bar = searchBarView ?: return
        bar.canGoBack = canGoBack
        bar.canGoForward = canGoForward
    }

    /**
     * What the error page's Retry button does: the error page goes away, the loading state starts, `retryHandler` is called.
     */
    fun retry() {
        state.retryStarted()
        render()
        retryHandler?.invoke()
    }

    /**
     * Shows the refresh indicator of `scrollView` and calls `refreshHandler`, like a pull. Nothing without `refreshHandler`.
     */
    fun beginRefreshing() {
        scrollView?.let { CYLSearchView.beginRefreshing(it) }
    }

    private fun pulled() {
        state.refreshStarted()
        render()
        refreshHandler?.invoke()
    }

    // Shows the state: the field, the progress bar, the error page, the refresh indicator.
    private fun render() {
        searchBarView?.let { bar ->
            bar.isLoading = state.isLoading
            // Only an address the field has not shown yet: between a submit and the start of its page the state still holds
            // the old address, and the text the owner put into the field stays.
            val url = state.url
            if (url != null && url != shownURL && !bar.isActive) {
                shownURL = url
                bar.text = url
            }
        }
        if (state.showsProgress) {
            progressShown = true
            progressHUD.showProgress(state.progress)
        } else if (progressShown) {
            progressShown = false
            progressHUD.dismiss()
        }
        applyFailure()
        scrollView?.let { if (!state.isRefreshing && CYLSearchView.isRefreshing(it)) CYLSearchView.endRefreshing(it) }
    }

    private fun applyFailure() {
        val wanted = if (state.showsFailure) state.failureDescription to state.url else null
        if (wanted == failureShown) return
        failureView?.let { container.removeView(it) }
        failureView = null
        failureShown = wanted
        wanted ?: return
        val context = container.context
        val detail = listOfNotNull(wanted.first, wanted.second).filter { it.isNotEmpty() }.joinToString("\n")
        val retry: CYLPlaceholderActionHandler = { retry() }
        val background = TypedValue().also { context.theme.resolveAttribute(android.R.attr.colorBackground, it, true) }
        failureView = CYLPlaceholderStackView(
            context, CYLPlaceholderScenarioCatalog.componentsForPageLoadFailed(context, detail), mapOf(CYLPlaceholderAction.Retry to retry),
        ).also {
            it.setBackgroundColor(background.data)
            // Touches do not reach the page under it.
            it.isClickable = true
            container.addView(it, ViewGroup.LayoutParams(MATCH_PARENT, MATCH_PARENT))
        }
    }
}
