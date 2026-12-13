package com.cylsearch

import android.graphics.Color
import android.graphics.Typeface
import android.os.Build
import android.view.View
import android.view.ViewGroup
import com.cyl.classifymenu.CYLMenuFoldControl
import com.cyl.classifymenu.CYLMenuFoldControlContent
import com.cyl.classifymenu.CYLMenuFoldControlPosition
import com.cyl.search.CYLSearchBarView
import com.cyl.search.CYLSearchSuggestionCachePolicy
import com.cyl.search.CYLSearchSuggestionCell
import com.cyl.search.CYLSearchView
import com.cyl.search.CYLSearchViewDataSource
import com.facebook.react.bridge.Arguments
import com.facebook.react.bridge.ReadableArray
import com.facebook.react.bridge.WritableMap
import com.facebook.react.uimanager.events.Event

/**
 * Applies the core's URL field preset (`applyURLFieldInput()`) and answers a function that gives the bar back the seven
 * input settings it had before; the core has no call that takes the preset back.
 */
internal fun CYLSearchBarView.cylApplyURLFieldInput(): () -> Unit {
  val bar = this
  val keyboardType = bar.keyboardType
  val returnKeyType = bar.returnKeyType
  val autocapitalizationType = bar.autocapitalizationType
  val autocorrectionType = bar.autocorrectionType
  val showsCancelButtonWhenEditing = bar.showsCancelButtonWhenEditing
  val selectsAllOnFocus = bar.selectsAllOnFocus
  val isURLField = bar.isURLField
  bar.applyURLFieldInput()
  return {
    bar.keyboardType = keyboardType
    bar.returnKeyType = returnKeyType
    bar.autocapitalizationType = autocapitalizationType
    bar.autocorrectionType = autocorrectionType
    bar.showsCancelButtonWhenEditing = showsCancelButtonWhenEditing
    bar.selectsAllOnFocus = selectsAllOnFocus
    bar.isURLField = isURLField
  }
}

/**
 * A JSON object as plain values (lists and maps), empty for "" or a text that is no object.
 */
internal fun cylJsonMap(json: String?): Map<String, Any?> {
  fun plain(value: Any?): Any? = when (value) {
    is org.json.JSONObject -> value.keys().asSequence().associateWith { plain(value.opt(it)) }
    is org.json.JSONArray -> (0 until value.length()).map { plain(value.opt(it)) }
    org.json.JSONObject.NULL -> null
    else -> value
  }
  val parsed = json?.takeIf { it.isNotEmpty() }?.let { runCatching { org.json.JSONObject(it) }.getOrNull() } ?: return emptyMap()
  @Suppress("UNCHECKED_CAST")
  return plain(parsed) as Map<String, Any?>
}

/**
 * The strings of a JavaScript array.
 */
internal fun ReadableArray?.cylStrings(): List<String> = (0 until (this?.size() ?: 0)).map { this?.getString(it).orEmpty() }

/**
 * The numbers of a JavaScript array.
 */
internal fun ReadableArray?.cylDoubles(): List<Double> = (0 until (this?.size() ?: 0)).map { this?.getDouble(it) ?: 0.0 }

/**
 * The fold control for "none", "inline", "bottom", "topTrailing" or "topLeading" and "icon", "title" or "iconAndTitle";
 * an inline icon by default.
 */
internal fun cylFoldControl(position: String?, content: String?) = CYLMenuFoldControl().apply {
  this.position = when (position) {
    "none" -> CYLMenuFoldControlPosition.NONE
    "bottom", "footer" -> CYLMenuFoldControlPosition.FOOTER
    "topTrailing", "headerTrailing" -> CYLMenuFoldControlPosition.HEADER_TRAILING
    "topLeading", "headerLeading" -> CYLMenuFoldControlPosition.HEADER_LEADING
    else -> CYLMenuFoldControlPosition.TAIL
  }
  this.content = when (content) {
    "iconAndTitle" -> CYLMenuFoldControlContent.CYLMenuFoldControlContentIconAndTitle
    "title" -> CYLMenuFoldControlContent.CYLMenuFoldControlContentTitle
    else -> CYLMenuFoldControlContent.CYLMenuFoldControlContentIcon
  }
}

/**
 * A direct event with a name ("topTextChange", ...) and its data.
 */
internal class CylsearchEvent(surfaceId: Int, viewId: Int, private val name: String, private val data: WritableMap) :
  Event<CylsearchEvent>(surfaceId, viewId) {
  override fun getEventName() = name
  override fun getEventData(): WritableMap = data
}

/**
 * Builds the data of an event.
 */
internal fun cylEventData(vararg pairs: Pair<String, Any>): WritableMap = Arguments.createMap().apply {
  for ((key, value) in pairs) {
    when (value) {
      is String -> putString(key, value)
      is Int -> putInt(key, value)
      is Double -> putDouble(key, value)
      is Boolean -> putBoolean(key, value)
    }
  }
}

/**
 * A color of "#RRGGBB" or "#AARRGGBB"; null for an empty or unreadable value.
 */
internal fun cylParseColor(value: String?): Int? = value?.takeIf { it.isNotEmpty() }?.let { runCatching { Color.parseColor(it) }.getOrNull() }

/**
 * The core's history of a search view: `policyName` ("none", "userDefaults", "database" or "sandboxFile") and `name`; set
 * only when one of them changed (`defaultPolicy` for an unknown name), so the cache is not rebuilt on every prop update.
 */
internal fun CYLSearchView.applySuggestionCache(
  policyName: String?,
  name: String?,
  defaultName: String,
  defaultPolicy: CYLSearchSuggestionCachePolicy,
) {
  val policy = when (policyName) {
    "none" -> CYLSearchSuggestionCachePolicy.None
    "userDefaults" -> CYLSearchSuggestionCachePolicy.UserDefaults
    "sandboxFile" -> CYLSearchSuggestionCachePolicy.SandboxFile
    "database" -> CYLSearchSuggestionCachePolicy.Database
    else -> defaultPolicy
  }
  val cacheName = name?.takeIf { it.isNotEmpty() } ?: defaultName
  if (policy != suggestionCachePolicy || cacheName != suggestionCacheName) {
    suggestionCacheName = cacheName
    suggestionCachePolicy = policy
  }
}

/**
 * The results data source of both components (`CYLSearchView` and `CYLSearchListView`): the `results` of JavaScript and the
 * rows' text; the match highlight is the core's option (`highlightsResultMatches`, `resultMatchHighlightColor`).
 * `resultsQuery` null lists the results for every text; a text lists only the results that belong to it (a late answer never
 * fills the list of a newer text).
 */
internal class CylsearchResults : CYLSearchViewDataSource {
  var results: List<String> = emptyList()
  var resultsQuery: String? = null

  override fun searchViewResultsForQuery(searchView: CYLSearchView, query: String): List<Any> =
    if (resultsQuery == null || query == resultsQuery) results else emptyList()

  override fun searchViewConfigureResultCell(searchView: CYLSearchView, cell: CYLSearchSuggestionCell, result: Any) {
    cell.textLabel.text = result.toString()
    cell.textLabel.setTypeface(null, Typeface.NORMAL)
  }
}

/** A weight name of `CYLFont` as a number. */
internal fun cylFontWeight(name: String): Int = when (name) {
  "medium" -> 500
  "semibold" -> 600
  "bold" -> 700
  else -> 400
}

/** The system typeface of a weight; below Android 9 only regular and bold exist. */
internal fun cylTypeface(weight: Int): Typeface =
  if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) Typeface.create(Typeface.DEFAULT, weight, false)
  else Typeface.defaultFromStyle(if (weight >= 600) Typeface.BOLD else Typeface.NORMAL)

/**
 * Cancel's title in `font` ({"size":17,"weight":"semibold"}): the weight as the core's `cancelButtonFont` typeface and the
 * size as its `cancelButtonFontSize`. Null or empty JSON keeps the bar's font.
 */
internal fun com.cyl.search.CYLSearchBarView.applyCancelButtonFont(json: String?) {
  val spec = json?.takeIf { it.isNotEmpty() }?.let { runCatching { org.json.JSONObject(it) }.getOrNull() }
  if (spec == null) {
    cancelButtonFont = null
    cancelButtonFontSize = null
    return
  }
  cancelButtonFont = cylTypeface(cylFontWeight(spec.optString("weight")))
  cancelButtonFontSize = if (spec.has("size")) spec.optDouble("size").toFloat() else null
}

/**
 * Loads the image of `location` and reports it on the main thread (null when it cannot be read): a URL (the Metro server in
 * debug builds), a file URI, or a drawable resource name (what a release build resolves a required asset to). A "@3x" / "@2x"
 * suffix gives the bitmap the matching density so the image shows at its point size.
 */
fun cylLoadImage(context: android.content.Context, location: String, onLoaded: (android.graphics.drawable.Drawable?) -> Unit) {
  val main = android.os.Handler(android.os.Looper.getMainLooper())
  fun finish(drawable: android.graphics.drawable.Drawable?) { main.post { onLoaded(drawable) } }
  fun bitmapDrawable(bitmap: android.graphics.Bitmap?): android.graphics.drawable.Drawable? {
    if (bitmap == null) return null
    when {
      location.contains("@3x") -> bitmap.density = 480
      location.contains("@2x") -> bitmap.density = 320
    }
    return android.graphics.drawable.BitmapDrawable(context.resources, bitmap)
  }
  when {
    location.startsWith("http") -> Thread {
      val bitmap = try {
        java.net.URL(location).openStream().use { android.graphics.BitmapFactory.decodeStream(it) }
      } catch (error: Exception) {
        null
      }
      finish(bitmapDrawable(bitmap))
    }.start()
    location.startsWith("file://") -> finish(bitmapDrawable(android.graphics.BitmapFactory.decodeFile(android.net.Uri.parse(location).path)))
    else -> {
      val id = context.resources.getIdentifier(location.substringBeforeLast('.'), "drawable", context.packageName)
      finish(if (id != 0) androidx.core.content.ContextCompat.getDrawable(context, id) else bitmapDrawable(android.graphics.BitmapFactory.decodeFile(location)))
    }
  }
}

/** The most passes one `cylMeasureAndLayout` runs: the first, and three more for layout requests made during a pass. */
internal const val CYL_LAYOUT_PASSES = 4

/**
 * Whether a view of this tree still waits for a layout, forcing the layout of every view on the way down to it. A
 * layout request made while an ancestor is being measured or laid out stops at that ancestor (it still counts as
 * requested), so it never reaches the React Native host view; afterwards the view keeps its request, its ancestors do
 * not, and a plain measure would skip it. `GONE` views are left out: a layout pass does not reach them.
 */
internal fun View.cylForcePendingLayouts(): Boolean {
  if (visibility == View.GONE) return false
  var pending = isLayoutRequested
  if (this is ViewGroup) {
    for (index in 0 until childCount) if (getChildAt(index).cylForcePendingLayouts()) pending = true
  }
  if (pending) forceLayout()
  return pending
}

/**
 * Measures and lays out a native view React Native placed, at its current frame, and again while views inside asked
 * for a layout during the pass (a list that fills while it is laid out), at most `CYL_LAYOUT_PASSES` times. Returns the
 * number of passes.
 */
internal fun View.cylMeasureAndLayout(): Int {
  var passes = 0
  do {
    measure(View.MeasureSpec.makeMeasureSpec(width, View.MeasureSpec.EXACTLY), View.MeasureSpec.makeMeasureSpec(height, View.MeasureSpec.EXACTLY))
    layout(left, top, right, bottom)
    passes++
  } while (passes < CYL_LAYOUT_PASSES && cylForcePendingLayouts())
  return passes
}
