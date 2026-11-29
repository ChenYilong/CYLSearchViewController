package com.cyl.search

import android.app.Activity
import android.graphics.BitmapFactory
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNotSame
import org.junit.Assert.assertNull
import org.junit.Assert.assertSame
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CYLSearchMirroredSuggestionCacheTest {
    private val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
    private val calls = mutableListOf<Pair<String, String?>>()
    private val mirror = CYLSearchMirroredSuggestionCache { call, query -> calls.add(call to query) }

    @Test
    fun keepsACopyAndReportsEveryChange() {
        mirror.addQuery(" apple ")
        mirror.addQuery("pear")
        mirror.addQuery("apple")
        mirror.addQuery("  ")
        assertEquals(listOf("apple", "pear"), mirror.cachedQueries())
        mirror.removeQuery("pear")
        mirror.removeAllQueries()
        assertEquals(emptyList<String>(), mirror.cachedQueries())
        assertEquals(listOf("addQuery" to "apple", "addQuery" to "pear", "addQuery" to "apple", "removeQuery" to "pear",
            "removeAllQueries" to null), calls)
    }

    @Test
    fun theListOfTheStoreReachesItsObservers() {
        var changes = 0
        val stop = CYLSearchResources.observeHistoryDidChange(mirror) { changes++ }
        mirror.replace(listOf("one", "two"))
        mirror.replace(listOf("one", "two"))
        stop()
        mirror.replace(emptyList())
        assertEquals(2, changes)
    }

    @Test
    fun aViewKeepsTheStoreThroughNewSettingsAndGivesItBack() {
        val view = CYLSearchView(activity)
        view.suggestionCachePolicy = CYLSearchSuggestionCachePolicy.UserDefaults
        view.useMirroredSuggestionCache(mirror)
        assertSame(mirror, view.suggestionCache)
        view.suggestionCacheName = "other"
        assertNotSame("a new name replaces the store", mirror, view.suggestionCache)
        view.useMirroredSuggestionCache(mirror)
        assertSame(mirror, view.suggestionCache)
        view.useMirroredSuggestionCache(null)
        val builtIn = view.suggestionCache as CYLSearchSuggestionStore
        assertEquals("other", builtIn.name)
        view.useMirroredSuggestionCache(null)
        assertSame("a built-in store stays", builtIn, view.suggestionCache)
    }

    @Test
    fun theBuiltInStoreIsPublic() {
        assertNull(CYLSearchResources.suggestionCache(activity, CYLSearchSuggestionCachePolicy.None, "screen"))
        val first = CYLSearchResources.suggestionCache(activity, CYLSearchSuggestionCachePolicy.UserDefaults, "screen")!!
        var changes = 0
        val stop = CYLSearchResources.observeHistoryDidChange(first) { changes++ }
        val second = CYLSearchResources.suggestionCache(activity, CYLSearchSuggestionCachePolicy.UserDefaults, "screen")!!
        second.removeAllQueries()
        second.addQuery("apple")
        stop()
        assertEquals(listOf("apple"), first.cachedQueries())
        assertEquals(2, changes)
    }

    @Test
    fun anImageComesAsPNGDataAndPoliciesByName() {
        val data = CYLSearchResources.imagePNGData(activity, "CYLSearchNoResults")
        assertNotNull(data)
        assertEquals(listOf(0x89, 0x50, 0x4E, 0x47), data!!.take(4).map { it.toInt() and 0xFF })
        assertNotNull(BitmapFactory.decodeByteArray(data, 0, data.size))
        assertNull(CYLSearchResources.imagePNGData(activity, "CYLSearchMissing"))
        assertEquals(CYLSearchSuggestionCachePolicy.UserDefaults,
            CYLSearchSuggestionCachePolicy.named("userDefaults", CYLSearchSuggestionCachePolicy.None))
        assertEquals(CYLSearchSuggestionCachePolicy.Database,
            CYLSearchSuggestionCachePolicy.named("?", CYLSearchSuggestionCachePolicy.Database))
    }
}
