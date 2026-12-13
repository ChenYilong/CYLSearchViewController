package com.cyl.search

import android.app.Activity
import android.text.InputType
import android.view.View
import android.view.ViewGroup
import android.view.inputmethod.EditorInfo
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/**
 * The URL field of `CYLSearchBarView` (docs/web-view-support.md): `applyURLFieldInput()`, `selectsAllOnFocus`, and the loading
 * state `isLoading` with its stop button and `searchBarViewStopButtonClicked`.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CYLSearchBarURLFieldTest {

    private val activity: Activity = Robolectric.buildActivity(Activity::class.java).setup().get()

    private class Recorder : CYLSearchBarViewDelegate {
        var searched = 0
        var stopped = 0
        override fun searchBarViewSearchButtonClicked(searchBarView: CYLSearchBarView) { searched++ }
        override fun searchBarViewStopButtonClicked(searchBarView: CYLSearchBarView) { stopped++ }
    }

    private fun find(view: View, tag: String): View? {
        if (view.tag == tag) return view
        if (view is ViewGroup) for (index in 0 until view.childCount) find(view.getChildAt(index), tag)?.let { return it }
        return null
    }

    private fun button(bar: CYLSearchBarView): View? = find(bar, "CYLSearchBarSearchButton")

    @Test
    fun aNewBarIsNoURLField() {
        val bar = CYLSearchBarView(activity)
        assertFalse(bar.isLoading)
        assertFalse(bar.selectsAllOnFocus)
        assertEquals(InputType.TYPE_CLASS_TEXT, bar.keyboardType)
        assertEquals(EditorInfo.IME_ACTION_SEARCH, bar.returnKeyType)
        assertEquals(CYLTextAutocapitalizationType.Sentences, bar.autocapitalizationType)
        assertFalse(bar.showsCancelButtonWhenEditing)
        assertEquals("Search", bar.searchButtonItem.title)
    }

    @Test
    fun theURLFieldPresetSetsTheInputBehaviour() {
        val bar = CYLSearchBarView(activity)
        bar.applyURLFieldInput()
        assertEquals(InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_VARIATION_URI, bar.keyboardType)
        assertEquals(CYLTextAutocapitalizationType.None, bar.autocapitalizationType)
        assertEquals(CYLTextAutocorrectionType.No, bar.autocorrectionType)
        assertEquals(EditorInfo.IME_ACTION_GO, bar.returnKeyType)
        assertTrue(bar.selectsAllOnFocus)
        assertTrue(bar.showsCancelButtonWhenEditing)
        val type = bar.textField.inputType
        assertEquals(InputType.TYPE_TEXT_VARIATION_URI, type and InputType.TYPE_MASK_VARIATION)
        assertEquals("no capitalization", 0, type and (InputType.TYPE_TEXT_FLAG_CAP_SENTENCES or InputType.TYPE_TEXT_FLAG_CAP_WORDS or InputType.TYPE_TEXT_FLAG_CAP_CHARACTERS))
        assertTrue("no suggestions", type and InputType.TYPE_TEXT_FLAG_NO_SUGGESTIONS != 0)
        assertEquals(EditorInfo.IME_ACTION_GO, bar.textField.imeOptions and EditorInfo.IME_MASK_ACTION)
    }

    @Test
    fun theURLFieldPresetKeepsTheLook() {
        val bar = CYLSearchBarView(activity)
        bar.applyPreset(CYLSearchBarPreset.NavigationField)
        val radius = bar.fieldCornerRadius
        val style = bar.searchBarStyle
        bar.applyURLFieldInput()
        assertEquals(radius, bar.fieldCornerRadius, 0f)
        assertEquals(style, bar.searchBarStyle)
        assertNull("the navigation field has no magnifier", bar.searchIcon)
    }

    @Test
    fun focusSelectsTheWholeAddress() {
        val bar = CYLSearchBarView(activity)
        activity.setContentView(bar)
        bar.selectsAllOnFocus = true
        bar.text = "https://example.com/"
        bar.textField.requestFocus()
        assertEquals(0, bar.textField.selectionStart)
        assertEquals("https://example.com/".length, bar.textField.selectionEnd)
    }

    @Test
    fun loadingTurnsTheSearchButtonIntoAStopButton() {
        val bar = CYLSearchBarView(activity)
        val search = bar.searchButtonItem.image
        bar.isLoading = true
        val item = bar.searchButtonItem
        assertEquals("the TalkBack label", "Stop", item.title)
        assertEquals(CYLSearchBarItemStyle.Icon, item.style)
        assertNotNull(item.image)
        assertFalse("another icon than the magnifier", item.image === search)
        assertEquals("the identifier survives", "CYLSearchBarSearchButton", item.itemAccessibilityIdentifier)
        assertNotNull("one button, in the same place", button(bar))
        bar.isLoading = false
        assertEquals("Search", bar.searchButtonItem.title)
    }

    @Test
    fun theTextStyleSaysStop() {
        val bar = CYLSearchBarView(activity)
        bar.searchButtonStyle = CYLSearchBarSearchButtonStyle.Text
        bar.searchButtonTitle = "Go"
        bar.isLoading = true
        assertEquals(CYLSearchBarItemStyle.Text, bar.searchButtonItem.style)
        assertEquals("Stop", bar.searchButtonItem.title)
        bar.isLoading = false
        assertEquals("Go", bar.searchButtonItem.title)
    }

    @Test
    fun aTapWhileLoadingReportsStopAndNothingElse() {
        val bar = CYLSearchBarView(activity)
        val recorder = Recorder()
        bar.delegate = recorder
        var handled = 0
        bar.searchButtonHandler = { handled++ }
        bar.text = "https://example.com/"
        bar.isLoading = true
        button(bar)!!.performClick()
        assertEquals(1, recorder.stopped)
        assertEquals("no search", 0, recorder.searched)
        assertEquals("the search handler is not called", 0, handled)
        bar.isLoading = false
        button(bar)!!.performClick()
        assertEquals(1, recorder.stopped)
        assertEquals(1, handled)
    }

    @Test
    fun aBarWithoutTheSearchButtonShowsNoStopButton() {
        val bar = CYLSearchBarView(activity)
        bar.showsSearchButton = false
        bar.isLoading = true
        assertNull(button(bar))
    }
}
