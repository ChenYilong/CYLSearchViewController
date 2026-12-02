package com.cyl.search.example

import android.content.Context
import android.graphics.Rect
import com.cyl.search.CYLSearchBarItem
import com.cyl.search.CYLSearchBarView

/**
 * The key of the fragment result a second-level search page sends to the first-level page below it (the query).
 */
const val CYL_SEARCH_RESULT = "cylSearchQuery"

/**
 * A second-level page the back gesture drives (predictive back): the first-level bar's back button and width follow the gesture,
 * `MainActivity` forwards it. `progress` runs 0 to 1.
 */
interface CYLInteractiveBack {
    fun backProgress(progress: Float)
    fun backCancelled()
    fun backCommitted()
}

/**
 * The search bar of the tab `key`: every tab has the core's default look (the example sets no look values), and the same bar is
 * the whole bar of the first-level page and, after the push, of the second-level page, so the transition is continuous. The
 * `discover` tab adds the camera of the reference recording. The page only calls this; it sets no width.
 */
fun cylTabSearchBar(context: Context, key: String, onCamera: () -> Unit, onSearch: () -> Unit): CYLSearchBarView {
    val bar = CYLSearchBarView(context)
    bar.contentInsets = Rect(16, 6, 16, 6)
    bar.fieldHeight = 46f
    if (key == "discover") {
        val camera = CYLSearchBarItem.iconItem(context.getDrawable(R.drawable.cyl_ic_camera), context.getString(R.string.cyl_discover_imageSearch)) { onCamera() }
        camera.imageSize = android.util.SizeF(22f, 22f)
        // The camera button plays search_camera.json, the same Lottie file on every platform.
        camera.animationURL = android.net.Uri.parse("file:///android_asset/search_camera.json")
        bar.addItem(camera)
    }
    bar.placeholder = context.getString(R.string.cyl_discover_search)
    // The core's default search button (after the field and the camera, with its own divider); a tap goes to the page.
    bar.searchButtonHandler = { onSearch() }
    bar.searchButtonItem.itemAccessibilityIdentifier = "CYLSearchDiscoverSearchButton"
    return bar
}

/**
 * The Discover tab's first-level page: the whole Discover bar in the navigation bar (the reference recording); a tap pushes
 * `CYLSearchDiscoverFragment` (recent and popular tag lists) with the back button sliding in.
 */
class CYLSearchDiscoverHomeFragment : CYLExamplePage() {

    override val searchStyleKey: String? = "discover"

    override fun pageTitle(context: Context) = context.getString(R.string.cyl_discover_search)

    override fun createContent(context: Context): android.view.View = android.widget.TextView(context).apply {
        text = context.getString(R.string.cyl_discover_title)
        textSize = 17f
        gravity = android.view.Gravity.CENTER
    }
}
