package com.cyl.search.flutter_cylsearch_example

import android.os.Bundle
import android.view.View
import android.view.ViewGroup
import android.view.ViewTreeObserver
import android.widget.ImageView
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * A FlutterFragmentActivity: CYLTabBarController's Flutter tab bar needs a FragmentActivity on Android.
 */
class MainActivity : FlutterFragmentActivity() {

    /** Keeps the example's style switch (lib/demo_appearance.dart). */
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "cyl_demo/appearance").setMethodCallHandler { call, result ->
            val preferences = getSharedPreferences("CYLDemoAppearance", MODE_PRIVATE)
            when (call.method) {
                "get" -> result.success(preferences.getBoolean(call.arguments as String, false))
                "set" -> {
                    preferences.edit().putBoolean(call.argument<String>("key"), call.argument<Boolean>("value") == true).apply()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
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
}
