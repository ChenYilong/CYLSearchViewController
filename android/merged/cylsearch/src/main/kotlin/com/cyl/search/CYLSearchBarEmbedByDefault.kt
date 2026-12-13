package com.cyl.search

import android.app.Activity
import androidx.appcompat.app.AppCompatActivity
import android.content.Context
import android.content.ContextWrapper
import android.util.Log
import android.view.View
import android.view.ViewGroup
import android.widget.AbsListView
import android.widget.HorizontalScrollView
import android.widget.LinearLayout
import android.widget.ScrollView
import androidx.appcompat.widget.Toolbar
import androidx.core.widget.NestedScrollView
import androidx.recyclerview.widget.RecyclerView

/**
 * The default of `CYLSearchBarView.embedsInNavigationBar` (iOS `embedByDefault`): a bar that is a direct child of an activity's
 * page moves into the toolbar when it is attached, with no call from the integrator. The page is the activity's content frame
 * (`android.R.id.content`) or the one view the activity set as its content, of an `AppCompatActivity`. It does not move: a bar already in a toolbar, a multi
 * search field, a bar in a scroll container or a list, in a container that is not the page, or in a page whose other children
 * would end up under the new toolbar (anything but a vertical `LinearLayout`, unless the bar is alone in it).
 */
internal fun CYLSearchBarView.embedByDefault() {
    if (!isAttachedToWindow || !embedsInNavigationBar || embedsInToolbar) return
    if (mode == CYLSearchBarMode.Multiple) return
    val host = parent as? ViewGroup ?: return
    if (generateSequence<View>(this) { it.parent as? View }.any { it is Toolbar }) return
    // The toolbar the core creates needs an AppCompat theme, which an `AppCompatActivity` always has.
    val activity = hostActivity(context) as? AppCompatActivity ?: return reportPlacement("is not in an AppCompatActivity")
    if (host is ScrollView || host is NestedScrollView || host is HorizontalScrollView || host is AbsListView || host is RecyclerView) {
        return reportPlacement("is in a scroll container or a list", host)
    }
    val content = activity.findViewById<ViewGroup>(android.R.id.content)
    val isPage = host === content || host.parent === content
    if (!isPage) return reportPlacement("is not directly in the page", host)
    val flows = host is LinearLayout && host.orientation == LinearLayout.VERTICAL
    if (!flows && host.childCount > 1) return reportPlacement("shares a page that does not stack its children", host)
    embedInToolbar(activity, host)
    reportPlacement("moved into the toolbar by default", host)
}

private fun hostActivity(context: Context): Activity? {
    var base: Context? = context
    while (base is ContextWrapper) {
        if (base is Activity) return base
        base = base.baseContext
    }
    return null
}

private fun CYLSearchBarView.reportPlacement(outcome: String, container: View? = null) {
    if (!BuildConfigHolder.isDebuggable(context)) return
    if (embedsInNavigationBarChoice != null || reportedNavigationBarPlacement) return
    reportedNavigationBarPlacement = true
    val place = container?.let { it.javaClass.simpleName } ?: "its parent"
    Log.w(
        "CYLSearch",
        "CYLSearchBarView in $place $outcome. Call embedInToolbar to place it, or set embedsInNavigationBar = false to keep it where it is.",
    )
}

private object BuildConfigHolder {
    fun isDebuggable(context: Context): Boolean =
        context.applicationInfo.flags and android.content.pm.ApplicationInfo.FLAG_DEBUGGABLE != 0
}
