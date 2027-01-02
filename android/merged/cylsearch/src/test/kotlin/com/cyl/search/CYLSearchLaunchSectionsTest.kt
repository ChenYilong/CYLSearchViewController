package com.cyl.search

import android.os.Looper
import android.os.Parcelable
import android.util.SparseArray
import android.view.View
import android.widget.FrameLayout
import androidx.activity.ComponentActivity
import com.cyl.classifymenu.CYLIndexPath
import com.cyl.classifymenu.CYLMenuStyle
import com.cyl.classifymenu.CYLTagBackgroundStyle
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertSame
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

/**
 * What a second-level address page needs from the search view (docs/web-view-support.md, 2026-12-13): the built-in launch
 * view with the history and the suggestions as two sections, a launch view that stays over a text until the person
 * changes it, the completed address in a URL field's history, and the default look of the core's own tag lists.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CYLSearchLaunchSectionsTest {

    private val activity: ComponentActivity = Robolectric.buildActivity(ComponentActivity::class.java).setup().get()
    private val host = FrameLayout(activity)
    private val selected = mutableListOf<Pair<String, Int>>()
    private val submitted = mutableListOf<String>()

    private val delegate = object : CYLSearchViewDelegate {
        override fun searchViewDidSelectSuggestion(searchView: CYLSearchView, suggestion: String, index: Int) {
            selected.add(suggestion to index)
        }

        override fun searchViewDidSubmitText(searchView: CYLSearchView, text: String): Boolean {
            submitted.add(text)
            return true
        }
    }

    @Before
    fun prepare() {
        activity.setContentView(host)
    }

    private fun searchView(cacheName: String): CYLSearchView = CYLSearchView(activity).also {
        it.suggestionCacheName = cacheName
        it.suggestionCache!!.removeAllQueries()
        it.delegate = delegate
        it.installInView(host)
    }

    private fun sections(view: CYLSearchView): List<Pair<String, List<String>>> {
        val source = view.launchTagView.menuDataSource!!
        return List(source.numberOfSectionsInMenu()) { section ->
            source.menuTitleForSection(section) to
                List(source.menuNumberOfItemsInSection(section)) { source.menuTitleForItemAtIndexPath(CYLIndexPath(it, section)) }
        }
    }

    // 1. Two sections

    @Test
    fun theLaunchViewListsTheHistoryAndTheSuggestionsAsTwoSections() {
        val view = searchView("CYLTestLaunchSections")
        assertFalse("off by default", view.showsHistoryAndSuggestionsLaunchView)
        view.suggestions = listOf("Android", "Kotlin", "Swift")
        view.showsHistoryAndSuggestionsLaunchView = true
        assertSame("the tag list is the launch view", view.launchTagView, view.launchView)
        view.showSearch(false)
        assertEquals("no history yet: the suggestions alone", listOf("Popular searches" to listOf("Android", "Kotlin", "Swift")), sections(view))
        assertFalse(view.launchTagView.menuDataSource!!.menuShowsClearButtonForSection(0))
        assertEquals(View.VISIBLE, view.launchTagView.visibility)

        view.setQuery("Flutter", true)
        view.setQuery("Kotlin", true)
        view.setQuery("", false)
        assertEquals(
            "the history, newest first, then every suggestion",
            listOf("Recent searches" to listOf("Kotlin", "Flutter"), "Popular searches" to listOf("Android", "Kotlin", "Swift")),
            sections(view),
        )
        assertTrue("the history has the list's clear button", view.launchTagView.menuDataSource!!.menuShowsClearButtonForSection(0))
        assertFalse(view.launchTagView.menuDataSource!!.menuShowsClearButtonForSection(1))
        assertEquals("one header: the list's own", View.GONE, view.suggestionCacheHeaderView.visibility)
        assertEquals("one list", View.GONE, view.suggestionsTagView.visibility)
        assertNull("no placeholder beside it", view.emptySuggestionsView?.takeIf { it.visibility == View.VISIBLE })

        view.suggestionCacheTitleLabel.text = "Recent"
        view.suggestionsSectionTitle = "Popular"
        assertEquals(listOf("Recent", "Popular"), sections(view).map { it.first })

        view.launchTagView.menuDelegate!!.menuDidTapClearButtonInSection(view.launchTagView, 0)
        assertTrue("the clear button clears the cache", view.suggestionCache!!.cachedQueries().isEmpty())
        assertEquals(listOf("Popular" to listOf("Android", "Kotlin", "Swift")), sections(view))

        view.suggestions = emptyList()
        assertEquals("nothing to list: no launch view", View.GONE, view.launchTagView.visibility)
    }

    @Test
    fun aTappedTagOfTheLaunchViewIsASelectedSuggestion() {
        val view = searchView("CYLTestLaunchTap")
        view.suggestions = listOf("Android", "Kotlin")
        view.showsHistoryAndSuggestionsLaunchView = true
        view.closesOnSubmit = false
        view.showSearch(false)
        view.setQuery("Swift", true)
        view.setQuery("", false)
        submitted.clear()

        view.launchTagView.menuDelegate!!.menuDidSelectItemAtIndexPath(view.launchTagView, CYLIndexPath(1, 1))
        assertEquals("the index counts through the sections", listOf("Kotlin" to 2), selected)
        assertEquals("Kotlin", view.query)
        assertTrue("not submitted by default", submitted.isEmpty())
        assertEquals("the text changed: the launch view is gone", View.GONE, view.launchTagView.visibility)

        view.setQuery("", false)
        view.submitsOnSuggestionSelection = true
        view.launchTagView.menuDelegate!!.menuDidSelectItemAtIndexPath(view.launchTagView, CYLIndexPath(0, 0))
        assertEquals(listOf("Swift"), submitted)
    }

    @Test
    fun anotherLaunchViewTurnsTheSectionsOff() {
        val view = searchView("CYLTestLaunchOff")
        view.suggestions = listOf("Android")
        view.showsSuggestionsLaunchView = true
        view.showsHistoryAndSuggestionsLaunchView = true
        assertFalse("it replaces the built-in launch view of one list", view.showsSuggestionsLaunchView)

        val own = View(activity)
        view.launchView = own
        assertFalse("a launch view of the app replaces it", view.showsHistoryAndSuggestionsLaunchView)
        assertNull(view.launchTagView.parent)

        view.showsHistoryAndSuggestionsLaunchView = true
        assertNull("and it replaces a launch view of the app", own.parent)
        view.showsSuggestionsLaunchView = true
        assertFalse(view.showsHistoryAndSuggestionsLaunchView)
        assertNull(view.launchView)

        view.showsHistoryAndSuggestionsLaunchView = true
        view.showsHistoryAndSuggestionsLaunchView = false
        assertNull(view.launchView)
    }

    // 2. The launch view over a text

    @Test
    fun theLaunchViewStaysOverATextUntilThePersonChangesIt() {
        val view = searchView("CYLTestLaunchText")
        view.suggestions = listOf("https://example.com")
        view.showsHistoryAndSuggestionsLaunchView = true
        assertFalse("off by default", view.showsLaunchViewUntilTextChanges)
        view.setQuery("https://github.com", false)
        view.showSearch(false)
        assertEquals("by default a text hides the launch view", View.GONE, view.launchTagView.visibility)
        view.closeSearch(false)

        view.showsLaunchViewUntilTextChanges = true
        view.searchBarView.applyURLFieldInput()
        view.setQuery("https://github.com", false)
        view.showSearch(false)
        assertEquals("the text is in the field", "https://github.com", view.query)
        assertEquals("and the launch view shows", View.VISIBLE, view.launchTagView.visibility)
        assertEquals(View.GONE, view.suggestionsTagView.visibility)

        view.searchBarView.textField.setText("https://g")
        assertEquals("typing ends it", View.GONE, view.launchTagView.visibility)
        view.searchBarView.textField.setText("")
        assertEquals("an empty field shows it, as always", View.VISIBLE, view.launchTagView.visibility)
        view.searchBarView.textField.setText("https://github.com")
        assertEquals("the same text typed is still a change", View.GONE, view.launchTagView.visibility)

        view.closeSearch(false)
        view.setQuery("https://github.com", false)
        view.showSearch(false)
        assertEquals("each opening starts again", View.VISIBLE, view.launchTagView.visibility)
    }

    @Test
    fun aLaunchViewOfTheAppStaysOverATextTooAndKeepsTheResultsAway() {
        val view = searchView("CYLTestLaunchOwn")
        val own = View(activity)
        view.launchView = own
        view.showsLaunchViewUntilTextChanges = true
        view.resultsDataSource = object : CYLSearchViewDataSource {
            override fun searchViewResultsForQuery(searchView: CYLSearchView, query: String): List<Any> = listOf("row")
            override fun searchViewConfigureResultCell(searchView: CYLSearchView, cell: CYLSearchSuggestionCell, result: Any) = Unit
        }
        view.setQuery("row", false)
        view.showSearch(false)
        assertEquals(View.VISIBLE, own.visibility)
        assertFalse("no results under the launch view", view.resultsTableView.isShown)
        view.searchBarView.textField.setText("ro")
        assertEquals(View.GONE, own.visibility)
        assertTrue(view.resultsTableView.isShown)
    }

    @Test
    fun theNoResultsTextWaitsForTheLaunchViewToGo() {
        val view = searchView("CYLTestLaunchNoResults")
        val own = View(activity)
        view.launchView = own
        view.showsLaunchViewUntilTextChanges = true
        view.noResultsText = "Nothing found"
        view.setQuery("https://github.com", false)
        view.showSearch(false)
        assertEquals(View.VISIBLE, own.visibility)
        assertFalse("no empty view over the launch view", view.isEmptyViewShowing)
        view.searchBarView.textField.setText("https://g")
        assertEquals(View.GONE, own.visibility)
        assertTrue("typed and nothing matches: the empty view", view.isEmptyViewShowing)
    }

    @Test
    fun aRestoredSearchPageKeepsThatTheTextWasChanged() {
        for (typed in listOf(true, false)) {
            val view = searchView("CYLTestLaunchRestore")
            val own = View(activity)
            view.launchView = own
            view.showsLaunchViewUntilTextChanges = true
            view.setQuery("https://github.com", false)
            view.showSearch(false)
            if (typed) view.searchBarView.textField.setText("https://g")
            view.id = View.generateViewId()
            val saved = SparseArray<Parcelable>()
            view.saveHierarchyState(saved)

            val restored = searchView("CYLTestLaunchRestore")
            val restoredOwn = View(activity)
            restored.launchView = restoredOwn
            restored.showsLaunchViewUntilTextChanges = true
            restored.id = view.id
            restored.suggestions = listOf("https://github.com")
            restored.restoreHierarchyState(saved)
            shadowOf(Looper.getMainLooper()).idle()
            assertEquals(if (typed) View.GONE else View.VISIBLE, restoredOwn.visibility)
            assertEquals("the suggestions of a typed text", typed, restored.suggestionsTagView.isShown)
        }
    }

    // 3. The history of a URL field

    @Test
    fun aURLFieldRecordsTheCompletedAddress() {
        val view = searchView("CYLTestURLHistory")
        assertFalse("off by default", view.searchBarView.isURLField)
        view.showSearch(false)
        view.setQuery("localhost:8765/tall.html", true)
        assertEquals("a search field records the text as typed", listOf("localhost:8765/tall.html"), view.suggestionCache!!.cachedQueries())
        view.suggestionCache!!.removeAllQueries()
        submitted.clear()

        view.searchBarView.applyURLFieldInput()
        assertTrue(view.searchBarView.isURLField)
        view.setQuery("localhost:8765/tall.html", true)
        view.setQuery(" example.com ", true)
        view.setQuery("https://example.com", true)
        assertEquals(
            "the completed address, once",
            listOf("https://example.com", "http://localhost:8765/tall.html"),
            view.suggestionCache!!.cachedQueries(),
        )
        assertEquals("the delegate gets the text as typed", listOf("localhost:8765/tall.html", " example.com ", "https://example.com"), submitted)

        view.searchBarView.isURLField = false
        view.setQuery("cats", true)
        assertEquals("cats", view.suggestionCache!!.cachedQueries().first())
    }

    // 4. The look of the tag lists

    @Test
    fun theTagListsStartWithTheDefaultStyleAndLiquidGlass() {
        val view = searchView("CYLTestTagLook")
        val untouched = CYLMenuStyle.defaultStyle()
        for (list in listOf(view.suggestionsTagView, view.launchTagView)) {
            val style = list.style!!
            assertEquals(CYLTagBackgroundStyle.CYLTagBackgroundStyleLiquidGlass, style.backgroundStyle)
            assertEquals(CYLTagBackgroundStyle.CYLTagBackgroundStyleLiquidGlass, style.sectionBackgroundStyle)
            assertEquals("nothing else differs from the tag list's default", untouched.itemHeight, style.itemHeight, 0f)
            assertEquals(untouched.interitemSpacing, style.interitemSpacing, 0f)
            assertEquals(untouched.lineSpacing, style.lineSpacing, 0f)
            assertEquals(untouched.sectionInsets, style.sectionInsets)
            assertEquals(untouched.isHeaderHeightSet, style.isHeaderHeightSet)
            assertEquals("the page draws the background", android.graphics.Color.TRANSPARENT, style.backgroundColor)
        }
    }

    @Test
    fun aStyleOfTheAppStays() {
        val view = searchView("CYLTestTagLookOwn")
        view.suggestions = listOf("Android", "Kotlin")
        view.suggestionsTagView.style = CYLMenuStyle.defaultStyle().apply { itemHeight = 40f }
        view.showsHistoryAndSuggestionsLaunchView = true
        view.launchTagView.style = CYLMenuStyle.defaultStyle().apply { itemHeight = 41f }
        view.showSearch(false)
        view.searchBarView.textField.setText("o")
        view.searchBarView.textField.setText("")
        view.closeSearch(false)
        view.showSearch(false)
        assertEquals(CYLTagBackgroundStyle.CYLTagBackgroundStyleFlat, view.suggestionsTagView.style!!.backgroundStyle)
        assertEquals(40f, view.suggestionsTagView.style!!.itemHeight, 0f)
        assertEquals(CYLTagBackgroundStyle.CYLTagBackgroundStyleFlat, view.launchTagView.style!!.backgroundStyle)
        assertEquals(41f, view.launchTagView.style!!.itemHeight, 0f)
    }
}
