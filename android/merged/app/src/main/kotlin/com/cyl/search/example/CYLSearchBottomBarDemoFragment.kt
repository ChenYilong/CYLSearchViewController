package com.cyl.search.example

import android.content.Context
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.widget.FrameLayout
import android.widget.TextView
import androidx.core.content.ContextCompat
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView
import com.cyl.search.CYLSearchBarView
import com.cyl.search.CYLSearchBarViewDelegate
import com.cyl.search.CYLSearchResources
import com.cyl.search.bottombar.CYLTabBarBottomSearchBar
import com.cyl.tabbar.cyl_tabBarController

/**
 * A list searched by a BottomSearchBar, with a round button that reverses the order (iOS
 * `CYLSearchBottomBarDemoViewController`, docs/bottom-search-bar.md).
 */
class CYLSearchBottomBarDemoFragment : CYLExamplePage() {

    private var items: List<String> = emptyList()
    private var shown: List<String> = emptyList()
    private var reversed = false

    override fun pageTitle(context: Context) = context.getString(R.string.example_bottom_bar)

    // The bottom search bar places itself above the tab bar and pads this list.
    override val listsEndAboveTabBar = false

    override fun createContent(context: Context): View {
        items = (1..30).map { CYLSearchResources.localizedString(context, "sample.result").format(it) }
        val list = RecyclerView(context)
        list.layoutManager = LinearLayoutManager(context)
        val bar = CYLTabBarBottomSearchBar.create(context, CYLSearchResources.localizedString(context, "search.placeholder"))
        val adapter = object : RecyclerView.Adapter<RecyclerView.ViewHolder>() {
            override fun getItemCount() = shown.size

            override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): RecyclerView.ViewHolder {
                val density = parent.resources.displayMetrics.density
                return object : RecyclerView.ViewHolder(TextView(parent.context).apply {
                    setTextSize(TypedValue.COMPLEX_UNIT_SP, 17f)
                    gravity = Gravity.CENTER_VERTICAL
                    minHeight = (56 * density).toInt()
                    setPadding((16 * density).toInt(), 0, (16 * density).toInt(), 0)
                    layoutParams = RecyclerView.LayoutParams(RecyclerView.LayoutParams.MATCH_PARENT, RecyclerView.LayoutParams.WRAP_CONTENT)
                }) {}
            }

            override fun onBindViewHolder(holder: RecyclerView.ViewHolder, position: Int) {
                (holder.itemView as TextView).text = shown[position]
            }
        }
        fun reload() {
            val query = bar.text.orEmpty()
            val found = if (query.isEmpty()) items else items.filter { it.contains(query, ignoreCase = true) }
            shown = if (reversed) found.reversed() else found
            adapter.notifyDataSetChanged()
        }
        list.adapter = adapter
        bar.navigationImage = ContextCompat.getDrawable(context, R.drawable.cyl_demo_slider_horizontal)
        bar.navigationAccessibilityLabel = context.getString(R.string.example_bottom_bar_reverse)
        bar.navigationHandler = {
            reversed = !reversed
            reload()
        }
        bar.delegate = object : CYLSearchBarViewDelegate {
            override fun searchBarViewTextDidChange(searchBarView: CYLSearchBarView, text: String) = reload()
        }
        reload()
        // An opaque page, so the fade into the page color shows.
        val page = FrameLayout(context).apply {
            val value = TypedValue()
            context.theme.resolveAttribute(android.R.attr.colorBackground, value, true)
            setBackgroundColor(value.data)
            addView(list, FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT))
        }
        // The room for the tab bar comes from the cylsearch-bottombar module, by the tab bar's style.
        CYLTabBarBottomSearchBar.install(bar, cyl_tabBarController, page, list)
        return page
    }
}
