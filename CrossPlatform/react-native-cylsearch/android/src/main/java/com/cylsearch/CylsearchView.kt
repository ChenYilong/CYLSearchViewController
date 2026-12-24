package com.cylsearch

import android.view.View
import android.view.ViewTreeObserver
import android.widget.FrameLayout
import com.cyl.refresh.CYLRefreshTriggerMode
import com.cyl.placeholder.CYLPlaceholderScenario
import com.cyl.search.CYLSearchMirroredSuggestionCache
import com.cyl.search.CYLSearchSuggestionCachePolicy
import com.cyl.search.CYLSearchSuggestionStyle
import com.cyl.search.CYLSearchView
import com.cyl.search.CYLSearchViewDelegate
import com.cyl.search.CYLSearchViewSettings
import com.facebook.react.uimanager.ThemedReactContext
import com.facebook.react.uimanager.UIManagerHelper
import org.json.JSONArray
import org.json.JSONObject

/**
 * CYLSearchView of the `cylsearch` module, open from the start: JavaScript leaves the screen in `onClose`. It is the
 * core's `resultsDataSource` (the `results` prop) and owns its `refreshHandler` (`onRefresh`).
 */
class CylsearchView(private val reactContext: ThemedReactContext) : FrameLayout(reactContext), CYLSearchViewDelegate {

  val searchView = CYLSearchView(reactContext)
  // The one results data source of both components; JavaScript filters, so the results belong to every text.
  private val source = CylsearchResults()

  /**
   * The fold control's last position and content names, combined into one control.
   */
  var foldPosition: String? = null
  var foldContent: String? = null

  init {
    searchView.delegate = this
    // The page stays open after a submit: JavaScript decides what a submitted query does.
    searchView.closesOnSubmit = false
    searchView.installInView(this)
  }

  /** The app has its own history store (`suggestionCache` in JavaScript). */
  var ownsSuggestionCache = false

  // The native copy of that store.
  private val ownCache = CYLSearchMirroredSuggestionCache { call, query ->
    emit("topSuggestionCacheCall", "call" to call, "query" to query.orEmpty())
  }

  /** The `setCachedQueries` command. */
  fun setCachedQueries(queriesJSON: String) {
    val queries = JSONArray(queriesJSON)
    ownCache.replace(List(queries.length()) { queries.getString(it) })
    reportPage()
  }

  private val settings = CYLSearchViewSettings(searchView) { location, completion -> cylLoadImage(reactContext, location, completion) }
  private var appliedSettingsJSON = ""
  // The core's own values of the settings handled here (iOS `clearsQueryOnClose`, `hidesNavigationBarDuringPresentation`).
  private val coreClearsQueryOnClose = searchView.clearsQueryOnClose
  private val coreHidesNavigationBar = searchView.hidesNavigationBarDuringPresentation
  // The same for the launch view with two sections and the URL field of the page's bar (docs/web-view-support.md).
  private val coreShowsHistoryAndSuggestionsLaunchView = searchView.showsHistoryAndSuggestionsLaunchView
  private val coreShowsLaunchViewUntilTextChanges = searchView.showsLaunchViewUntilTextChanges
  private val coreSelectsAllOnFocus = searchView.searchBarView.selectsAllOnFocus
  private val coreIsURLField = searchView.searchBarView.isURLField
  // What takes the URL field preset of the page's bar back; null while it is not applied.
  private var restoreURLFieldInput: (() -> Unit)? = null

  /** The `settingsJSON` prop. */
  var settingsJSON: String? = null

  /** The back arrow reports to JavaScript and leaves the search open. */
  var handlesNavigationButton = false

  /** Sends `onSearchPageChange`. */
  var reportsPage = false

  private var reportedPage: Triple<Double, Boolean, String>? = null
  private val pageReporter = ViewTreeObserver.OnGlobalLayoutListener { reportPage() }

  /**
   * Applies the settings after every prop of an update, so a setting wins over the plain props.
   */
  fun applySettings() {
    // After the policy and the name, which each replace the store.
    searchView.useMirroredSuggestionCache(ownCache.takeIf { ownsSuggestionCache })
    val json = settingsJSON.orEmpty()
    val values = cylJsonMap(json)
    // The launch view lists for the empty query; `showsSuggestionsForEmptyQuery` must not take that away.
    if (values["showsSuggestionsLaunchView"] == true) searchView.showsSuggestionsForEmptyQuery = true
    if (json != appliedSettingsJSON) {
      appliedSettingsJSON = json
      settings.apply(values)
      // Two settings the core's dictionary does not read: a key left out gives the core's own value back.
      searchView.clearsQueryOnClose = values["clearsQueryOnClose"] as? Boolean ?: coreClearsQueryOnClose
      searchView.hidesNavigationBarDuringPresentation =
        values["hidesNavigationBarDuringPresentation"] as? Boolean ?: coreHidesNavigationBar
      applyLaunchSections(values)
      applyURLField(values)
    }
    reportPage()
  }

  // After the core's dictionary: the launch view with two sections and `showsSuggestionsLaunchView` turn each other off,
  // so the one with two sections wins when both are sent. A null title is the core's localized "Popular searches".
  private fun applyLaunchSections(values: Map<String, Any?>) {
    val title = values["suggestionsSectionTitle"] as? String
    if (title != searchView.suggestionsSectionTitle) searchView.suggestionsSectionTitle = title
    val untilTextChanges = values["showsLaunchViewUntilTextChanges"] as? Boolean ?: coreShowsLaunchViewUntilTextChanges
    if (untilTextChanges != searchView.showsLaunchViewUntilTextChanges) searchView.showsLaunchViewUntilTextChanges = untilTextChanges
    searchView.showsHistoryAndSuggestionsLaunchView =
      values["showsHistoryAndSuggestionsLaunchView"] as? Boolean ?: coreShowsHistoryAndSuggestionsLaunchView
  }

  // The URL field of the page's bar: the preset (`applyURLFieldInput()`) first, then `selectsAllOnFocus` and `isURLField`,
  // so a value that is sent wins over the preset; one left out is the preset's while it is on, else the core's own.
  private fun applyURLField(values: Map<String, Any?>) {
    val bar = searchView.searchBarView
    val urlFieldInput = values["urlFieldInput"] == true
    if (urlFieldInput != (restoreURLFieldInput != null)) {
      if (urlFieldInput) {
        restoreURLFieldInput = bar.cylApplyURLFieldInput()
      } else {
        restoreURLFieldInput?.invoke()
        restoreURLFieldInput = null
      }
    }
    bar.selectsAllOnFocus = values["selectsAllOnFocus"] as? Boolean ?: (urlFieldInput || coreSelectsAllOnFocus)
    bar.isURLField = values["isURLField"] as? Boolean ?: (urlFieldInput || coreIsURLField)
  }

  private fun reportPage() {
    if (!reportsPage) return
    val state = settings.state()
    val page = Triple(
      state["searchBarMaxY"] as Double, state["listsContent"] as Boolean,
      JSONArray(searchView.suggestionCache?.cachedQueries().orEmpty()).toString())
    if (page == reportedPage) return
    reportedPage = page
    emit("topSearchPageChange", "barBottom" to page.first, "listsContent" to page.second, "historyJSON" to page.third)
  }

  private fun sendState(requestId: Int) =
    emit("topSearchViewState", "requestId" to requestId, "stateJSON" to JSONObject(settings.state()).toString())

  /** The `requestState` command. */
  fun requestState(requestId: Int) = sendState(requestId)

  /** The `closeSearch` command: answers once the page is hidden. */
  fun closeSearch(animated: Boolean, requestId: Int) = searchView.closeSearch(animated) { sendState(requestId) }

  /** The `showEmptyView` command. */
  fun showEmptyView(valuesJSON: String) = settings.showEmptyView(cylJsonMap(valuesJSON)) { emit("topEmptyViewButtonPress") }

  override fun searchViewWillShowEmptyView(searchView: CYLSearchView, emptyView: View) = emit("topWillShowEmptyView")

  override fun searchViewDidChangeFocus(searchView: CYLSearchView, focused: Boolean) = emit("topFocusChange", "focused" to focused)

  override fun searchViewVoiceButtonClicked(searchView: CYLSearchView) = emit("topVoiceButtonTap")

  override fun searchViewNavigationButtonClicked(searchView: CYLSearchView) {
    if (handlesNavigationButton) {
      emit("topNavigationButtonTap")
    } else {
      super<CYLSearchViewDelegate>.searchViewNavigationButtonClicked(searchView)
    }
  }

  override fun onAttachedToWindow() {
    super.onAttachedToWindow()
    viewTreeObserver.addOnGlobalLayoutListener(pageReporter)
    if (!searchView.isSearchOpen) searchView.showSearch(false)
  }

  override fun onDetachedFromWindow() {
    viewTreeObserver.removeOnGlobalLayoutListener(pageReporter)
    super.onDetachedFromWindow()
  }

  fun setCachePolicy(policyName: String?, name: String?) =
    searchView.applySuggestionCache(policyName, name, "CYLSearchView", CYLSearchSuggestionCachePolicy.Database)

  fun setStyle(value: String?) {
    searchView.suggestionStyle = if (value == "tags") CYLSearchSuggestionStyle.Tags else CYLSearchSuggestionStyle.List
  }

  fun setScenario(value: String?) {
    searchView.emptyResultsScenario = if (value == "noContent") CYLPlaceholderScenario.NoContent else CYLPlaceholderScenario.NoSearchResults
  }

  private var resultsShown = false
  private var refreshAllowed = false
  private var refreshOnEdge = false
  private var refreshRequested = false
  private var refreshFromProps = false

  /**
   * The `results` prop: reloads the results list when JavaScript sends other results.
   */
  fun setResults(value: List<String>) {
    if (value == source.results) return
    source.results = value
    if (resultsShown) searchView.reloadResults()
  }

  /**
   * The `showsResults` prop: the view is the core's data source while results are shown.
   */
  fun setShowsResults(value: Boolean) {
    if (value == resultsShown) return
    resultsShown = value
    // Setting the data source queries it again.
    searchView.resultsDataSource = if (value) source else null
  }

  /**
   * The `refreshTriggerMode` prop: where a pull of the results list may start.
   */
  fun setRefreshTriggerMode(value: String?) {
    refreshOnEdge = value == "onEdge"
    applyRefreshTriggerMode()
  }

  private fun applyRefreshTriggerMode() {
    val handler = searchView.refreshHandler ?: return
    val mode = if (refreshOnEdge) CYLRefreshTriggerMode.OnEdge else CYLRefreshTriggerMode.Anywhere
    CYLSearchView.setRefreshHandler(handler, searchView.resultsTableView, mode)
  }

  /**
   * The `refreshEnabled` prop: the core's `refreshHandler`.
   */
  fun setRefreshEnabled(value: Boolean) {
    if (value == refreshAllowed) return
    refreshAllowed = value
    if (value) {
      searchView.refreshHandler = { refreshStarted() }
      applyRefreshTriggerMode()
      if (refreshRequested && !searchView.isRefreshing) beginRefreshingFromProps()
    } else {
      searchView.endRefreshing()
      searchView.refreshHandler = null
    }
  }

  /**
   * The `refreshing` prop: `beginRefreshing` when it turns true, `endRefreshing` when it turns false.
   */
  fun setRefreshing(value: Boolean) {
    if (value == refreshRequested) return
    refreshRequested = value
    if (value && refreshAllowed && !searchView.isRefreshing) {
      beginRefreshingFromProps()
    } else if (!value && searchView.isRefreshing) {
      searchView.endRefreshing()
    }
  }

  private fun beginRefreshingFromProps() {
    // Started by JavaScript: the handler does not send `onRefresh` back.
    refreshFromProps = true
    searchView.beginRefreshing()
  }

  private fun refreshStarted() {
    if (refreshFromProps) {
      refreshFromProps = false
      return
    }
    emit("topRefresh")
  }

  override fun searchViewDidSelectResult(searchView: CYLSearchView, result: Any) {
    val text = result as? String ?: return
    emit("topSelectResult", "result" to text, "index" to searchView.searchResults.indexOf(result))
  }

  /**
   * A native view laid out by React Native: measure and lay it out again when its content changes.
   */
  override fun requestLayout() {
    super.requestLayout()
    post(measureAndLayout)
  }

  // Layout requests made inside during the pass are honoured by further passes (`cylMeasureAndLayout`).
  private val measureAndLayout = Runnable { cylMeasureAndLayout() }

  private fun emit(name: String, vararg pairs: Pair<String, Any>) {
    UIManagerHelper.getEventDispatcher(reactContext)?.dispatchEvent(
      CylsearchEvent(UIManagerHelper.getSurfaceId(this), id, name, cylEventData(*pairs)))
  }

  override fun searchViewTextDidChange(searchView: CYLSearchView, text: String) = emit("topTextChange", "text" to text)

  override fun searchViewDidSubmitText(searchView: CYLSearchView, text: String): Boolean {
    emit("topSubmit", "text" to text)
    return true
  }

  override fun searchViewDidSelectSuggestion(searchView: CYLSearchView, suggestion: String, index: Int) =
    emit("topSuggestionSelect", "suggestion" to suggestion, "index" to index)

  override fun searchViewDidShow(searchView: CYLSearchView) {
    // The core fills its tag list while the page is hidden and has no width yet: fill it again now that the page is laid out.
    post { searchView.reloadResults() }
  }

  override fun searchViewDidClose(searchView: CYLSearchView) = emit("topClose")
}
