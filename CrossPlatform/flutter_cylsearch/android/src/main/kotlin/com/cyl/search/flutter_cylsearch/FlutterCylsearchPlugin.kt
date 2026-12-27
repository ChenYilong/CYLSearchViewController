package com.cyl.search.flutter_cylsearch

import android.content.Context
import android.graphics.Rect
import android.view.ContextThemeWrapper
import android.view.View
import android.view.ViewTreeObserver
import android.widget.FrameLayout
import com.cyl.refresh.CYLRefreshTriggerMode
import com.cyl.classifymenu.CYLIndexPath
import com.cyl.classifymenu.CYLMenuDataSource
import com.cyl.classifymenu.CYLMenuDelegate
import com.cyl.classifymenu.CYLMenuSelectionMode
import com.cyl.classifymenu.CYLMenuStyle
import com.cyl.classifymenu.CYLTagListView
import com.cyl.classifymenu.CYLTagLongPressActions
import com.cyl.classifymenu.CYLTagTitleMaxLines
import com.cyl.placeholder.CYLPlaceholderStyle
import com.cyl.placeholder.CYLPlaceholderView
import com.cyl.placeholder.CYLPlaceholderScenario
import com.cyl.search.CYLSearchBarAppearance
import com.cyl.search.CYLSearchBarBackForwardButtonStyle
import com.cyl.search.CYLSearchBarCancelButtonStyle
import com.cyl.search.CYLSearchURLCompletion
import com.cyl.search.CYLSearchBarItem
import com.cyl.search.CYLSearchBarMode
import com.cyl.search.CYLSearchBarStyle
import com.cyl.search.CYLSearchBarPreset
import com.cyl.search.CYLSearchBarSearchButtonStyle
import com.cyl.search.CYLSearchBarView
import com.cyl.search.CYLSearchBarViewDelegate
import com.cyl.search.CYLSearchIconEngines
import com.cyl.search.CYLSearchMirroredSuggestionCache
import com.cyl.search.CYLSearchResources
import com.cyl.search.CYLSearchSuggestionCachePolicy
import com.cyl.search.CYLSearchSuggestionCell
import com.cyl.search.CYLSearchSuggestionStyle
import com.cyl.search.CYLSearchView
import com.cyl.search.CYLSearchViewSettings
import com.cyl.search.CYLSearchViewDataSource
import com.cyl.search.CYLSearchTagListHeader
import com.cyl.search.CYLSearchTagListStyle
import com.cyl.search.CYLSearchViewDelegate
import androidx.core.content.ContextCompat
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

/**
 * Registers the platform views of CYLSearchViewController for Flutter: `cyl_search/search_view` (`CYLSearchView`),
 * `cyl_search/search_bar_view` (`CYLSearchBarView`) of the `cylsearch` module and `cyl_search/tag_list_view`
 * (CollectionViewClassifyMenu's `CYLTagListView`, the tags of `CYLSearchView.suggestionsTagView`). Each view talks to
 * Dart on `cyl_search/view_<id>`.
 */
class FlutterCylsearchPlugin : FlutterPlugin {

    private var resources: MethodChannel? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        val messenger = binding.binaryMessenger
        val context = binding.applicationContext
        resources = MethodChannel(messenger, "cyl_search/resources").apply {
            setMethodCallHandler { call, result -> cylResources(context, call, result) }
        }
        binding.platformViewRegistry.registerViewFactory("cyl_search/search_view", Factory(messenger) { context, args, channel ->
            CYLFlutterSearchView(context, args, channel)
        })
        binding.platformViewRegistry.registerViewFactory("cyl_search/search_bar_view", Factory(messenger) { context, args, channel ->
            CYLFlutterSearchBarView(context, args, channel)
        })
        binding.platformViewRegistry.registerViewFactory("cyl_search/tag_list_view", Factory(messenger) { context, args, channel ->
            CYLFlutterTagListView(context, args, channel)
        })
        binding.platformViewRegistry.registerViewFactory("cyl_search/placeholder_view", Factory(messenger) { context, args, channel ->
            CYLFlutterPlaceholderView(context, args, channel)
        })
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        resources?.setMethodCallHandler(null)
        resources = null
    }

    // The package-level calls: the core's `CYLSearchResources`. A change to a built-in store reaches the open pages
    // that list it through the core's history signal.
    private fun cylResources(context: Context, call: MethodCall, result: MethodChannel.Result) {
        val arguments = call.arguments as? Map<*, *> ?: emptyMap<Any, Any>()
        val name = arguments["name"] as? String ?: ""
        when (call.method) {
            "localizedString" -> result.success(
                CYLSearchResources.localizedString(context, arguments["key"] as? String ?: "", arguments["language"] as? String))
            "image" -> result.success(CYLSearchResources.imagePNGData(context, name))
            "availableSearchIconEngines" -> result.success(CYLSearchIconEngines.available)
            "suggestionCache" -> {
                val policy = CYLSearchSuggestionCachePolicy.named(arguments["policy"] as? String, CYLSearchSuggestionCachePolicy.None)
                val cache = CYLSearchResources.suggestionCache(context, policy, name)
                val query = arguments["query"] as? String
                when (arguments["call"]) {
                    "addQuery" -> query?.let { cache?.addQuery(it) }
                    "removeQuery" -> query?.let { cache?.removeQuery(it) }
                    "removeAllQueries" -> cache?.removeAllQueries()
                }
                result.success(cache?.cachedQueries().orEmpty())
            }
            else -> result.notImplemented()
        }
    }

    private class Factory(
        private val messenger: BinaryMessenger,
        private val make: (Context, Map<String, Any?>, MethodChannel) -> PlatformView,
    ) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
        @Suppress("UNCHECKED_CAST")
        override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
            // Flutter's context has no theme for these views (it resolved to a dark default: a black page, white text)
            // and the system setting can differ from the app's: the views use the Flutter app's brightness.
            val arguments = (args as? Map<String, Any?>) ?: emptyMap()
            val theme = themeFor(arguments["brightness"])
            return make(ContextThemeWrapper(context, theme), arguments, MethodChannel(messenger, "cyl_search/view_$viewId"))
        }
    }
}

/**
 * `CYLSearchView` in a container, open from the start (Dart pops its route in `onClose`).
 */
internal class CYLFlutterSearchView(context: Context, arguments: Map<String, Any?>, private val channel: MethodChannel) :
    PlatformView, CYLSearchViewDelegate {

    private val container = FrameLayout(context)
    private val searchView = CYLSearchView(context)
    private val resultsDataSource = CYLFlutterSearchResultsDataSource()
    private var appliedResults: List<String>? = null
    // The last history reported to Dart: an event goes out only for a change.
    private var reportedHistory: List<String> = emptyList()
    // The native copy of a store written in Dart (`CYLSearchView.suggestionCache` there).
    private val ownCache = CYLSearchMirroredSuggestionCache { call, query ->
        channel.invokeMethod("suggestionCacheCall", mapOf("call" to call, "query" to query))
    }
    private val settings = CYLSearchViewSettings(searchView) { key, completion -> completion(cylFlutterAssetDrawable(context, key)) }
    private var handlesNavigationButton = false
    private var reportsContent = false
    private var reportedListsContent = true
    private var appliedURLFieldInput = false
    private val contentReporter = ViewTreeObserver.OnGlobalLayoutListener { reportContent() }

    init {
        searchView.delegate = this
        // The page stays open after a submit: Dart decides what a submitted query does.
        searchView.closesOnSubmit = false
        apply(arguments)
        searchView.installInView(container)
        searchView.showSearch(false)
        reportedHistory = history()
        // The core's history signal: a submitted query, a clear and the trash button of its header. Only a changed history
        // reaches Dart.
        searchView.addHistoryDidChangeListener { reportHistory() }
        searchView.viewTreeObserver.addOnGlobalLayoutListener(contentReporter)
        container.addOnLayoutChangeListener { _, _, _, _, _, _, _, _, _ -> reportSearchBar() }
        searchView.searchBarView.addOnLayoutChangeListener { _, _, _, _, _, _, _, _, _ -> reportSearchBar() }
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "update" -> {
                    @Suppress("UNCHECKED_CAST")
                    val updated = call.arguments as? Map<String, Any?>
                    updated?.let { apply(it) }
                    result.success(null)
                }
                "beginRefreshing" -> {
                    searchView.beginRefreshing()
                    result.success(null)
                }
                "endRefreshing" -> {
                    searchView.endRefreshing()
                    result.success(null)
                }
                "isRefreshing" -> result.success(searchView.isRefreshing)
                "state" -> result.success(settings.state())
                "showSuggestions" -> {
                    searchView.showSuggestions()
                    result.success(null)
                }
                "dismissSuggestions" -> {
                    searchView.dismissSuggestions()
                    result.success(null)
                }
                "showEmptyView" -> {
                    settings.showEmptyView(call.arguments as? Map<*, *> ?: emptyMap<Any, Any>()) {
                        channel.invokeMethod("emptyViewButton", null)
                    }
                    result.success(null)
                }
                "hideEmptyView" -> {
                    searchView.hideEmptyView()
                    result.success(null)
                }
                "reloadResults" -> {
                    searchView.reloadResults()
                    result.success(null)
                }
                "setActive" -> {
                    val arguments = call.arguments as? Map<*, *>
                    searchView.setActive(arguments?.get("active") as? Boolean ?: true, arguments?.get("animated") as? Boolean ?: true)
                    result.success(null)
                }
                "history" -> result.success(history())
                "setCachedQueries" -> {
                    ownCache.replace((call.arguments as? List<*>)?.filterIsInstance<String>().orEmpty())
                    reportHistory()
                    result.success(null)
                }
                "addQuery", "removeQuery" -> {
                    (call.arguments as? String)?.let {
                        if (call.method == "addQuery") searchView.suggestionCache?.addQuery(it) else searchView.suggestionCache?.removeQuery(it)
                    }
                    result.success(null)
                }
                "clearHistory" -> {
                    searchView.clearSuggestionCache()
                    result.success(null)
                }
                "setQuery" -> {
                    val arguments = call.arguments as? Map<*, *>
                    searchView.setQuery(arguments?.get("query") as? String, arguments?.get("submit") as? Boolean ?: false)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    /**
     * The submitted queries in the page's cache, newest first (the history of the launch view).
     */
    private fun history(): List<String> = searchView.suggestionCache?.cachedQueries().orEmpty()

    /**
     * Tells Dart the history when it differs from the one it has.
     */
    private fun reportHistory() {
        val current = history()
        if (current == reportedHistory) return
        reportedHistory = current
        channel.invokeMethod("historyDidChange", mapOf("history" to current))
    }

    /**
     * Tells Dart where the bar ends, in dp: Dart lays the launch view, the dimming and the empty view from there down.
     */
    private fun reportSearchBar() {
        val density = container.resources.displayMetrics.density
        channel.invokeMethod("didLayoutSearchBar", mapOf("bottom" to searchView.searchBarMaxY / density.toDouble()))
    }

    private fun applyResults(results: List<String>?) {
        if (results == appliedResults) return
        appliedResults = results
        resultsDataSource.results = results.orEmpty()
        when {
            results == null -> searchView.resultsDataSource = null
            searchView.resultsDataSource == null -> searchView.resultsDataSource = resultsDataSource
            else -> searchView.reloadResults()
        }
    }

    private fun applySuggestionCache(arguments: Map<String, Any?>) {
        val policy = when (arguments["suggestionCachePolicy"]) {
            "none" -> CYLSearchSuggestionCachePolicy.None
            "userDefaults" -> CYLSearchSuggestionCachePolicy.UserDefaults
            "sandboxFile" -> CYLSearchSuggestionCachePolicy.SandboxFile
            else -> CYLSearchSuggestionCachePolicy.Database
        }
        val name = arguments["suggestionCacheName"] as? String ?: "CYLSearchView"
        if (policy != searchView.suggestionCachePolicy || name != searchView.suggestionCacheName) {
            searchView.suggestionCacheName = name
            searchView.suggestionCachePolicy = policy
        }
        // After the policy and the name, which each replace the store.
        searchView.useMirroredSuggestionCache(ownCache.takeIf { arguments["ownsSuggestionCache"] == true })
    }

    @Suppress("UNCHECKED_CAST")
    private fun apply(arguments: Map<String, Any?>) {
        // Results: a list sets the data source (and reloads the rows when it changed); null removes it.
        applyResults(arguments["results"] as? List<String>)
        // Refresh: the handler only reports the pull to Dart, which calls `endRefreshing` when it is done.
        val refreshEnabled = arguments["refreshEnabled"] as? Boolean ?: false
        if (refreshEnabled != (searchView.refreshHandler != null)) {
            searchView.refreshHandler = if (refreshEnabled) ({ channel.invokeMethod("refresh", null) }) else null
        }
        searchView.refreshHandler?.let {
            val mode = if (arguments["refreshTriggerMode"] == "onEdge") CYLRefreshTriggerMode.OnEdge else CYLRefreshTriggerMode.Anywhere
            CYLSearchView.setRefreshHandler(it, searchView.resultsTableView, mode)
        }
        (arguments["suggestions"] as? List<String>)?.let { searchView.suggestions = it }
        searchView.suggestionStyle = if (arguments["suggestionStyle"] == "tags") CYLSearchSuggestionStyle.Tags else CYLSearchSuggestionStyle.List
        searchView.searchBarView.placeholder = arguments["placeholder"] as? String
        (arguments["query"] as? String)?.takeIf { it != searchView.query }?.let { searchView.query = it }
        searchView.showsSuggestionsForEmptyQuery = arguments["showsSuggestionsForEmptyQuery"] as? Boolean ?: false
        searchView.submitsOnSuggestionSelection = arguments["submitsOnSuggestionSelection"] as? Boolean ?: false
        searchView.emptyResultsScenario =
            if (arguments["emptyResultsScenario"] == "noContent") CYLPlaceholderScenario.NoContent else CYLPlaceholderScenario.NoSearchResults
        searchView.showsEmptyResultsPlaceholder = arguments["showsEmptyResultsPlaceholder"] as? Boolean ?: false
        searchView.showsCopiedTextTag = arguments["showsCopiedTextTag"] as? Boolean ?: false
        applySuggestionCache(arguments)
        searchView.focusesSearchFieldOnShow = arguments["focusesSearchFieldOnShow"] as? Boolean ?: true
        searchView.showsSuggestionCacheHeader = arguments["showsSuggestionCacheHeader"] as? Boolean ?: true
        searchView.suggestionsFoldControl = cylFoldControl(arguments["suggestionsFoldControlPosition"], arguments["suggestionsFoldControlContent"])
        searchView.suggestionsFoldedRowCount = maxOf(0, (arguments["suggestionsFoldedRowCount"] as? Number)?.toInt() ?: 2)
        searchView.highlightsResultMatches = arguments["highlightsResultMatches"] as? Boolean ?: false
        searchView.resultMatchHighlightColor = (arguments["resultMatchHighlightColor"] as? Number)?.toInt()
        searchView.scrimColor = (arguments["scrimColor"] as? Number)?.toInt()
        searchView.supportsSwipeToDismissSearch = arguments["supportsSwipeToDismissSearch"] as? Boolean ?: false
        searchView.noResultsText = (arguments["noResultsText"] as? String)?.takeIf { it.isNotEmpty() }
        searchView.clearsQueryOnClose = arguments["clearsQueryOnClose"] as? Boolean ?: false
        handlesNavigationButton = arguments["handlesNavigationButton"] == true
        reportsContent = arguments["reportsContent"] == true
        // Last, so that a value set here wins over the ones above and over the init block.
        val pageSettings = arguments["pageSettings"] as? Map<*, *> ?: emptyMap<Any, Any>()
        // The launch view lists for the empty query; the value above must not take that away on a later update.
        if (pageSettings["showsSuggestionsLaunchView"] == true) searchView.showsSuggestionsForEmptyQuery = true
        settings.apply(pageSettings)
        // The address page (docs/web-view-support.md). The URL field preset first and once, when Dart turns it on, so
        // `selectsAllOnFocus` and `isURLField` sent beside it win; without a value they keep what the bar has.
        val urlFieldInput = arguments["urlFieldInput"] == true
        if (urlFieldInput && !appliedURLFieldInput) searchView.searchBarView.applyURLFieldInput()
        appliedURLFieldInput = urlFieldInput
        (arguments["selectsAllOnFocus"] as? Boolean)?.takeIf { it != searchView.searchBarView.selectsAllOnFocus }
            ?.let { searchView.searchBarView.selectsAllOnFocus = it }
        (arguments["isURLField"] as? Boolean)?.let { searchView.searchBarView.isURLField = it }
        // After the settings: `showsSuggestionsLaunchView` there turns the two sections off. The setters of the title and of
        // the hold filter the list again, so only a changed value is set.
        searchView.showsHistoryAndSuggestionsLaunchView = arguments["showsHistoryAndSuggestionsLaunchView"] == true
        val sectionTitle = arguments["suggestionsSectionTitle"] as? String
        if (sectionTitle != searchView.suggestionsSectionTitle) searchView.suggestionsSectionTitle = sectionTitle
        val holdsLaunchView = arguments["showsLaunchViewUntilTextChanges"] == true
        if (holdsLaunchView != searchView.showsLaunchViewUntilTextChanges) searchView.showsLaunchViewUntilTextChanges = holdsLaunchView
        reportContent()
    }

    // Tells Dart whether the page lists anything under the bar, when Dart has a content view to put there.
    private fun reportContent() {
        if (!reportsContent) return
        val lists = settings.state()["listsContent"] == true
        if (lists == reportedListsContent) return
        reportedListsContent = lists
        channel.invokeMethod("didChangeContent", mapOf("listsContent" to lists))
    }

    override fun searchViewWillShowEmptyView(searchView: CYLSearchView, emptyView: View) {
        channel.invokeMethod("willShowEmptyView", null)
    }

    override fun searchViewDidChangeFocus(searchView: CYLSearchView, focused: Boolean) {
        channel.invokeMethod("didChangeFocus", mapOf("focused" to focused))
    }

    override fun searchViewVoiceButtonClicked(searchView: CYLSearchView) {
        channel.invokeMethod("voiceButtonClicked", null)
    }

    override fun searchViewNavigationButtonClicked(searchView: CYLSearchView) {
        if (handlesNavigationButton) {
            channel.invokeMethod("navigationButtonClicked", null)
        } else {
            super<CYLSearchViewDelegate>.searchViewNavigationButtonClicked(searchView)
        }
    }

    override fun searchViewWillShow(searchView: CYLSearchView) {
        channel.invokeMethod("willShow", null)
    }

    override fun searchViewWillClose(searchView: CYLSearchView) {
        channel.invokeMethod("willClose", null)
    }

    override fun searchViewDidShow(searchView: CYLSearchView) {
        channel.invokeMethod("didShow", null)
    }

    override fun getView(): View = container

    override fun dispose() {
        searchView.viewTreeObserver.removeOnGlobalLayoutListener(contentReporter)
        channel.setMethodCallHandler(null)
    }

    override fun searchViewTextDidChange(searchView: CYLSearchView, text: String) {
        channel.invokeMethod("textDidChange", mapOf("text" to text))
    }

    override fun searchViewDidSubmitText(searchView: CYLSearchView, text: String): Boolean {
        // A tapped tag reports its text as a change before this submit (the core does), so Dart's results follow.
        channel.invokeMethod("didSubmit", mapOf("text" to text))
        return true
    }

    override fun searchViewDidSelectSuggestion(searchView: CYLSearchView, suggestion: String, index: Int) {
        channel.invokeMethod("didSelectSuggestion", mapOf("suggestion" to suggestion, "index" to index))
    }

    override fun searchViewDidClose(searchView: CYLSearchView) {
        channel.invokeMethod("didClose", null)
    }

    override fun searchViewDidSelectResult(searchView: CYLSearchView, result: Any) {
        val row = result as? CYLFlutterSearchResult ?: return
        channel.invokeMethod("didSelectResult", mapOf("result" to row.text, "index" to row.index))
    }
}

/**
 * One row of the results Dart sent: its text and its index in Dart's `results` list.
 */
internal data class CYLFlutterSearchResult(val text: String, val index: Int)

/**
 * The results data source of a `CYLFlutterSearchView`: Dart filters the results itself, so every query gets the list
 * Dart sent last.
 */
internal class CYLFlutterSearchResultsDataSource : CYLSearchViewDataSource {
    var results: List<String> = emptyList()

    override fun searchViewResultsForQuery(searchView: CYLSearchView, query: String): List<Any> =
        results.mapIndexed { index, text -> CYLFlutterSearchResult(text, index) }

    override fun searchViewConfigureResultCell(searchView: CYLSearchView, cell: CYLSearchSuggestionCell, result: Any) {
        // The core draws the match (`highlightsResultMatches`) after this row is configured.
        cell.textLabel.text = (result as? CYLFlutterSearchResult)?.text ?: return
    }
}

/**
 * The image of a Flutter asset key at this screen's density, null when the asset is missing. Flutter's resolution variants
 * (`2.0x/name.png`, `3.0x/name.png` beside the 1x file): the one for this screen, so a 30 x 18 image is 30 x 18 dp as on iOS,
 * not 30 px (11 dp on a 2.8 density screen).
 */
/** The theme of a platform view for Dart's `brightness`. */
private fun themeFor(brightness: Any?): Int = if (brightness == "dark") {
    androidx.appcompat.R.style.Theme_AppCompat_NoActionBar
} else {
    androidx.appcompat.R.style.Theme_AppCompat_Light_NoActionBar
}

private fun cylTypeface(weight: Int): android.graphics.Typeface =
    if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.P) {
        android.graphics.Typeface.create(android.graphics.Typeface.DEFAULT, weight, false)
    } else {
        android.graphics.Typeface.defaultFromStyle(if (weight >= 600) android.graphics.Typeface.BOLD else android.graphics.Typeface.NORMAL)
    }

private fun cylFlutterAssetDrawable(context: Context, key: String): android.graphics.drawable.Drawable? = try {
    val lookup = io.flutter.FlutterInjector.instance().flutterLoader().getLookupKeyForAsset(key)
    val ratio = Math.ceil(context.resources.displayMetrics.density.toDouble()).toInt().coerceIn(1, 3)
    val (stream, scale) = cylOpenAssetAtDensity(context, lookup, ratio)
    stream.use {
        android.graphics.BitmapFactory.decodeStream(it)?.let { bitmap ->
            bitmap.density = when {
                key.contains("@3x") -> 480
                key.contains("@2x") -> 320
                else -> 160 * scale
            }
            android.graphics.drawable.BitmapDrawable(context.resources, bitmap)
        }
    }
} catch (error: java.io.IOException) {
    null
}

/** The asset at `lookup` in its `ratio`x variant, else the nearest other one: the stream and its scale (1 for the 1x file). */
private fun cylOpenAssetAtDensity(context: Context, lookup: String, ratio: Int): Pair<java.io.InputStream, Int> {
    val slash = lookup.lastIndexOf('/')
    for (candidate in listOf(ratio, 3, 2).distinct().filter { it > 1 }) {
        try {
            return context.assets.open(lookup.substring(0, slash + 1) + "${candidate}.0x/" + lookup.substring(slash + 1)) to candidate
        } catch (error: java.io.IOException) {
            // No such variant: the next one.
        }
    }
    return context.assets.open(lookup) to 1
}

/**
 * `CYLSearchBarView` filling the platform view.
 */
internal class CYLFlutterSearchBarView(context: Context, arguments: Map<String, Any?>, private val channel: MethodChannel) :
    PlatformView, CYLSearchBarViewDelegate {

    /**
     * The core's editing bar when Dart asked for one at creation (`editingBar`), else a search bar.
     */
    private val bar: CYLSearchBarView = if (arguments["editingBar"] == true) {
        CYLSearchBarView.editingBar(context, arguments["placeholder"] as? String, arguments["actionTitle"] as? String ?: "Done")
    } else {
        CYLSearchBarView(context).also { if (arguments["bottomSearchBarStyle"] == true) it.applyBottomSearchBarStyle() }
    }

    /**
     * `embedsInNavigationBar` (read at creation, true unless Dart sends false): the bar sits in a toolbar, the Android navigation bar, and the core fills the
     * width beside the back arrow (CYLSearchBarView.embedInToolbar); `showsBackButton` adds the arrow, a tap calls Dart's
     * `onBackPressed` (method `didTapBackButton`). The platform view is then the toolbar.
     */
    private val toolbar: androidx.appcompat.widget.Toolbar? = if (arguments["embedsInNavigationBar"] != false) {
        androidx.appcompat.widget.Toolbar(context).also { target ->
            bar.embedInToolbar(target)
            // The core owns the back button and the width (CYLSearchBarView.showBackButton / hideBackButton): the arrow follows the
            // Flutter brightness, a tap takes the button out (animated) and then tells Dart, which pops the route.
            bar.backButtonDrawable = backArrow(context, arguments["brightness"] == "dark")
            bar.backButtonHandler = { bar.hideBackButton(true) { channel.invokeMethod("didTapBackButton", null) } }
            if (arguments["showsBackButton"] == true) {
                // The second-level page continues the first-level bar: it starts whole and the back button slides in once attached
                // (`animatesBackButton`, default true), or is in at once.
                val animated = arguments["animatesBackButton"] != false
                if (animated) bar.post { bar.showBackButton(true) } else bar.showBackButton(false)
            }
            // `pushesOnTap`: a tap on the field does not edit, the core brings the back button in and Dart pushes the second-level page.
            if (arguments["pushesOnTap"] == true) bar.onFirstLevelTap = { channel.invokeMethod("didTapFirstLevel", null) }
        }
    } else {
        // Kept where Dart put it: the core must not move it into the activity's toolbar (CYLSearchBarView.embedsInNavigationBar).
        bar.embedsInNavigationBar = false
        null
    }

    /**
     * `showsBackButton` as last applied; a later change animates the back button in or out (the core adjusts the width).
     */
    private var appliedShowsBack: Boolean = arguments["showsBackButton"] == true

    /**
     * Dart's `searches` as applied last.
     */
    private var appliedSearches: List<String> = emptyList()

    /**
     * True while Dart's `searches` replace the bar's own: the removals are not reported back.
     */
    private var syncingSearches = false

    /** Dart's `searchButtonImage` (an asset key, "" the core's magnifier) as applied last: decoded once per key. */
    private var appliedSearchButtonImage = ""

    /** Dart's optional settings (`options`). */
    private val barOptions = CYLFlutterBarOptions(bar) { key, done -> done(cylFlutterAssetDrawable(bar.context, key)) }

    private var appliedUsesDefault = false

    /** Dart's `brightness` the view's theme was built from. */
    private var appliedBrightness: Any? = arguments["brightness"]

    private val submitGate: CYLFlutterSubmitGate = CYLFlutterSubmitGate({ bar }) { text ->
        channel.invokeMethod("shouldSubmitText", mapOf("text" to text), object : MethodChannel.Result {
            override fun success(result: Any?) {
                if (result == true) approveSubmit(text)
            }

            override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) = Unit

            override fun notImplemented() = Unit
        })
    }

    private fun approveSubmit(text: String) {
        submitGate.approve(text)
    }

    private val appearanceImages = HashMap<String, android.graphics.drawable.Drawable?>()

    private fun appearanceImage(key: Any?): android.graphics.drawable.Drawable? =
        (key as? String)?.takeIf { it.isNotEmpty() }?.let { appearanceImages.getOrPut(it) { cylFlutterAssetDrawable(bar.context, it) } }

    init {
        bar.delegate = this
        if (bar.isEditingBar) {
            bar.editingSubmitHandler = { view, text ->
                channel.invokeMethod("didSubmitEditing", mapOf("text" to text))
                view.text = ""
            }
        }
        update(arguments)
        channel.setMethodCallHandler { call, result ->
            @Suppress("UNCHECKED_CAST")
            val callArguments = (call.arguments as? Map<String, Any?>) ?: emptyMap()
            val index = (callArguments["index"] as? Number)?.toInt() ?: -1
            when (call.method) {
                "update" -> update(callArguments)
                "beginNewSearch" -> bar.beginNewSearch()
                "completeSearch" -> bar.completeSearch()
                "addSearch" -> bar.addSearch(callArguments["text"] as? String ?: "")
                "selectSearch" -> bar.selectSearch(index)
                "removeSearch" -> bar.removeSearch(index)
                "setShowsCancelButton" ->
                    bar.setShowsCancelButton(callArguments["shows"] as? Boolean ?: false, callArguments["animated"] as? Boolean ?: true)
                "showKeyboard" -> bar.showKeyboard()
                "hideBackButton" -> bar.hideBackButton(callArguments["animated"] as? Boolean ?: true)
                "setText" -> bar.setText(callArguments["text"] as? String ?: "", callArguments["submit"] == true)
                "submit" -> return@setMethodCallHandler result.success(bar.submit())
                "performFirstLevelTap" -> bar.performFirstLevelTap()
                "hideKeyboard" -> bar.hideKeyboard()
                "setIconified" -> bar.setIconified(callArguments["iconified"] == true, callArguments["animated"] as? Boolean ?: true)
                // The core's goBack(): in a toolbar the back arrow's tap is the bridge's handler (out, then `didTapBackButton`);
                // without an arrow, the navigation button's tap.
                "goBack" -> bar.backButtonHandler?.invoke() ?: searchBarViewNavigationButtonClicked(bar)
                "submitFromKeyboard" -> bar.submitFromKeyboard()
                // The page load, followed by `bindLoadState` in Dart: the icon progress of the core's search icon animation.
                "setSearchIconLoadProgress" -> bar.searchIconLoadProgress = (callArguments["progress"] as? Number)?.toFloat() ?: 0f
                "availableSearchIconEngines" -> return@setMethodCallHandler result.success(bar.availableSearchIconEngines)
                "resolvedSearchIconEngine" -> return@setMethodCallHandler result.success(bar.resolvedSearchIconEngine)
                "submittedAddress" -> return@setMethodCallHandler result.success(bar.submittedAddress)
                "state" -> return@setMethodCallHandler result.success(mapOf(
                    "selectedIndex" to bar.selectedIndex,
                    "selectedSearchIndex" to bar.selectedSearchIndex,
                    "isEditingNewSearch" to bar.isEditingNewSearch,
                    "isBackButtonShown" to bar.isBackButtonShown,
                    "backButtonProgress" to bar.backButtonProgress.toDouble(),
                    "isEmbeddedInNavigationBar" to bar.embedsInToolbar,
                ))
                "focus" -> if (bar.isOnSecondLevelOrDeeperPage) bar.showKeyboard()
                "restartItemAnimation" -> bar.items.getOrNull(index)?.restartAnimation()
                "searches" -> return@setMethodCallHandler result.success(bar.searches)
                "selectedSearchIndex" -> return@setMethodCallHandler result.success(bar.selectedSearchIndex)
                else -> return@setMethodCallHandler result.notImplemented()
            }
            result.success(null)
        }
    }

    /** Everything Dart sends: the settings of `apply`, then the optional ones, so a value set there wins. */
    private fun update(arguments: Map<String, Any?>) {
        // The theme first, so that the colors Dart sends win over it: an app's light/dark switch reaches the view's own
        // context, and the core re-reads its default colors.
        val brightness = arguments["brightness"]
        val rethemed = brightness != appliedBrightness
        if (rethemed) {
            appliedBrightness = brightness
            (bar.context as? ContextThemeWrapper)?.let {
                // A new theme: setTheme lays the light one over the dark one, and what only the dark one defines stays.
                val theme = it.resources.newTheme()
                theme.setTo(it.baseContext.theme)
                theme.applyStyle(themeFor(brightness), true)
                it.theme.setTo(theme)
                getView().dispatchConfigurationChanged(it.resources.configuration)
            }
        }
        // The default first, so that every setting Dart sends wins over it.
        val usesDefault = arguments["usesDefaultAppearance"] == true
        if (usesDefault && (!appliedUsesDefault || rethemed)) bar.applyDefaultAppearance()
        appliedUsesDefault = usesDefault
        submitGate.asks = arguments["asksBeforeSubmit"] == true
        @Suppress("UNCHECKED_CAST")
        bar.setSearchButtonLook(arguments["searchButtonLook"] as? Map<String, Any?> ?: emptyMap())
        apply(arguments)
        barOptions.apply(arguments["options"] as? Map<*, *> ?: emptyMap<Any, Any>())
        // The scope bar is made again when its titles change: listen to the one there is now (Dart `onScopeButtonSelected`).
        bar.segmentedControl?.setOnCheckedChangeListener { group, id ->
            val index = group.indexOfChild(group.findViewById<View>(id))
            if (index >= 0) channel.invokeMethod("scopeButtonSelected", mapOf("index" to index))
        }
    }

    /**
     * Takes Dart's completed searches when Dart sent another list and it differs from the bar's own, unless a search
     * is being typed.
     */
    private fun applySearches(searches: List<String>) {
        if (bar.mode != CYLSearchBarMode.Multiple || bar.isEditingNewSearch || searches == appliedSearches) return
        appliedSearches = searches
        if (searches == bar.searches) return
        syncingSearches = true
        while (bar.searches.isNotEmpty()) {
            bar.removeSearch(bar.searches.size - 1)
        }
        searches.forEach { bar.addSearch(it) }
        syncingSearches = false
    }

    /**
     * The back arrow follows the Flutter app's brightness (white on the dark gradient, dark on the pale one): the
     * context theme is fixed at creation and would not follow a later change.
     */
    private fun backArrow(context: Context, dark: Boolean): android.graphics.drawable.Drawable? {
        val icon = ContextCompat.getDrawable(context, androidx.appcompat.R.drawable.abc_ic_ab_back_material) ?: return null
        val wrapped = androidx.core.graphics.drawable.DrawableCompat.wrap(icon.mutate())
        androidx.core.graphics.drawable.DrawableCompat.setTint(wrapped, if (dark) 0xFFFFFFFF.toInt() else 0xDE000000.toInt())
        return wrapped
    }

    private fun tintBackArrow(target: androidx.appcompat.widget.Toolbar, dark: Boolean) {
        val icon = target.navigationIcon ?: return
        val wrapped = androidx.core.graphics.drawable.DrawableCompat.wrap(icon.mutate())
        androidx.core.graphics.drawable.DrawableCompat.setTint(wrapped, if (dark) 0xFFFFFFFF.toInt() else 0xDE000000.toInt())
        target.navigationIcon = wrapped
    }

    private fun apply(arguments: Map<String, Any?>) {
        bar.pageDepth = (arguments["pageDepth"] as? Number)?.toInt()
        bar.focusesOnAppear = arguments["focusesOnAppear"] == true
        toolbar?.let { if (it.navigationIcon != null) tintBackArrow(it, arguments["brightness"] == "dark") }
        if (toolbar != null) {
            val shows = arguments["showsBackButton"] == true
            if (shows != appliedShowsBack) {
                appliedShowsBack = shows
                if (shows) bar.showBackButton(true) else bar.hideBackButton(true)
            }
            bar.onFirstLevelTap = if (arguments["pushesOnTap"] == true) ({ channel.invokeMethod("didTapFirstLevel", null) }) else null
        }
        val mode = if (arguments["mode"] == "multiple") CYLSearchBarMode.Multiple else CYLSearchBarMode.Single
        if (mode != bar.mode) bar.mode = mode
        @Suppress("UNCHECKED_CAST")
        val searches = (arguments["searches"] as? List<String>) ?: emptyList()
        applySearches(searches)
        bar.placeholder = arguments["placeholder"] as? String
        val text = arguments["text"] as? String
        if (bar.isEditingBar) {
            (arguments["actionTitle"] as? String)?.let { bar.cancelButtonTitle = it }
            // A new title to rename: the keyboard rises with it selected (iOS beginRenaming), once per new value.
            if (!text.isNullOrEmpty() && text != appliedText) {
                bar.text = text
                bar.post {
                    bar.showKeyboard()
                    bar.textField.selectAll()
                }
            }
            appliedText = text
            return
        }
        // Only a new value: a rebuild must not undo setText or what the person typed.
        text?.takeIf { it != appliedText && it != bar.text }?.let { bar.text = it }
        appliedText = text
        // A preset resets the whole field look, so it comes first and only when it changes: the appearance and the options
        // below are put on it again.
        val preset = CYLSearchBarPreset.entries.firstOrNull { it.name.equals(arguments["preset"] as? String, ignoreCase = true) }
        if (preset != appliedPreset) {
            appliedPreset = preset
            if (preset != null) {
                if (restoreFieldLook == null) restoreFieldLook = bar.saveFieldLook()
                bar.applyPreset(preset)
            } else {
                restoreFieldLook?.invoke()
                restoreFieldLook = null
            }
            barOptions.forgetApplied()
        }
        applyStyle(arguments)
        // A BottomSearchBar owns its look, its close button and its missing search button: the defaults below would undo them.
        val ownsLook = bar.isBottomSearchBar
        if (!ownsLook) bar.showsCancelButton = arguments["showsCancelButton"] as? Boolean ?: false
        if (preset == null && !ownsLook) {
            bar.fieldShadowOpacity = (arguments["fieldShadowOpacity"] as? Number)?.toFloat() ?: 0.06f
            bar.searchBarStyle = if (arguments["searchBarStyle"] == "plain") CYLSearchBarStyle.Plain else CYLSearchBarStyle.Bordered
        }
        if (preset == null && !ownsLook) {
            bar.searchIcon = if (arguments["showsSearchIcon"] as? Boolean == true) ContextCompat.getDrawable(bar.context, com.cyl.search.R.drawable.cyl_search_ic_search) else null
        }
        if (preset == null && !ownsLook && arguments["navigationFieldStyle"] == true) bar.applyNavigationFieldStyle()
        // The URL field preset once, when Dart turns it on: the options (`selectsAllOnFocus`, `isURLField`, the keyboard)
        // are applied after this function and win over it.
        val urlFieldInput = arguments["urlFieldInput"] == true
        if (urlFieldInput && !appliedURLFieldInput) bar.applyURLFieldInput()
        appliedURLFieldInput = urlFieldInput
        bar.isLoading = arguments["isLoading"] as? Boolean ?: false
        bar.showsBackForwardButtons = arguments["showsBackForwardButtons"] as? Boolean ?: false
        bar.canGoBack = arguments["canGoBack"] as? Boolean ?: true
        bar.canGoForward = arguments["canGoForward"] as? Boolean ?: true
        bar.backForwardButtonStyle =
            if (arguments["backForwardButtonStyle"] == "liquidGlass") CYLSearchBarBackForwardButtonStyle.LiquidGlass else CYLSearchBarBackForwardButtonStyle.Flat
        if (!ownsLook) bar.cancelButtonStyle =
            if (arguments["cancelButtonStyle"] == "icon") CYLSearchBarCancelButtonStyle.Icon else CYLSearchBarCancelButtonStyle.Text
        bar.searchEngineURLTemplate = arguments["searchEngineURLTemplate"] as? String ?: CYLSearchURLCompletion.DEFAULT_SEARCH_ENGINE_URL_TEMPLATE
        // The core's default search button: shown unless Dart hides it; with a Dart handler a tap goes to Dart (`didTapSearchButton`),
        // else the core submits (`didSubmit`).
        if (!ownsLook) bar.showsSearchButton = arguments["showsSearchButton"] as? Boolean ?: true
        bar.searchButtonStyle = if (arguments["searchButtonStyle"] == "text") CYLSearchBarSearchButtonStyle.Text else CYLSearchBarSearchButtonStyle.Icon
        if (bar.searchButtonTitle != arguments["searchButtonTitle"]) bar.searchButtonTitle = arguments["searchButtonTitle"] as? String
        val buttonImage = arguments["searchButtonImage"] as? String ?: ""
        if (buttonImage != appliedSearchButtonImage) {
            appliedSearchButtonImage = buttonImage
            bar.searchButtonImage = if (buttonImage.isEmpty()) null else cylFlutterAssetDrawable(bar.context, buttonImage)
        }
        bar.searchButtonHandler = if (arguments["hasSearchButtonHandler"] == true) ({ view -> channel.invokeMethod("didTapSearchButton", mapOf("text" to view.text.orEmpty())) }) else null
        @Suppress("UNCHECKED_CAST")
        val items = (arguments["items"] as? List<Map<String, Any?>>) ?: emptyList()
        // Rebuilt only when Dart sends other items, so a rebuild of the widget keeps the native selection; a change of
        // animationLoops or animationSpeed alone keeps the items (the core's setItems).
        if (items != appliedItems) {
            appliedItems = items
            bar.setItems(items)
        }
    }

    private var appliedItems: List<Map<String, Any?>> = emptyList()
    private var appliedPreset: CYLSearchBarPreset? = null
    private var appliedURLFieldInput = false
    private var restoreFieldLook: (() -> Unit)? = null

    /**
     * The QMUI style options of the bar (iOS `CYLSearchBar` members, here on `CYLSearchBarView`): appearance first, so
     * an option set beside it wins; margins in dp for both states.
     */
    private fun applyStyle(arguments: Map<String, Any?>) {
        (arguments["appearance"] as? Map<*, *>)?.let {
            // An image set on the bar itself wins; the bar options load an image only when it changes, so leave it alone here.
            val options = arguments["options"] as? Map<*, *> ?: emptyMap<Any, Any>()
            bar.appearanceStyle = appearance(it).also { style ->
                if (options.containsKey("clearImage")) style.clearIcon = null
                if (options.containsKey("fieldBackgroundImage")) style.textFieldBackgroundImage = null
            }
        }
        if (appliedPreset == null) bar.centersPlaceholder = arguments["centersPlaceholder"] as? Boolean ?: false
        (arguments["placeholderColor"] as? Number)?.let { bar.placeholderColor = it.toInt() }
        (arguments["textColor"] as? Number)?.let { bar.textColor = it.toInt() }
        (arguments["fontSize"] as? Number)?.let { bar.fontSize = it.toFloat() }
        bar.cancelButtonFontSize = (arguments["cancelButtonFontSize"] as? Number)?.toFloat()
        val field = rects(arguments["textFieldMargins"], arguments["activeTextFieldMargins"])
        bar.textFieldMarginsProvider = field?.let { (rest, active) -> { _, isActive -> if (isActive) active else rest } }
        val cancel = rects(arguments["cancelButtonMargins"], arguments["activeCancelButtonMargins"])
        bar.cancelButtonMarginsProvider = cancel?.let { (rest, active) -> { _, isActive -> if (isActive) active else rest } }
    }

    private fun appearance(map: Map<*, *>): CYLSearchBarAppearance = CYLSearchBarAppearance().also {
        it.fieldBackgroundColor = (map["fieldBackgroundColor"] as? Number)?.toInt()
        it.fieldBorderColor = (map["fieldBorderColor"] as? Number)?.toInt()
        (map["fieldCornerRadius"] as? Number)?.let { radius -> it.fieldCornerRadius = radius.toFloat() }
        it.tintColor = (map["tintColor"] as? Number)?.toInt()
        it.barBackgroundColor = (map["barBackgroundColor"] as? Number)?.toInt()
        it.cancelTitle = map["cancelTitle"] as? String
        (map["font"] as? Map<*, *>)?.let { font ->
            it.fontSize = (font["size"] as? Number)?.toFloat()
            it.font = (font["weight"] as? Number)?.let { weight -> cylTypeface(weight.toInt()) }
        }
        it.searchIcon = appearanceImage(map["searchIconImage"])
        it.clearIcon = appearanceImage(map["clearIconImage"])
        it.textFieldBackgroundImage = appearanceImage(map["textFieldBackgroundImage"])
        it.barBackgroundImage = appearanceImage(map["barBackgroundImage"])
        it.barBorderColor = (map["barBorderColor"] as? Number)?.toInt()
        it.hidesBarBackground = map["hidesBarBackground"] as? Boolean ?: true
    }

    /**
     * Dart's [left, top, right, bottom] lists as dp rectangles (rest, active), or null when both are zero.
     */
    private fun rects(rest: Any?, active: Any?): Pair<Rect, Rect>? {
        fun rect(value: Any?): Rect {
            val list = (value as? List<*>)?.mapNotNull { (it as? Number)?.toInt() } ?: return Rect()
            return if (list.size == 4) Rect(list[0], list[1], list[2], list[3]) else Rect()
        }
        val pair = rect(rest) to rect(active)
        return if (pair.first == Rect() && pair.second == Rect()) null else pair
    }

    /**
     * Dart's `text` as applied last.
     */
    private var appliedText: String? = null

    override fun searchBarViewDidSelectItem(searchBarView: CYLSearchBarView, item: CYLSearchBarItem) {
        channel.invokeMethod("didSelectItem", mapOf("index" to item.index, "selected" to item.isSelected))
    }

    override fun searchBarViewShouldBeginEditing(searchBarView: CYLSearchBarView): Boolean = barOptions.isEditable

    override fun searchBarViewShouldSubmitText(searchBarView: CYLSearchBarView, text: String): Boolean = submitGate.allows(text)

    override fun searchBarViewDidTapWhileNotEditable(searchBarView: CYLSearchBarView) {
        channel.invokeMethod("didTapWhileNotEditable", null)
    }

    override fun searchBarViewDidBeginEditing(searchBarView: CYLSearchBarView) {
        channel.invokeMethod("didBeginEditing", null)
    }

    override fun searchBarViewDidEndEditing(searchBarView: CYLSearchBarView) {
        channel.invokeMethod("didEndEditing", null)
    }

    override fun searchBarViewVoiceButtonClicked(searchBarView: CYLSearchBarView) {
        channel.invokeMethod("didTapVoiceButton", null)
    }

    override fun searchBarViewNavigationButtonClicked(searchBarView: CYLSearchBarView) {
        channel.invokeMethod("didTapNavigationButton", null)
    }

    override fun searchBarViewDidChangeIconified(searchBarView: CYLSearchBarView, iconified: Boolean) {
        channel.invokeMethod("didChangeIconified", mapOf("iconified" to iconified))
    }

    override fun getView(): View = toolbar ?: bar

    override fun dispose() {
        channel.setMethodCallHandler(null)
    }

    override fun searchBarViewTextDidChange(searchBarView: CYLSearchBarView, text: String) {
        channel.invokeMethod("textDidChange", mapOf("text" to text))
    }

    override fun searchBarViewSearchButtonClicked(searchBarView: CYLSearchBarView) {
        if (searchBarView.isEditingBar) return
        channel.invokeMethod("didSubmit", mapOf("text" to searchBarView.text.orEmpty()))
        searchBarView.hideKeyboard()
    }

    override fun searchBarViewBackButtonClicked(searchBarView: CYLSearchBarView) {
        channel.invokeMethod("didClickBackButton", null)
    }

    override fun searchBarViewForwardButtonClicked(searchBarView: CYLSearchBarView) {
        channel.invokeMethod("didClickForwardButton", null)
    }

    override fun searchBarViewStopButtonClicked(searchBarView: CYLSearchBarView) {
        channel.invokeMethod("didClickStopButton", null)
    }

    override fun searchBarViewCancelButtonClicked(searchBarView: CYLSearchBarView) {
        channel.invokeMethod("didCancel", null)
    }

    override fun searchBarViewTextDidChange(searchBarView: CYLSearchBarView, text: String, index: Int) {
        channel.invokeMethod("textDidChangeAtIndex", mapOf("text" to text, "index" to index))
    }

    override fun searchBarViewDidCompleteSearch(searchBarView: CYLSearchBarView, text: String, index: Int) {
        channel.invokeMethod("didCompleteSearch", mapOf("text" to text, "index" to index))
    }

    override fun searchBarViewDidRemoveSearchAtIndex(searchBarView: CYLSearchBarView, index: Int) {
        if (syncingSearches) return
        channel.invokeMethod("didRemoveSearch", mapOf("index" to index))
    }

    override fun searchBarViewDidSelectSearch(searchBarView: CYLSearchBarView, text: String, index: Int) {
        channel.invokeMethod("didSelectSearch", mapOf("text" to text, "index" to index))
    }
}

/**
 * CollectionViewClassifyMenu's `CYLTagListView` filling the platform view, one section of tags from Dart: their titles
 * and ids, the selection, the header (title and clear button) and editing mode (crosses, dragging, rename requests).
 * It reports the height its tags need at the view's width (`didChangeHeight`, in dp), again after folding, unfolding
 * and editing.
 */
internal class CYLFlutterTagListView(context: Context, arguments: Map<String, Any?>, private val channel: MethodChannel) :
    PlatformView, CYLMenuDataSource, CYLMenuDelegate {

    private var reportedHeight = -1f
    private var titles: List<String> = emptyList()
    private var ids: List<String> = emptyList()
    private var selected: Set<String> = emptySet()
    private var sectionTitle = ""
    private var showsClearButton = false
    private var showsRefreshButton = false
    private var columns = 0
    private var backgroundStyle = ""
    private var tagCornerRadius: Float? = null
    private var tagImages: List<String> = emptyList()
    // The screen-reader label of each tag image, parallel to tagImages ('' none); param tagImageLabels.
    private var tagImageLabels: List<String> = emptyList()
    // The subtitle of each tag (param tagSubtitles, '' none): a long press shows it in a callout with an arrow.
    private var tagSubtitles: List<String> = emptyList()
    // Param titleMaxLines: 1 single line (the default), 0 no limit, n at most n lines (ClassifyMenu `CYLTagTitleMaxLines`).
    private var titleMaxLines = 1
    private val loadedImages = HashMap<String, android.graphics.drawable.Drawable>()
    private val appContext: Context = context
    private var supportsRenaming = false

    private val tagListView = object : CYLTagListView(context) {
        override fun onSizeChanged(w: Int, h: Int, oldw: Int, oldh: Int) {
            super.onSizeChanged(w, h, oldw, oldh)
            reportHeight()
        }
    }

    private val flowingStyle: CYLMenuStyle? = tagListView.style?.copy()

    init {
        tagListView.showsSectionHeaders = false
        // The Flutter page shows through, as around any other widget.
        tagListView.style = tagListView.style?.copy()?.apply { backgroundColor = android.graphics.Color.TRANSPARENT }
        tagListView.menuDataSource = this
        tagListView.menuDelegate = this
        // The host adds tags through its editing bar, as the iOS example does: no add control of the list's own.
        tagListView.showsAddItemViewWhileEditing = false
        // Renaming is the host's: the list asks, Dart renames by id and sends the new titles.
        tagListView.renameRequestHandler = { indexPath, title ->
            channel.invokeMethod("didRequestRename", mapOf("index" to indexPath.item, "id" to idAt(indexPath.item), "title" to title))
        }
        apply(arguments)
        channel.setMethodCallHandler { call, result ->
            @Suppress("UNCHECKED_CAST")
            if (call.method == "update") (call.arguments as? Map<String, Any?>)?.let { apply(it) }
            result.success(null)
        }
    }

    private fun idAt(index: Int): String = ids.getOrNull(index)?.takeIf { it.isNotEmpty() } ?: titles.getOrElse(index) { "" }

    @Suppress("UNCHECKED_CAST")
    private fun apply(arguments: Map<String, Any?>) {
        tagListView.foldControl = cylFoldControl(arguments["foldControlPosition"], arguments["foldControlContent"])
        tagListView.defaultVisibleRows = maxOf(0, (arguments["foldedRowCount"] as? Number)?.toInt() ?: 2)
        tagListView.selectionMode = if (arguments["selectionMode"] == "multiple") {
            CYLMenuSelectionMode.CYLMenuSelectionModeMultiple
        } else {
            CYLMenuSelectionMode.CYLMenuSelectionModeNone
        }
        tagListView.allowsEmptySelection = true
        sectionTitle = arguments["sectionTitle"] as? String ?: ""
        showsClearButton = arguments["showsClearButton"] as? Boolean ?: false
        showsRefreshButton = arguments["showsRefreshButton"] as? Boolean ?: false
        columns = maxOf(0, (arguments["columns"] as? Number)?.toInt() ?: 0)
        backgroundStyle = arguments["backgroundStyle"] as? String ?: ""
        tagCornerRadius = (arguments["tagCornerRadius"] as? Number)?.toFloat()
        tagImages = (arguments["tagImages"] as? List<String>) ?: emptyList()
        tagImageLabels = (arguments["tagImageLabels"] as? List<String>) ?: emptyList()
        tagSubtitles = (arguments["tagSubtitles"] as? List<String>) ?: emptyList()
        titleMaxLines = (arguments["titleMaxLines"] as? Number)?.toInt() ?: 1
        // A callout for the subtitles; the default (reorder where editable, else report) when no tag has one.
        tagListView.longPressAction = if (tagSubtitles.any { it.isNotEmpty() }) {
            CYLTagLongPressActions.first(listOf(CYLTagLongPressActions.reorder, CYLTagLongPressActions.callout))
        } else {
            CYLTagLongPressActions.makeDefault()
        }
        applyListStyle()
        loadTagImages()
        supportsRenaming = arguments["supportsRenaming"] as? Boolean ?: false
        titles = (arguments["tags"] as? List<String>) ?: emptyList()
        ids = (arguments["tagIds"] as? List<String>) ?: emptyList()
        selected = ((arguments["selectedIds"] as? List<String>) ?: emptyList()).toSet()
        tagListView.showsSectionHeaders = sectionTitle.isNotEmpty() || showsClearButton || showsRefreshButton
        tagListView.reloadMenuData()
        val editing = arguments["editing"] as? Boolean ?: false
        if (editing != tagListView.isEditing) tagListView.setEditing(editing, false)
        applySelection()
        reportHeight()
    }

    /** The list's style for `columns` and `showsRefreshButton` (a style assignment replaces the icon, so it is applied together). */
    private fun applyListStyle() {
        // The search bar core's default tag look (capsule tags, light border, bold header, 16 dp inset), customizable through
        // CYLSearchTagListStyle.
        val base = if (columns > 0) {
            CYLMenuStyle.gridStyleWithNumberOfItemsPerRow(columns).apply { CYLSearchTagListStyle.applyGrid(this, appContext) }
        } else {
            (flowingStyle?.copy() ?: CYLMenuStyle()).apply {
                // The core's radius is one value for every list: set it for this list's defaults only.
                val shared = CYLSearchTagListStyle.tagCornerRadius
                CYLSearchTagListStyle.tagCornerRadius = tagCornerRadius ?: shared
                CYLSearchTagListStyle.applyDefaults(this, appContext)
                CYLSearchTagListStyle.tagCornerRadius = shared
            }
        }
        base.backgroundColor = android.graphics.Color.TRANSPARENT
        base.titleMaxLines = if (titleMaxLines <= 0) CYLTagTitleMaxLines.UNLIMITED else titleMaxLines
        // "liquidGlass" or flat (CYLSearchTagListStyle.applyBackgroundStyle, iOS `applyBackgroundStyle(named:to:)`).
        CYLSearchTagListStyle.applyBackgroundStyle(backgroundStyle, base)
        if (showsRefreshButton) CYLSearchTagListHeader.applyRefreshIcon(appContext, base)
        tagListView.style = base
    }

    /** Loads the tag images (Flutter asset keys, '' none) once; the list reloads when one arrives. */
    private fun loadTagImages() {
        tagImages.filter { it.isNotEmpty() && it !in loadedImages }.distinct().forEach { key ->
            cylFlutterAssetDrawable(appContext, key)?.let { loadedImages[key] = it }
        }
    }

    private fun applySelection() {
        if (tagListView.selectionMode != CYLMenuSelectionMode.CYLMenuSelectionModeMultiple) return
        tagListView.selectedIndexPaths = titles.indices.filter { idAt(it) in selected }.map { CYLIndexPath(it, 0) }
    }

    // CYLMenuDataSource

    override fun numberOfSectionsInMenu() = 1
    override fun menuNumberOfItemsInSection(section: Int) = titles.size
    override fun menuTitleForSection(section: Int) = sectionTitle
    override fun menuTitleForItemAtIndexPath(indexPath: CYLIndexPath) = titles.getOrElse(indexPath.item) { "" }
    override fun menuSubtitleForItemAtIndexPath(indexPath: CYLIndexPath): String? =
        tagSubtitles.getOrNull(indexPath.item)?.takeIf { it.isNotEmpty() }
    override fun menuIdentifierForItemAtIndexPath(indexPath: CYLIndexPath): String = idAt(indexPath.item)
    override fun menuShowsClearButtonForSection(section: Int) = showsClearButton && !showsRefreshButton
    override fun menuShowsMoreButtonInSection(section: Int) = showsRefreshButton
    override fun menuAccessibilityLabelForMoreButtonInSection(section: Int) = CYLSearchTagListHeader.refreshLabel(appContext)
    // A tag image with a label is the image badge (the "hot" picture). CYLBadge draws no picture on Android yet, so
    // the label is the text of a CYLBadge badge; a picture without a label stays the tag's image.
    override fun menuImageForItemAtIndexPath(indexPath: CYLIndexPath): android.graphics.drawable.Drawable? =
        if (menuBadgeValueForItemAtIndexPath(indexPath) != null) null else loadedImages[tagImages.getOrNull(indexPath.item).orEmpty()]
    override fun menuBadgeValueForItemAtIndexPath(indexPath: CYLIndexPath): String? =
        tagImageLabels.getOrNull(indexPath.item)?.takeIf { it.isNotEmpty() && !tagImages.getOrNull(indexPath.item).isNullOrEmpty() }
    override fun supportsRenamingItems() = supportsRenaming
    override fun menuRenameItemAtIndexPath(indexPath: CYLIndexPath, title: String) = Unit
    override fun supportsMovingItems() = true
    override fun menuMoveItemAtIndexPath(sourceIndexPath: CYLIndexPath, toIndexPath: CYLIndexPath) {
        val from = sourceIndexPath.item
        val to = toIndexPath.item
        titles = titles.toMutableList().apply { add(to, removeAt(from)) }
        if (ids.size == titles.size) ids = ids.toMutableList().apply { add(to, removeAt(from)) }
        channel.invokeMethod("didMoveTag", mapOf("from" to from, "to" to to))
    }
    override fun menuRemoveItemAtIndexPath(indexPath: CYLIndexPath) {
        val index = indexPath.item
        val id = idAt(index)
        titles = titles.filterIndexed { i, _ -> i != index }
        if (ids.size > index) ids = ids.filterIndexed { i, _ -> i != index }
        channel.invokeMethod("didDeleteTag", mapOf("index" to index, "id" to id))
    }

    // CYLMenuDelegate

    override fun menuDidSelectItemAtIndexPath(menu: Any, indexPath: CYLIndexPath) {
        val index = indexPath.item
        val id = idAt(index)
        val nowSelected = tagListView.selectionMode == CYLMenuSelectionMode.CYLMenuSelectionModeMultiple
        if (nowSelected) selected = selected + id
        channel.invokeMethod("didSelectTag", mapOf("index" to index, "title" to titles.getOrElse(index) { "" }, "id" to id, "selected" to nowSelected))
    }

    override fun menuDidDeselectItemAtIndexPath(menu: Any, indexPath: CYLIndexPath) {
        val index = indexPath.item
        val id = idAt(index)
        selected = selected - id
        channel.invokeMethod("didSelectTag", mapOf("index" to index, "title" to titles.getOrElse(index) { "" }, "id" to id, "selected" to false))
    }

    override fun menuDidTapClearButtonInSection(menu: Any, section: Int) {
        channel.invokeMethod("didTapClearButton", mapOf("section" to section))
    }
    override fun menuDidTapMoreButtonInSection(menu: Any, section: Int) {
        channel.invokeMethod("didTapRefreshButton", mapOf("section" to section))
    }
    override fun menuDidChangeContentHeight(menu: Any, height: Float) = reportHeight()
    override fun menuDidChangeExpanded(menu: Any, expanded: Boolean, inSection: Int) = reportHeight()
    override fun menuDidChangeEditing(menu: Any, editing: Boolean) = reportHeight()

    // A drag of a tag or a smear selection: Dart claims the pointer in the gesture arena while it lasts (didChangeDragging),
    // so a Flutter scroll view around the list does not scroll with it, as the mini program's content page holds.
    private var reordering = false
    private var smearing = false
    private var reportedDragging = false

    override fun menuDidChangeReordering(menu: Any, reordering: Boolean) {
        this.reordering = reordering
        reportDragging()
    }

    override fun menuDidChangeSmearing(menu: Any, smearing: Boolean) {
        this.smearing = smearing
        reportDragging()
    }

    private fun reportDragging() {
        val dragging = reordering || smearing
        if (dragging == reportedDragging) return
        reportedDragging = dragging
        channel.invokeMethod("didChangeDragging", mapOf("dragging" to dragging))
    }

    private fun reportHeight() {
        val width = tagListView.width / tagListView.resources.displayMetrics.density
        if (width <= 0f) return
        // The list's own content height includes a folded inline row that `heightThatFitsWidth` can leave out.
        val height = kotlin.math.ceil(maxOf(tagListView.heightThatFitsWidth(width), tagListView.contentHeight))
        if (height != reportedHeight) {
            reportedHeight = height
            channel.invokeMethod("didChangeHeight", mapOf("height" to height.toDouble()))
        }
    }

    override fun getView(): View = tagListView

    override fun dispose() {
        channel.setMethodCallHandler(null)
    }
}

/**
 * CYLTableViewPlaceHolder's `CYLPlaceholderView` centred in the platform view: the image of a `CYLPlaceholderStyle`
 * (by name) above a text.
 */
internal class CYLFlutterPlaceholderView(context: Context, arguments: Map<String, Any?>, private val channel: MethodChannel) :
    PlatformView {

    private val container = FrameLayout(context)

    init {
        apply(arguments)
        channel.setMethodCallHandler { call, result ->
            @Suppress("UNCHECKED_CAST")
            if (call.method == "update") (call.arguments as? Map<String, Any?>)?.let { apply(it) }
            result.success(null)
        }
    }

    private fun apply(arguments: Map<String, Any?>) {
        val name = arguments["placeholderStyle"] as? String ?: "empty"
        val style = CYLPlaceholderStyle.entries.firstOrNull { it.name.equals(name, ignoreCase = true) } ?: CYLPlaceholderStyle.Empty
        container.removeAllViews()
        val placeholder = CYLPlaceholderView(container.context, style, arguments["text"] as? String ?: "").apply { reportsContentSize = true }
        container.addView(placeholder, FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.WRAP_CONTENT, android.view.Gravity.CENTER))
    }

    override fun getView(): View = container

    override fun dispose() {
        channel.setMethodCallHandler(null)
    }
}

/**
 * The fold control for a Dart `CYLTagFoldControlPosition` and `CYLTagFoldControlContent` name; an inline icon by default.
 */
internal fun cylFoldControl(position: Any?, content: Any?) = com.cyl.classifymenu.CYLMenuFoldControl().apply {
    this.position = when (position) {
        "none" -> com.cyl.classifymenu.CYLMenuFoldControlPosition.NONE
        "bottom", "footer" -> com.cyl.classifymenu.CYLMenuFoldControlPosition.FOOTER
        "topTrailing", "headerTrailing" -> com.cyl.classifymenu.CYLMenuFoldControlPosition.HEADER_TRAILING
        "topLeading", "headerLeading" -> com.cyl.classifymenu.CYLMenuFoldControlPosition.HEADER_LEADING
        else -> com.cyl.classifymenu.CYLMenuFoldControlPosition.TAIL
    }
    this.content = when (content) {
        "iconAndTitle" -> com.cyl.classifymenu.CYLMenuFoldControlContent.CYLMenuFoldControlContentIconAndTitle
        "title" -> com.cyl.classifymenu.CYLMenuFoldControlContent.CYLMenuFoldControlContentTitle
        else -> com.cyl.classifymenu.CYLMenuFoldControlContent.CYLMenuFoldControlContentIcon
    }
}

