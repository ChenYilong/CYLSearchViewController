package com.cyl.search

import android.app.Activity
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.widget.FrameLayout
import com.cyl.classifymenu.CYLIndexPath
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/**
 * The reserved "Text that you copied" tag (docs/url-field-search-and-clipboard.md, items 3 and 4).
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CYLSearchCopiedTextTest {

    private val activity: Activity = Robolectric.buildActivity(Activity::class.java).setup().get()
    private val clipboard = activity.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager

    @Test
    fun theTagShowsOnlyWhenEnabledAndTheClipboardHasText() {
        assertTrue(CYLSearchCopiedText.shouldShow(hasText = true, enabled = true))
        assertFalse(CYLSearchCopiedText.shouldShow(hasText = false, enabled = true))
        assertFalse(CYLSearchCopiedText.shouldShow(hasText = true, enabled = false))
        assertFalse(CYLSearchCopiedText.shouldShow(hasText = false, enabled = false))
    }

    @Test
    fun theTextIsTrimmedAndBlankIsNothing() {
        assertEquals("kotlin", CYLSearchCopiedText.normalized("  kotlin \n"))
        assertNull(CYLSearchCopiedText.normalized("  \n"))
        assertNull(CYLSearchCopiedText.normalized(""))
        assertNull(CYLSearchCopiedText.normalized(null))
    }

    private fun searchView(): CYLSearchView {
        val host = FrameLayout(activity)
        activity.setContentView(host)
        return CYLSearchView(activity).also {
            it.suggestionCachePolicy = CYLSearchSuggestionCachePolicy.None
            it.suggestionStyle = CYLSearchSuggestionStyle.Tags
            it.suggestions = listOf("Android", "Kotlin")
            it.showsSuggestionsForEmptyQuery = true
            it.installInView(host)
            it.showSearch(false)
        }
    }

    private fun titles(view: CYLSearchView): List<String> {
        val source = view.suggestionsTagView.menuDataSource!!
        return List(source.menuNumberOfItemsInSection(0)) { source.menuTitleForItemAtIndexPath(CYLIndexPath(it, 0)) }
    }

    @Test
    fun theTagIsAbsentByDefaultAndPresentWhenEnabledWithTextOnTheClipboard() {
        clipboard.setPrimaryClip(ClipData.newPlainText("copied", "hello"))
        val view = searchView()
        assertFalse("off by default", view.showsCopiedTextTag)
        assertEquals(listOf("Android", "Kotlin"), titles(view))
        view.showsCopiedTextTag = true
        assertEquals(listOf("Text that you copied", "Android", "Kotlin"), titles(view))
        clipboard.clearPrimaryClip()
        view.showSuggestions()
        assertEquals("no text, no tag", listOf("Android", "Kotlin"), titles(view))
    }

    @Test
    fun theTagStandsAloneWithoutHistoryOrSuggestions() {
        clipboard.setPrimaryClip(ClipData.newPlainText("copied", "hello"))
        val view = searchView()
        view.suggestions = emptyList()
        view.showsCopiedTextTag = true
        view.showSuggestions()
        assertEquals(listOf("Text that you copied"), titles(view))
        assertEquals(android.view.View.VISIBLE, view.suggestionsTagView.visibility)
        view.showsCopiedTextTag = false
        view.showSuggestions()
        assertEquals(android.view.View.GONE, view.suggestionsTagView.visibility)
    }

    @Test
    fun aTapReadsTheClipAndPutsItInTheField() {
        clipboard.setPrimaryClip(ClipData.newPlainText("copied", "  hello world "))
        val view = searchView()
        view.showsCopiedTextTag = true
        view.suggestionsTagView.tagClickHandler!!.invoke(0, com.cyl.classifymenu.CYLTag(0, "Text that you copied", null as Int?))
        assertEquals("hello world", view.searchBarView.text)
    }
}
