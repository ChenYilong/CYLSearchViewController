package com.cyl.search

import android.app.Activity
import android.view.KeyEvent
import android.view.inputmethod.EditorInfo
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/**
 * A hardware Enter in the text field of `CYLSearchBarView` submits once: the key down submits, the key up does not
 * (both reach the editor action listener with the action `IME_NULL`, which is also `IME_ACTION_UNSPECIFIED`).
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CYLSearchBarHardwareEnterTest {

    private val activity: Activity = Robolectric.buildActivity(Activity::class.java).setup().get()

    private class Recorder : CYLSearchBarViewDelegate {
        var searched = 0
        override fun searchBarViewSearchButtonClicked(searchBarView: CYLSearchBarView) { searched++ }
    }

    private fun pressEnter(bar: CYLSearchBarView) {
        bar.textField.dispatchKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_ENTER))
        bar.textField.dispatchKeyEvent(KeyEvent(KeyEvent.ACTION_UP, KeyEvent.KEYCODE_ENTER))
    }

    @Test
    fun theKeyDownSubmitsAndTheKeyUpIsConsumed() {
        val unspecified = EditorInfo.IME_ACTION_UNSPECIFIED
        assertEquals(CYL_SEARCH_EDITOR_ACTION_SUBMIT, cylSearchEditorAction(EditorInfo.IME_NULL, unspecified, true, true, true))
        assertEquals(CYL_SEARCH_EDITOR_ACTION_CONSUME, cylSearchEditorAction(EditorInfo.IME_NULL, unspecified, true, true, false))
        assertEquals(CYL_SEARCH_EDITOR_ACTION_CONSUME, cylSearchEditorAction(EditorInfo.IME_NULL, EditorInfo.IME_ACTION_SEARCH, true, true, false))
    }

    @Test
    fun anotherKeyIsIgnoredAlsoWhenTheReturnKeyIsUnspecified() {
        assertEquals(CYL_SEARCH_EDITOR_ACTION_IGNORE,
            cylSearchEditorAction(EditorInfo.IME_NULL, EditorInfo.IME_ACTION_UNSPECIFIED, true, false, true))
    }

    @Test
    fun theActionKeyOfTheKeyboardSubmitsForTheReturnKeyAndForSearch() {
        assertEquals(CYL_SEARCH_EDITOR_ACTION_SUBMIT, cylSearchEditorAction(EditorInfo.IME_ACTION_GO, EditorInfo.IME_ACTION_GO, false, false, false))
        assertEquals(CYL_SEARCH_EDITOR_ACTION_SUBMIT, cylSearchEditorAction(EditorInfo.IME_ACTION_SEARCH, EditorInfo.IME_ACTION_GO, false, false, false))
        assertEquals(CYL_SEARCH_EDITOR_ACTION_IGNORE, cylSearchEditorAction(EditorInfo.IME_ACTION_NEXT, EditorInfo.IME_ACTION_GO, false, false, false))
    }

    @Test
    fun oneHardwareEnterSubmitsOnceWithTheDefaultReturnKey() {
        val bar = CYLSearchBarView(activity)
        activity.setContentView(bar)
        val recorder = Recorder()
        bar.delegate = recorder
        bar.text = "example.com"
        pressEnter(bar)
        assertEquals(1, recorder.searched)
    }

    @Test
    fun oneHardwareEnterSubmitsOnceWithAnUnspecifiedReturnKey() {
        val bar = CYLSearchBarView(activity)
        activity.setContentView(bar)
        val recorder = Recorder()
        bar.delegate = recorder
        bar.returnKeyType = EditorInfo.IME_ACTION_UNSPECIFIED
        bar.text = "example.com"
        pressEnter(bar)
        assertEquals(1, recorder.searched)
        pressEnter(bar)
        assertEquals(2, recorder.searched)
    }
}
