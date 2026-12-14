package com.cyl.search

import android.app.Activity
import android.view.ViewGroup
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/**
 * The search button is always at the end of the field: the clear button sits before the accessories (the search button is the
 * last view of them), never after it.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CYLSearchBarSearchButtonLastTest {

    private val activity: Activity = Robolectric.buildActivity(Activity::class.java).setup().get().also {
        it.setTheme(androidx.appcompat.R.style.Theme_AppCompat_Light)
    }

    private fun field(bar: CYLSearchBarView, name: String): Any =
        CYLSearchBarView::class.java.getDeclaredField(name).apply { isAccessible = true }.get(bar)!!

    @Test
    fun theClearButtonIsBeforeTheAccessoriesWhichEndWithTheSearchButton() {
        val bar = CYLSearchBarView(activity)
        val fieldView = field(bar, "fieldView") as ViewGroup
        val clear = field(bar, "clearButton") as android.view.View
        val accessories = field(bar, "accessoryContainer") as ViewGroup

        assertTrue(fieldView.indexOfChild(clear) >= 0)
        assertTrue(fieldView.indexOfChild(clear) < fieldView.indexOfChild(accessories))
        assertEquals(fieldView.childCount - 1, fieldView.indexOfChild(accessories))
    }
}
