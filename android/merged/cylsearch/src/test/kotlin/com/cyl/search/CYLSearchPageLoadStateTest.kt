package com.cyl.search

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * The state machine of a page load (`CYLSearchPageLoadState`), without views: the orders of events a web view reports.
 */
class CYLSearchPageLoadStateTest {

    private val page = "https://example.com/"

    @Test
    fun aNewStateIsIdle() {
        val state = CYLSearchPageLoadState()
        assertEquals(CYLSearchPageLoadPhase.Idle, state.phase)
        assertNull(state.url)
        assertEquals(0f, state.progress, 0f)
        assertFalse(state.isLoading)
        assertFalse(state.showsProgress)
        assertFalse(state.showsFailure)
        assertFalse(state.isRefreshing)
    }

    @Test
    fun aLoadStartsProgressesAndFinishes() {
        val state = CYLSearchPageLoadState()
        state.pageStarted(page)
        assertEquals(CYLSearchPageLoadPhase.Loading, state.phase)
        assertEquals(page, state.url)
        assertTrue(state.isLoading)
        assertTrue("the bar shows from the start, at 0", state.showsProgress)
        state.progressChanged(0.4f)
        assertEquals(0.4f, state.progress, 0f)
        state.progressChanged(1f)
        assertTrue("still loading until the end is reported", state.isLoading)
        assertFalse("a full bar ends", state.showsProgress)
        state.pageFinished(page)
        assertEquals(CYLSearchPageLoadPhase.Finished, state.phase)
        assertEquals(1f, state.progress, 0f)
        assertFalse(state.isLoading)
        assertFalse(state.showsProgress)
    }

    @Test
    fun progressIsClamped() {
        val state = CYLSearchPageLoadState()
        state.pageStarted(page)
        state.progressChanged(-3f)
        assertEquals(0f, state.progress, 0f)
        state.progressChanged(7f)
        assertEquals(1f, state.progress, 0f)
        state.progressChanged(Float.NaN)
        assertEquals(0f, state.progress, 0f)
    }

    @Test
    fun progressBeforeTheStartBeginsTheLoadAndIsKept() {
        val state = CYLSearchPageLoadState()
        state.pageStarted(page)
        state.pageFinished(page)
        state.progressChanged(0.1f)
        assertTrue("a slow response: progress arrives before the page starts", state.isLoading)
        assertEquals("the old address until the new page starts", page, state.url)
        state.pageStarted("https://example.com/slow")
        assertEquals(0.1f, state.progress, 0f)
        assertEquals("https://example.com/slow", state.url)
    }

    @Test
    fun aFullProgressAfterTheEndStartsNothing() {
        val state = CYLSearchPageLoadState()
        state.pageStarted(page)
        state.pageFinished(page)
        state.progressChanged(1f)
        assertEquals(CYLSearchPageLoadPhase.Finished, state.phase)
    }

    @Test
    fun aSecondLoadStartsAtZero() {
        val state = CYLSearchPageLoadState()
        state.pageStarted(page)
        state.progressChanged(0.8f)
        state.pageFinished(page)
        state.pageStarted("https://example.com/next")
        assertEquals(0f, state.progress, 0f)
        assertTrue(state.showsProgress)
    }

    @Test
    fun theFailureDescriptionAndAddressAreSetBeforeAnObserverSeesTheFailedPhase() {
        val state = CYLSearchPageLoadState()
        var seen: Pair<String?, String?>? = null
        state.addChangeObserver {
            if (it.phase == CYLSearchPageLoadPhase.Failed) seen = it.failureDescription to it.url
        }
        state.pageFailed("https://a.b/", "offline")
        assertEquals("offline" to "https://a.b/", seen)
    }

    @Test
    fun aFailureAfterTheStartShowsTheErrorPageAndTheEndKeepsIt() {
        val state = CYLSearchPageLoadState()
        state.pageStarted(page)
        state.progressChanged(0.3f)
        state.pageFailed(page, "net::ERR_CONNECTION_REFUSED")
        assertEquals(CYLSearchPageLoadPhase.Failed, state.phase)
        assertEquals("net::ERR_CONNECTION_REFUSED", state.failureDescription)
        assertTrue(state.showsFailure)
        assertFalse(state.isLoading)
        assertFalse(state.showsProgress)
        state.progressChanged(0.9f)
        assertFalse("progress of the web view's own error page shows nothing", state.showsProgress)
        state.pageFinished(page)
        assertTrue("a web view reports the end of a failed load too", state.showsFailure)
    }

    @Test
    fun aReloadAfterAFailureRemovesTheErrorPage() {
        val state = CYLSearchPageLoadState()
        state.pageStarted(page)
        state.pageFailed(page, "refused")
        state.pageFinished(page)
        state.pageStarted(page)
        assertEquals(CYLSearchPageLoadPhase.Loading, state.phase)
        assertNull(state.failureDescription)
        assertFalse(state.showsFailure)
    }

    @Test
    fun aReloadWithoutAReportedEndRemovesTheErrorPageToo() {
        val state = CYLSearchPageLoadState()
        state.pageStarted(page)
        state.pageFailed(page, "refused")
        state.pageStarted(page)
        assertEquals(CYLSearchPageLoadPhase.Loading, state.phase)
    }

    @Test
    fun aFailureBeforeItsStartSurvivesThatStart() {
        val state = CYLSearchPageLoadState()
        state.pageFailed(page, "HTTP 404")
        state.pageStarted(page)
        assertTrue("an HTTP error arrives before the page starts", state.showsFailure)
        assertEquals("HTTP 404", state.failureDescription)
        state.pageFinished(page)
        assertTrue(state.showsFailure)
        state.pageStarted(page)
        assertFalse("the next start is a new load", state.showsFailure)
    }

    @Test
    fun aFailureBeforeItsStartSurvivesAlsoAfterEarlyProgress() {
        val state = CYLSearchPageLoadState()
        state.progressChanged(0.1f)
        state.pageFailed(page, "HTTP 500")
        state.pageStarted(page)
        assertTrue(state.showsFailure)
    }

    @Test
    fun aFailureOfAnotherAddressThanTheOneThatLoadsSurvivesItsStart() {
        val state = CYLSearchPageLoadState()
        state.pageStarted(page)
        state.pageFailed("https://example.com/missing", "HTTP 404")
        state.pageStarted("https://example.com/missing")
        assertTrue("the first load never reported its end", state.showsFailure)
    }

    @Test
    fun aStartOfAnotherAddressRemovesAFailureReportedBeforeIt() {
        val state = CYLSearchPageLoadState()
        state.pageFailed(page, "HTTP 404")
        state.pageStarted("https://example.com/other")
        assertEquals(CYLSearchPageLoadPhase.Loading, state.phase)
        assertEquals("https://example.com/other", state.url)
    }

    @Test
    fun theFailedAddressIsTheAddress() {
        val state = CYLSearchPageLoadState()
        state.pageStarted(page)
        state.pageFinished(page)
        state.pageFailed("https://nowhere.example/", "refused")
        assertEquals("https://nowhere.example/", state.url)
        state.pageFailed(null, "again")
        assertEquals("a failure without an address keeps it", "https://nowhere.example/", state.url)
    }

    @Test
    fun retryLeavesTheFailureAtOnce() {
        val state = CYLSearchPageLoadState()
        state.pageFailed(page, "HTTP 404")
        state.retryStarted()
        assertEquals(CYLSearchPageLoadPhase.Loading, state.phase)
        assertEquals(page, state.url)
        assertTrue(state.showsProgress)
        state.pageFailed(page, "HTTP 404")
        state.pageStarted(page)
        assertTrue("the retry failed the same way", state.showsFailure)
    }

    @Test
    fun aPullToRefreshHidesTheProgressUntilTheLoadEnds() {
        val state = CYLSearchPageLoadState()
        state.pageStarted(page)
        state.pageFinished(page)
        state.refreshStarted()
        assertTrue(state.isRefreshing)
        state.pageStarted(page)
        state.progressChanged(0.5f)
        assertTrue(state.isLoading)
        assertFalse("the pull has its own indicator", state.showsProgress)
        state.pageFinished(page)
        assertFalse(state.isRefreshing)
    }

    @Test
    fun aFailureEndsThePullToRefresh() {
        val state = CYLSearchPageLoadState()
        state.refreshStarted()
        state.pageStarted(page)
        state.pageFailed(page, "refused")
        assertFalse(state.isRefreshing)
        assertTrue(state.showsFailure)
    }

    @Test
    fun leavingThePageResetsEverything() {
        val state = CYLSearchPageLoadState()
        state.refreshStarted()
        state.pageStarted(page)
        state.progressChanged(0.5f)
        state.pageLeft()
        assertEquals(CYLSearchPageLoadPhase.Idle, state.phase)
        assertNull(state.url)
        assertEquals(0f, state.progress, 0f)
        assertFalse(state.isRefreshing)
        state.pageFailed(page, "x")
        state.pageLeft()
        assertFalse(state.showsFailure)
        assertNull(state.failureDescription)
    }

    @Test
    fun anAddressChangeKeepsThePhase() {
        val state = CYLSearchPageLoadState()
        state.pageStarted(page)
        state.pageFinished(page)
        state.addressChanged("https://example.com/#section")
        assertEquals("https://example.com/#section", state.url)
        assertEquals(CYLSearchPageLoadPhase.Finished, state.phase)
        state.addressChanged(null)
        assertEquals("https://example.com/#section", state.url)
    }

    @Test
    fun aSecondFailureTellsTheObservers() {
        val state = CYLSearchPageLoadState()
        state.pageFailed(page, "first")
        val seen = mutableListOf<String?>()
        state.addChangeObserver { seen.add(it.failureDescription) }
        state.pageFailed(page, "second")
        state.pageFailed(page, "second")
        assertEquals(listOf("second"), seen)
    }
}
