package cylsearch.example

import android.content.Context
import com.facebook.react.ReactPackage
import com.facebook.react.bridge.NativeModule
import com.facebook.react.bridge.ReactApplicationContext
import com.facebook.react.bridge.ReactContextBaseJavaModule
import com.facebook.react.bridge.ReactMethod
import com.facebook.react.uimanager.ViewManager

/** Keeps the example's style switch (src/demoAppearance.tsx): `flat` is read at start, `setFlat` keeps it. */
class CYLDemoAppearanceModule(context: ReactApplicationContext) : ReactContextBaseJavaModule(context) {

  private val preferences = context.getSharedPreferences("CYLDemoAppearance", Context.MODE_PRIVATE)

  override fun getName(): String = "CYLDemoAppearance"

  override fun getConstants(): Map<String, Any> = mapOf("flat" to preferences.getBoolean(FLAT_STYLE_KEY, false))

  @ReactMethod
  fun setFlat(flat: Boolean) {
    preferences.edit().putBoolean(FLAT_STYLE_KEY, flat).apply()
  }

  private companion object {
    const val FLAT_STYLE_KEY = "CYLDemoFlatStyle"
  }
}

class CYLDemoAppearancePackage : ReactPackage {
  @Deprecated("The legacy module list, read through the interop layer")
  override fun createNativeModules(reactContext: ReactApplicationContext): List<NativeModule> =
      listOf(CYLDemoAppearanceModule(reactContext))

  override fun createViewManagers(reactContext: ReactApplicationContext): List<ViewManager<*, *>> = emptyList()
}
