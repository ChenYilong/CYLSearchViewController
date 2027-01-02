package com.cylsearch

import com.facebook.react.bridge.ReadableArray
import com.facebook.react.module.annotations.ReactModule
import com.facebook.react.uimanager.SimpleViewManager
import com.facebook.react.uimanager.ThemedReactContext
import com.facebook.react.uimanager.ViewManagerDelegate
import com.facebook.react.uimanager.annotations.ReactProp
import com.facebook.react.viewmanagers.CylsearchViewManagerDelegate
import com.facebook.react.viewmanagers.CylsearchViewManagerInterface

/**
 * The search page (`CylsearchView` in JavaScript).
 */
@ReactModule(name = CylsearchViewManager.NAME)
class CylsearchViewManager : SimpleViewManager<CylsearchView>(), CylsearchViewManagerInterface<CylsearchView> {
  private val delegate = CylsearchViewManagerDelegate(this)
  private val cachePolicies = HashMap<Int, Pair<String?, String?>>()

  override fun getDelegate(): ViewManagerDelegate<CylsearchView> = delegate
  override fun getName() = NAME
  override fun createViewInstance(context: ThemedReactContext) = CylsearchView(context)

  @ReactProp(name = "suggestions")
  override fun setSuggestions(view: CylsearchView, value: ReadableArray?) {
    view.searchView.suggestions = value.cylStrings()
  }

  @ReactProp(name = "suggestionStyle")
  override fun setSuggestionStyle(view: CylsearchView, value: String?) = view.setStyle(value)

  @ReactProp(name = "placeholder")
  override fun setPlaceholder(view: CylsearchView, value: String?) {
    view.searchView.searchBarView.placeholder = value
  }

  @ReactProp(name = "query")
  override fun setQuery(view: CylsearchView, value: String?) {
    value?.takeIf { it.isNotEmpty() && it != view.searchView.query }?.let { view.searchView.query = it }
  }

  @ReactProp(name = "showsSuggestionsForEmptyQuery")
  override fun setShowsSuggestionsForEmptyQuery(view: CylsearchView, value: Boolean) {
    view.searchView.showsSuggestionsForEmptyQuery = value
  }

  @ReactProp(name = "submitsOnSuggestionSelection")
  override fun setSubmitsOnSuggestionSelection(view: CylsearchView, value: Boolean) {
    view.searchView.submitsOnSuggestionSelection = value
  }

  @ReactProp(name = "showsEmptyResultsPlaceholder")
  override fun setShowsEmptyResultsPlaceholder(view: CylsearchView, value: Boolean) {
    view.searchView.showsEmptyResultsPlaceholder = value
  }

  @ReactProp(name = "showsCopiedTextTag")
  override fun setShowsCopiedTextTag(view: CylsearchView, value: Boolean) {
    view.searchView.showsCopiedTextTag = value
  }

  @ReactProp(name = "emptyResultsScenario")
  override fun setEmptyResultsScenario(view: CylsearchView, value: String?) = view.setScenario(value)

  @ReactProp(name = "suggestionCachePolicy")
  override fun setSuggestionCachePolicy(view: CylsearchView, value: String?) {
    val current = cachePolicies[view.id]
    cachePolicies[view.id] = value to current?.second
    view.setCachePolicy(value, current?.second)
  }

  @ReactProp(name = "suggestionCacheName")
  override fun setSuggestionCacheName(view: CylsearchView, value: String?) {
    val current = cachePolicies[view.id]
    cachePolicies[view.id] = current?.first to value
    view.setCachePolicy(current?.first, value)
  }

  @ReactProp(name = "focusesSearchFieldOnShow", defaultBoolean = true)
  override fun setFocusesSearchFieldOnShow(view: CylsearchView, value: Boolean) {
    view.searchView.focusesSearchFieldOnShow = value
  }

  @ReactProp(name = "showsSuggestionCacheHeader", defaultBoolean = true)
  override fun setShowsSuggestionCacheHeader(view: CylsearchView, value: Boolean) {
    view.searchView.showsSuggestionCacheHeader = value
  }

  @ReactProp(name = "suggestionsFoldControlPosition")
  override fun setSuggestionsFoldControlPosition(view: CylsearchView, value: String?) {
    view.searchView.suggestionsFoldControl = cylFoldControl(value, view.foldContent)
    view.foldPosition = value
  }

  @ReactProp(name = "suggestionsFoldControlContent")
  override fun setSuggestionsFoldControlContent(view: CylsearchView, value: String?) {
    view.searchView.suggestionsFoldControl = cylFoldControl(view.foldPosition, value)
    view.foldContent = value
  }

  @ReactProp(name = "suggestionsFoldedRowCount", defaultInt = 2)
  override fun setSuggestionsFoldedRowCount(view: CylsearchView, value: Int) {
    view.searchView.suggestionsFoldedRowCount = maxOf(0, value)
  }

  @ReactProp(name = "settingsJSON")
  override fun setSettingsJSON(view: CylsearchView, value: String?) { view.settingsJSON = value }

  @ReactProp(name = "ownsSuggestionCache")
  override fun setOwnsSuggestionCache(view: CylsearchView, value: Boolean) { view.ownsSuggestionCache = value }

  @ReactProp(name = "handlesNavigationButton")
  override fun setHandlesNavigationButton(view: CylsearchView, value: Boolean) { view.handlesNavigationButton = value }

  @ReactProp(name = "reportsPage")
  override fun setReportsPage(view: CylsearchView, value: Boolean) { view.reportsPage = value }

  override fun onAfterUpdateTransaction(view: CylsearchView) {
    super.onAfterUpdateTransaction(view)
    view.applySettings()
  }

  override fun setActive(view: CylsearchView, active: Boolean, animated: Boolean) = view.searchView.setActive(active, animated)

  override fun closeSearch(view: CylsearchView, animated: Boolean, requestId: Int) = view.closeSearch(animated, requestId)

  override fun showSuggestions(view: CylsearchView) = view.searchView.showSuggestions()

  override fun dismissSuggestions(view: CylsearchView) = view.searchView.dismissSuggestions()

  override fun addQuery(view: CylsearchView, query: String) {
    view.searchView.suggestionCache?.addQuery(query)
  }

  override fun removeQuery(view: CylsearchView, query: String) {
    view.searchView.suggestionCache?.removeQuery(query)
  }

  override fun clearHistory(view: CylsearchView) {
    view.searchView.clearSuggestionCache()
  }

  override fun showEmptyView(view: CylsearchView, valuesJSON: String) = view.showEmptyView(valuesJSON)

  override fun hideEmptyView(view: CylsearchView) = view.searchView.hideEmptyView()

  override fun setCachedQueries(view: CylsearchView, queriesJSON: String) = view.setCachedQueries(queriesJSON)

  override fun requestState(view: CylsearchView, requestId: Int) = view.requestState(requestId)

  @ReactProp(name = "results")
  override fun setResults(view: CylsearchView, value: ReadableArray?) = view.setResults(value.cylStrings())

  @ReactProp(name = "highlightsResultMatches")
  override fun setHighlightsResultMatches(view: CylsearchView, value: Boolean) { view.searchView.highlightsResultMatches = value }

  @ReactProp(name = "resultMatchHighlightColor")
  override fun setResultMatchHighlightColor(view: CylsearchView, value: String?) { view.searchView.resultMatchHighlightColor = cylParseColor(value) }

  @ReactProp(name = "showsResults")
  override fun setShowsResults(view: CylsearchView, value: Boolean) = view.setShowsResults(value)

  @ReactProp(name = "refreshEnabled")
  override fun setRefreshEnabled(view: CylsearchView, value: Boolean) = view.setRefreshEnabled(value)

  @ReactProp(name = "refreshTriggerMode")
  override fun setRefreshTriggerMode(view: CylsearchView, value: String?) = view.setRefreshTriggerMode(value)

  @ReactProp(name = "refreshing")
  override fun setRefreshing(view: CylsearchView, value: Boolean) = view.setRefreshing(value)

  /**
   * The views use the activity's theme (DayNight), which follows the system like React Native's color scheme.
   */
  @ReactProp(name = "colorScheme")
  override fun setColorScheme(view: CylsearchView, value: String?) = Unit

  override fun onDropViewInstance(view: CylsearchView) {
    cachePolicies.remove(view.id)
    super.onDropViewInstance(view)
  }

  companion object {
    const val NAME = "CylsearchView"
  }
}
