package com.cyl.search.example

import android.view.View
import android.view.ViewGroup
import android.widget.TextView
import androidx.appcompat.app.AppCompatActivity
import androidx.recyclerview.widget.RecyclerView
import com.cyl.search.CYLSearchBarView
import com.cyl.search.CYLSearchResources
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/**
 * The "Bottom search bar" page (iOS `CYLSearchBottomBarDemoViewController`): typing filters the rows and the round button
 * reverses them.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CYLSearchBottomBarDemoTest {

    private val activity: AppCompatActivity = Robolectric.buildActivity(AppCompatActivity::class.java).setup().get()

    private inline fun <reified T : View> find(view: View, noinline match: (T) -> Boolean = { true }): T? {
        val pending = ArrayDeque(listOf(view))
        while (pending.isNotEmpty()) {
            val next = pending.removeFirst()
            if (next is T && match(next)) return next
            if (next is ViewGroup) for (i in 0 until next.childCount) pending.add(next.getChildAt(i))
        }
        return null
    }

    @Test
    fun theReverseButtonAndATypedQueryChangeTheRows() {
        val container = android.widget.FrameLayout(activity).apply { id = View.generateViewId() }
        activity.setContentView(container, ViewGroup.LayoutParams(1080, 1920))
        val fragment = CYLSearchBottomBarDemoFragment()
        activity.supportFragmentManager.beginTransaction().add(container.id, fragment).commitNow()
        val root = fragment.requireView()
        val list = find<RecyclerView>(root)!!
        val bar = find<CYLSearchBarView>(root)!!
        fun row(number: Int) = CYLSearchResources.localizedString(activity, "sample.result").format(number)
        fun rows(): List<String> {
            val adapter = list.adapter!!
            val holder = adapter.createViewHolder(list, 0)
            return (0 until adapter.itemCount).map {
                adapter.onBindViewHolder(holder, it)
                (holder.itemView as TextView).text.toString()
            }
        }
        assertEquals((1..30).map(::row), rows())
        val reverse = activity.getString(R.string.example_bottom_bar_reverse)
        find<View>(root) { it.contentDescription == reverse }!!.performClick()
        assertEquals((30 downTo 1).map(::row), rows())
        bar.textField.setText(row(2))
        assertEquals(((29 downTo 20) + 2).map(::row), rows())
    }
}
