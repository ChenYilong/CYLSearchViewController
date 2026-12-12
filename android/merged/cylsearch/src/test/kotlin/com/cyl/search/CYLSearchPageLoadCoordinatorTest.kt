package com.cyl.search

import android.app.Activity
import android.os.Looper
import android.view.View
import android.view.ViewGroup
import android.widget.FrameLayout
import android.widget.ScrollView
import android.widget.TextView
import com.cyl.placeholder.CYLPlaceholderAction
import com.cyl.placeholder.CYLPlaceholderHUDProgressStyle
import com.cyl.placeholder.CYLPlaceholderHUDState
import com.cyl.refresh.CYLRefreshTriggerMode
import com.cyl.refresh.cyl_header
import com.cyl.refresh.layout.CYLRefreshLayout
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertSame
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

/**
 * `CYLSearchPageLoadCoordinator` with real views: the field, the progress HUD, the error page and pull to refresh follow the
 * events of a page. The orders of events are in `CYLSearchPageLoadStateTest`.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CYLSearchPageLoadCoordinatorTest {

    private val activity: Activity = Robolectric.buildActivity(Activity::class.java).setup().get()
    private val page = "https://example.com/"

    private val container = FrameLayout(activity)
    private val scrollView = ScrollView(activity)
    private val bar = CYLSearchBarView(activity)

    private fun coordinator(): CYLSearchPageLoadCoordinator {
        val root = FrameLayout(activity)
        root.addView(bar, ViewGroup.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 120))
        container.addView(scrollView, ViewGroup.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT))
        root.addView(container, ViewGroup.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT))
        activity.setContentView(root)
        return CYLSearchPageLoadCoordinator(container, scrollView, bar)
    }

    private fun idle() = shadowOf(Looper.getMainLooper()).idle()

    private fun texts(view: View): List<String> = when (view) {
        is TextView -> listOf(view.text.toString())
        is ViewGroup -> (0 until view.childCount).flatMap { texts(view.getChildAt(it)) }
        else -> emptyList()
    }

    @Test
    fun theProgressIsATopBar() {
        val coordinator = coordinator()
        assertEquals(CYLPlaceholderHUDProgressStyle.TopBar, coordinator.progressHUD.progressStyle)
        assertSame(container, coordinator.progressHUD.containerView)
        assertEquals(CYLSearchPageLoadPhase.Idle, coordinator.state.phase)
    }

    @Test
    fun aLoadDrivesTheFieldAndTheProgressTogether() {
        val coordinator = coordinator()
        coordinator.pageStarted(page)
        assertEquals(page, bar.text)
        assertTrue(bar.isLoading)
        assertTrue(coordinator.progressHUD.visible)
        assertEquals(CYLPlaceholderHUDState.Progress, coordinator.progressHUD.state)
        coordinator.progressChanged(0.5f)
        assertEquals(0.5f, coordinator.progressHUD.progress, 0f)
        coordinator.pageFinished(page)
        assertFalse(bar.isLoading)
        idle()
        assertNull(coordinator.failureView)
    }

    @Test
    fun theFieldKeepsWhatThePersonTypes() {
        val coordinator = coordinator()
        coordinator.pageStarted(page)
        coordinator.pageFinished(page)
        bar.textField.requestFocus()
        assertTrue(bar.isActive)
        bar.text = "exam"
        coordinator.addressChanged("https://example.com/redirected")
        assertEquals("exam", bar.text)
        assertEquals("https://example.com/redirected", coordinator.state.url)
    }

    @Test
    fun aSubmittedAddressStaysWhileProgressArrivesBeforeItsPageStarts() {
        val coordinator = coordinator()
        coordinator.pageStarted(page)
        coordinator.pageFinished(page)
        bar.text = "https://example.com/slow"
        coordinator.progressChanged(0.1f)
        assertEquals("the owner's text is not put back to the old address", "https://example.com/slow", bar.text)
        assertTrue(bar.isLoading)
        coordinator.pageStarted("https://example.com/slow")
        assertEquals("https://example.com/slow", bar.text)
        coordinator.pageStarted(page)
        assertEquals("a new address is shown again", page, bar.text)
    }

    @Test
    fun anAddressChangeShowsInTheField() {
        val coordinator = coordinator()
        coordinator.pageStarted(page)
        coordinator.addressChanged("https://example.com/#top")
        assertEquals("https://example.com/#top", bar.text)
    }

    @Test
    fun theHistoryEnablesBackAndForward() {
        val coordinator = coordinator()
        coordinator.historyChanged(canGoBack = false, canGoForward = false)
        assertFalse(bar.canGoBack)
        assertFalse(bar.canGoForward)
        coordinator.historyChanged(canGoBack = true, canGoForward = false)
        assertTrue(bar.canGoBack)
        assertFalse(bar.canGoForward)
    }

    @Test
    fun aFailureShowsTheErrorPageWithTheDescriptionAndTheAddress() {
        val coordinator = coordinator()
        coordinator.pageStarted(page)
        coordinator.pageFailed(page, "net::ERR_CONNECTION_REFUSED")
        val error = coordinator.failureView
        assertNotNull(error)
        assertSame(container, error!!.parent)
        assertTrue("touches stay on the error page", error.isClickable)
        val shown = texts(error).joinToString("|")
        assertTrue(shown, shown.contains("net::ERR_CONNECTION_REFUSED"))
        assertTrue(shown, shown.contains(page))
        assertFalse(bar.isLoading)
        coordinator.pageFinished(page)
        assertSame("the end of a failed load keeps it", error, coordinator.failureView)
    }

    @Test
    fun retryCallsTheHandlerAndRemovesTheErrorPage() {
        val coordinator = coordinator()
        var retried = 0
        coordinator.retryHandler = { retried++ }
        coordinator.pageFailed(page, "HTTP 404")
        val error = coordinator.failureView!!
        assertTrue(error.performAction(CYLPlaceholderAction.Retry))
        assertEquals(1, retried)
        assertNull(coordinator.failureView)
        assertNull(error.parent)
        assertTrue(bar.isLoading)
        assertTrue(coordinator.progressHUD.visible)
    }

    @Test
    fun aNewLoadRemovesTheErrorPage() {
        val coordinator = coordinator()
        coordinator.pageStarted(page)
        coordinator.pageFailed(page, "refused")
        coordinator.pageFinished(page)
        coordinator.pageStarted("https://example.com/next")
        assertNull(coordinator.failureView)
        assertTrue(bar.isLoading)
    }

    @Test
    fun aPullRefreshesWithoutTheProgressBarAndTheEndOfTheLoadEndsIt() {
        val coordinator = coordinator()
        var refreshed = 0
        coordinator.refreshHandler = { refreshed++ }
        val layout = scrollView.parent as CYLRefreshLayout
        assertSame("the refresh layout took the scroll view's place", container, layout.parent)
        assertEquals("only a drag that starts at the top pulls", CYLRefreshTriggerMode.OnEdge, layout.cyl_header?.triggerMode)
        coordinator.pageStarted(page)
        coordinator.pageFinished(page)
        idle()
        coordinator.beginRefreshing()
        idle()
        assertEquals(1, refreshed)
        assertTrue(CYLSearchView.isRefreshing(scrollView))
        assertTrue(coordinator.state.isRefreshing)
        coordinator.pageStarted(page)
        coordinator.progressChanged(0.5f)
        assertTrue(bar.isLoading)
        assertFalse("the pull has its own indicator", coordinator.state.showsProgress)
        coordinator.pageFinished(page)
        idle()
        assertFalse(CYLSearchView.isRefreshing(scrollView))
        coordinator.refreshHandler = null
        assertSame("the scroll view is back in its parent", container, scrollView.parent)
    }

    @Test
    fun theTriggerModeOfSetRefreshHandlerSurvivesANewHandlerAndTheOldFormKeepsAnywhere() {
        val frame = FrameLayout(activity)
        val list = ScrollView(activity)
        val other = ScrollView(activity)
        frame.addView(list)
        frame.addView(other)
        activity.setContentView(frame)
        CYLSearchView.setRefreshHandler({ }, other)
        assertEquals(CYLRefreshTriggerMode.Anywhere, (other.parent as CYLRefreshLayout).cyl_header?.triggerMode)
        CYLSearchView.setRefreshHandler({ }, list, CYLRefreshTriggerMode.OnEdge)
        val layout = list.parent as CYLRefreshLayout
        assertEquals(CYLRefreshTriggerMode.OnEdge, layout.cyl_header?.triggerMode)
        CYLSearchView.setRefreshHandler({ }, list)
        assertEquals("the two-parameter form keeps the mode", CYLRefreshTriggerMode.OnEdge, layout.cyl_header?.triggerMode)
    }

    @Test
    fun leavingThePageClearsEverything() {
        val coordinator = coordinator()
        coordinator.pageStarted(page)
        coordinator.pageFailed(page, "refused")
        coordinator.pageLeft()
        assertNull(coordinator.failureView)
        assertFalse(bar.isLoading)
        assertEquals("the field keeps its text", page, bar.text)
        assertEquals(CYLSearchPageLoadPhase.Idle, coordinator.state.phase)
    }

    @Test
    fun itWorksWithoutAFieldAndWithoutAScrollView() {
        val frame = FrameLayout(activity)
        activity.setContentView(frame)
        val coordinator = CYLSearchPageLoadCoordinator(frame)
        coordinator.refreshHandler = { }
        coordinator.pageStarted(page)
        coordinator.progressChanged(0.3f)
        coordinator.historyChanged(canGoBack = true, canGoForward = true)
        coordinator.beginRefreshing()
        coordinator.pageFailed(page, null)
        assertNotNull(coordinator.failureView)
        coordinator.pageLeft()
        assertNull(coordinator.failureView)
    }
}
