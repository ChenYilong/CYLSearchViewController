package com.cyl.search.flutter_cylsearch_example

import android.graphics.Color
import android.os.Bundle
import android.view.View
import android.view.ViewGroup
import android.widget.ImageView
import io.flutter.embedding.android.FlutterFragmentActivity

/**
 * A FlutterFragmentActivity: CYLTabBarController's Flutter tab bar needs a FragmentActivity on Android.
 */
class MainActivity : FlutterFragmentActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // A cold start only: a recreated activity shows no launch screen.
        if (savedInstanceState == null) showLaunchBanner()
    }

    /**
     * The launch screen after the system splash, as on iOS (`CYLLaunchScreen.storyboard`): white in light and dark, the
     * same banner image aspect fit in the safe area, shown for [LAUNCH_BANNER_MILLIS].
     */
    private fun showLaunchBanner() {
        val banner = ImageView(this)
        banner.setBackgroundColor(Color.WHITE)
        banner.setImageResource(R.drawable.cyl_launch_banner)
        banner.scaleType = ImageView.ScaleType.FIT_CENTER
        banner.fitsSystemWindows = true
        banner.isClickable = true
        banner.importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO
        addContentView(banner, ViewGroup.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT))
        banner.postDelayed({ (banner.parent as? ViewGroup)?.removeView(banner) }, LAUNCH_BANNER_MILLIS)
    }

    private companion object {
        const val LAUNCH_BANNER_MILLIS = 1000L
    }
}
