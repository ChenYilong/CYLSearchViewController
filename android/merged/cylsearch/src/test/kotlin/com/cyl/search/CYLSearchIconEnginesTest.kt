package com.cyl.search

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

/**
 * The engine rule of the animated search icon (`CYLSearchIconEngines.resolve`) and the frames of the fallback loop
 * (`CYLSearchIconFrames`), and the observers of `CYLSearchPageLoadState`: the same cases as the iOS tests.
 */
class CYLSearchIconEnginesTest {

    @Test
    fun theOnlyLoadedEngineBesidesGifPlays() {
        assertEquals(CYLSearchIconEngines.lottie, CYLSearchIconEngines.resolve(null, listOf("Lottie", "GIF")))
    }

    @Test
    fun gifAloneDoesNotPlayUnlessNamed() {
        assertNull(CYLSearchIconEngines.resolve(null, listOf("GIF")))
        assertEquals(CYLSearchIconEngines.gif, CYLSearchIconEngines.resolve("gif", listOf("GIF")))
    }

    @Test
    fun severalLoadedEnginesNeedANameElseNonePlays() {
        val loaded = listOf("Lottie", "Rive", "GIF")
        assertNull(CYLSearchIconEngines.resolve(null, loaded))
        assertEquals("Rive", CYLSearchIconEngines.resolve("rive", loaded))
        assertNull(CYLSearchIconEngines.resolve("SVGA", loaded))
    }

    @Test
    fun noneLoadedMeansTheFramesPlay() {
        assertNull(CYLSearchIconEngines.resolve(null, emptyList()))
    }

    @Test
    fun theFrameIndexFollowsTheFractionOfTheLoop() {
        assertEquals(0, CYLSearchIconFrames.index(0.0))
        assertEquals(12, CYLSearchIconFrames.index(0.5))
        assertEquals(12, CYLSearchIconFrames.index(3.5))
        assertEquals(23, CYLSearchIconFrames.index(0.999))
    }

    @Test
    fun theGlyphCirclesOnceAround() {
        val (x, y) = CYLSearchIconFrames.offset(0.25, 10f)
        assertEquals(0f, x, 0.001f)
        assertEquals(10f, y, 0.001f)
    }

    @Test
    fun observersHearPhaseAndProgressChangesUntilRemoved() {
        val state = CYLSearchPageLoadState()
        val heard = mutableListOf<Float>()
        val token = state.addChangeObserver { heard.add(it.progress) }
        state.pageStarted("https://a.com")
        state.progressChanged(0.5f)
        state.removeChangeObserver(token)
        state.pageFinished("https://a.com")
        assertEquals(listOf(0f, 0.5f), heard)
    }
}
