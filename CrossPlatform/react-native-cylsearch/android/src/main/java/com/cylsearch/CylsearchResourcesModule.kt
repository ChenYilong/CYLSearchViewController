package com.cylsearch

import android.util.Base64
import com.cyl.search.CYLSearchIconEngines
import com.cyl.search.CYLSearchResources
import com.cyl.search.CYLSearchSuggestionCachePolicy
import com.facebook.react.bridge.Arguments
import com.facebook.react.bridge.Promise
import com.facebook.react.bridge.ReactApplicationContext
import com.facebook.react.bridge.UiThreadUtil

/**
 * The package-level calls: the core's `CYLSearchResources`.
 */
class CylsearchResourcesModule(context: ReactApplicationContext) : NativeCylsearchResourcesSpec(context) {

  override fun localizedString(key: String, language: String, promise: Promise) =
    promise.resolve(CYLSearchResources.localizedString(reactApplicationContext, key, language))

  override fun availableSearchIconEngines(promise: Promise) =
    promise.resolve(Arguments.createArray().apply { CYLSearchIconEngines.available.forEach { pushString(it) } })

  override fun image(name: String, promise: Promise) {
    val data = CYLSearchResources.imagePNGData(reactApplicationContext, name)
    promise.resolve(if (data == null) "" else "data:image/png;base64," + Base64.encodeToString(data, Base64.NO_WRAP))
  }

  // On the UI thread: a change reaches the open pages that list the store through the core's history signal, and they
  // update their views.
  override fun suggestionCache(policy: String, name: String, call: String, query: String, promise: Promise) {
    UiThreadUtil.runOnUiThread {
      val cache = CYLSearchResources.suggestionCache(
        reactApplicationContext, CYLSearchSuggestionCachePolicy.named(policy, CYLSearchSuggestionCachePolicy.None), name)
      when (call) {
        "addQuery" -> cache?.addQuery(query)
        "removeQuery" -> cache?.removeQuery(query)
        "removeAllQueries" -> cache?.removeAllQueries()
      }
      promise.resolve(Arguments.createArray().apply { cache?.cachedQueries().orEmpty().forEach { pushString(it) } })
    }
  }
}
