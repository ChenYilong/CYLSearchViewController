package cylsearch.example

import android.graphics.Color
import android.os.Bundle
import android.view.View
import android.view.ViewGroup
import android.widget.ImageView
import com.facebook.react.ReactActivity
import com.facebook.react.ReactActivityDelegate
import com.facebook.react.defaults.DefaultNewArchitectureEntryPoint.fabricEnabled
import com.facebook.react.defaults.DefaultReactActivityDelegate

class MainActivity : ReactActivity() {

  override fun onCreate(savedInstanceState: Bundle?) {
    setTheme(R.style.AppTheme)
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

  /**
   * Returns the name of the main component registered from JavaScript. This is used to schedule
   * rendering of the component.
   */
  override fun getMainComponentName(): String = "CylsearchExample"

  /**
   * Returns the instance of the [ReactActivityDelegate]. We use [DefaultReactActivityDelegate]
   * which allows you to enable New Architecture with a single boolean flags [fabricEnabled]
   */
  override fun createReactActivityDelegate(): ReactActivityDelegate =
      DefaultReactActivityDelegate(this, mainComponentName, fabricEnabled)
}
