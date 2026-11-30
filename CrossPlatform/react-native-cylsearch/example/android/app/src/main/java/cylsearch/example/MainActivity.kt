package cylsearch.example

import android.os.Bundle
import android.view.View
import android.view.ViewGroup
import android.view.ViewTreeObserver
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
    if (savedInstanceState == null) showLaunchPicture()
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

  private companion object {
    const val LAUNCH_PICTURE_MILLIS = 1000L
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
