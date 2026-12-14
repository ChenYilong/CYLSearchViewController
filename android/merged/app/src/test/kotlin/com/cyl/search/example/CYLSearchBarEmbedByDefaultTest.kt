package com.cyl.search.example

import android.view.View
import com.cyl.search.CYLSearchBarMode
import com.cyl.search.CYLSearchBarView
import android.view.ViewGroup
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.ScrollView
import androidx.appcompat.app.AppCompatActivity
import androidx.appcompat.widget.Toolbar
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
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
 * The default of `CYLSearchBarView.embedsInNavigationBar` (iOS `embedsInNavigationBar`, true by default): a bar placed
 * directly in an activity's page moves into the toolbar when it is attached.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CYLSearchBarEmbedByDefaultTest {

    private val activity: AppCompatActivity = Robolectric.buildActivity(AppCompatActivity::class.java).setup().get()

    private fun idle() = shadowOf(android.os.Looper.getMainLooper()).idle()

    private fun page(vararg children: View): LinearLayout = LinearLayout(activity).apply {
        orientation = LinearLayout.VERTICAL
        children.forEach { addView(it, LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT)) }
    }

    private fun show(root: View) {
        activity.setContentView(root)
        idle()
    }

    @Test
    fun isTrueByDefaultAndFalseWhenSet() {
        val bar = CYLSearchBarView(activity)
        assertTrue(bar.embedsInNavigationBar)
        bar.embedsInNavigationBar = false
        assertFalse(bar.embedsInNavigationBar)
    }

    @Test
    fun aBarDirectlyInThePageMovesIntoAToolbarAndTheContentStaysBelowIt() {
        val bar = CYLSearchBarView(activity)
        val label = View(activity)
        val page = page(bar, label)

        show(page)

        assertTrue("the bar is embedded", bar.embedsInToolbar)
        val toolbar = bar.parent as Toolbar
        assertSame("the toolbar is at the top of the page", page, toolbar.parent)
        assertEquals(0, page.indexOfChild(toolbar))
        assertTrue("the content is after the toolbar", page.indexOfChild(label) > page.indexOfChild(toolbar))
    }

    @Test
    fun falseKeepsTheBarWhereItIs() {
        val bar = CYLSearchBarView(activity).apply { embedsInNavigationBar = false }
        val page = page(bar, View(activity))

        show(page)

        assertFalse(bar.embedsInToolbar)
        assertSame(page, bar.parent)
    }

    @Test
    fun theMultiSearchFieldIsNotMoved() {
        val bar = CYLSearchBarView(activity).apply { mode = CYLSearchBarMode.Multiple }
        val page = page(bar)

        show(page)

        assertFalse(bar.embedsInToolbar)
        assertSame(page, bar.parent)
    }

    @Test
    fun aBarInAScrollContainerOrANestedContainerIsNotMoved() {
        val inScroll = CYLSearchBarView(activity)
        val scroll = ScrollView(activity).apply { addView(inScroll) }
        val nestedBar = CYLSearchBarView(activity)
        val nested = FrameLayout(activity).apply { addView(nestedBar) }

        show(page(scroll, nested))

        assertFalse(inScroll.embedsInToolbar)
        assertFalse(nestedBar.embedsInToolbar)
        assertSame(scroll, inScroll.parent)
        assertSame(nested, nestedBar.parent)
    }

    @Test
    fun aBarAlreadyInAToolbarStaysThere() {
        val toolbar = Toolbar(activity)
        val bar = CYLSearchBarView(activity)
        bar.embedInToolbar(toolbar)

        show(page(toolbar))

        assertSame(toolbar, bar.parent)
        assertNull((toolbar.parent.parent as? ViewGroup)?.findViewById<View>(-1))
    }
}
