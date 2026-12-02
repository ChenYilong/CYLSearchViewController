package com.cyl.search.example

import android.os.Bundle
import android.view.View
import android.view.ViewGroup
import android.view.ViewTreeObserver
import android.widget.ImageView
import androidx.activity.OnBackPressedCallback
import androidx.appcompat.app.AppCompatActivity
import com.cyl.search.CYLSearchSuggestionStyle
import com.cyl.tabbar.CYLTabBarController
import com.cyl.tabbar.CYLTabBarPageRegistry

/**
 * The example app (iOS `CYLSearchExampleAppDelegate`): a `CYLTabBarController` created from
 * `assets/CYLTabBarConfiguration.json`, with a raised plus button, and pages found by page ID in
 * `CYLTabBarPageRegistry`.
 */
class MainActivity : AppCompatActivity() {

    private var controller: CYLTabBarController? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        setTheme(R.style.Theme_CYLSearch)
        super.onCreate(savedInstanceState)
        // `--ez CYLDebugStripes true`: hard-edged stripes instead of the gradient plate (debug only, off by default).
        cylDebugStripes = intent.getBooleanExtra("CYLDebugStripes", false)
        // The kept look, before any page is built: the core's own tag lists read it.
        CYLDemoAppearance.load(this)
        registerPages(CYLTabBarPageRegistry.sharedRegistry)
        // `--es CYLDemoTabIconSource 2` (or the int extra): the same tabs with SVGA icons from
        // CYLTabBarConfiguration_svga.json (`CYLTabBarSVGAFilePath`), as the iOS example's `-CYLDemoTabIconSource 2`.
        val svga = (intent.getStringExtra(EXTRA_TAB_ICON_SOURCE)?.toIntOrNull() ?: intent.getIntExtra(EXTRA_TAB_ICON_SOURCE, 0)) == 2
        val file = if (svga) "CYLTabBarConfiguration_svga.json" else "CYLTabBarConfiguration.json"
        val controller = CYLTabBarController.tabBarControllerWithConfigurationFile(this, file)
        controller.tabBarStyleType = CYLDemoAppearance.tabBarStyle
        // `adb shell am start -n com.cyl.search.example/.MainActivity --ei CYLDemoTab 2` selects that tab, for screenshots.
        // A theme change recreates the activity: the selected tab is kept through the saved state.
        val tab = intent.getIntExtra(EXTRA_TAB, savedInstanceState?.getInt(STATE_TAB, -1) ?: -1)
        if (tab in controller.viewControllers.indices) {
            controller.selectedIndex = tab
        }
        this.controller = controller
        setContentView(controller.view)
        // A cold start only: a recreated activity (theme, rotation) shows no launch screen.
        if (savedInstanceState == null) showLaunchPicture()
        // Back pops the pages pushed on the selected tab first (`cyl_pushViewController`). A second-level search page runs the
        // reverse transition (CYLInteractiveBack: back button out, bar width back to full), driven by predictive back's progress.
        onBackPressedDispatcher.addCallback(this, object : OnBackPressedCallback(true) {
            private fun top(): androidx.fragment.app.Fragment? {
                val page = this@MainActivity.controller?.selectedViewController
                return if (page != null && page.isAdded && page.childFragmentManager.backStackEntryCount > 0) page.childFragmentManager.fragments.lastOrNull() else null
            }

            override fun handleOnBackProgressed(backEvent: androidx.activity.BackEventCompat) {
                (top() as? CYLInteractiveBack)?.backProgress(backEvent.progress)
            }

            override fun handleOnBackCancelled() {
                (top() as? CYLInteractiveBack)?.backCancelled()
            }

            override fun handleOnBackPressed() {
                val page = this@MainActivity.controller?.selectedViewController
                val top = top()
                if (top is CYLInteractiveBack) {
                    top.backCommitted()
                } else if (page != null && page.isAdded && page.childFragmentManager.backStackEntryCount > 0) {
                    page.childFragmentManager.popBackStack()
                } else {
                    finish()
                }
            }
        })
    }

    /**
     * The launch screen after the system splash, as on iOS (`CYLLaunchScreen.storyboard`): the 2016 launch picture,
     * centered and cropped to fill the screen, shown for [LAUNCH_PICTURE_MILLIS] once drawn.
     */
    private fun showLaunchPicture() {
        val picture = ImageView(this)
        picture.setBackgroundColor(getColor(R.color.cyl_launch_background))
        picture.setImageResource(R.drawable.cyl_launch_image)
        picture.scaleType = ImageView.ScaleType.CENTER_CROP
        picture.isClickable = true
        picture.importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO
        addContentView(picture, ViewGroup.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT))
        // The time starts at the first real draw: until then the system splash still covers the picture.
        picture.viewTreeObserver.addOnDrawListener(object : ViewTreeObserver.OnDrawListener {
            private var drawn = false

            override fun onDraw() {
                if (drawn) return
                drawn = true
                picture.post {
                    picture.viewTreeObserver.removeOnDrawListener(this)
                    picture.postDelayed({ (picture.parent as? ViewGroup)?.removeView(picture) }, LAUNCH_PICTURE_MILLIS)
                }
            }
        })
    }

    override fun onSaveInstanceState(outState: Bundle) {
        super.onSaveInstanceState(outState)
        controller?.let { outState.putInt(STATE_TAB, it.selectedIndex) }
    }

    private fun registerPages(pages: CYLTabBarPageRegistry) {
        pages.registerPageProvider({ _, _ -> CYLSearchExampleFragment() }, "search")
        pages.registerPageProvider({ _, _ -> CYLSearchDemoMenuFragment() }, "examples")
        pages.registerPageProvider({ _, _ -> CYLSearchBarDemoFragment() }, "plus")
        pages.registerPageProvider({ _, _ -> CYLSuggestionStyleFragment.newInstance(CYLSearchSuggestionStyle.List) }, "listStyle")
        pages.registerPageProvider({ _, _ -> CYLSuggestionStyleFragment.newInstance(CYLSearchSuggestionStyle.Tags) }, "tagStyle")
        // The discover page copied from CollectionViewClassifyMenu (docs/tag-view-suggestions.md), as on iOS.
        pages.registerPageProvider({ _, _ -> CYLSearchDiscoverHomeFragment() }, "discover")
    }

    companion object {
        /**
         * The intent extra that picks where the tab icons come from: 2 = SVGA (configuration file).
         */
        const val EXTRA_TAB_ICON_SOURCE = "CYLDemoTabIconSource"

        /**
         * The intent extra that selects a tab at launch.
         */
        const val EXTRA_TAB = "CYLDemoTab"

        private const val STATE_TAB = "CYLSelectedTab"
        private const val LAUNCH_PICTURE_MILLIS = 1000L
    }
}
