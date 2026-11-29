package com.cyl.search

import android.content.Context
import android.graphics.drawable.Drawable
import com.cyl.placeholder.CYLPlaceholderScenario

/**
 * The optional settings of a `CYLSearchView` as one map, for a host that sends plain values (the Flutter and React Native
 * packages): a key that is left out gives the view back what it had before the key was first set.
 */
class CYLSearchViewSettings(
    private val view: CYLSearchView,
    private val loadImage: (location: String, completion: (Drawable?) -> Unit) -> Unit,
) {

    private val applied = HashMap<String, Any>()
    private val restores = HashMap<String, () -> Unit>()
    private var values: Map<*, *> = emptyMap<Any, Any>()

    /**
     * Applies the map. Keys are the iOS property names; colors are an ARGB number or "#RRGGBB" / "#AARRGGBB", enums their
     * names in any case, `animationDuration` seconds. `suggestionMatches` lists the suggestions the host's own
     * `suggestionFilter` accepts; `resultsHeaderTitle` is what its `resultsHeaderTitleProvider` answers for
     * `resultsHeaderQuery`; an empty `suggestionImage` shows no icon.
     */
    fun apply(map: Map<*, *>) {
        values = map
        set("dividerColor", { view.dividerColor }, { view.dividerColor = it }, ::color)
        set("backgroundColor", { view.pageBackgroundColor }, { view.pageBackgroundColor = it }, ::color)
        set("resultsHeaderTextColor", { view.resultsHeaderTextColor }, { view.resultsHeaderTextColor = it }, ::color)
        set("suggestionImageTintColor", { view.suggestionImageTintColor }, { view.suggestionImageTintColor = it }, ::color)
        set("suggestionBackgroundColor", { view.suggestionBackgroundColor }, { view.suggestionBackgroundColor = it }, ::color)
        set("suggestionTextColor", { view.suggestionTextColor }, { view.suggestionTextColor = it }, ::color)
        set("suggestionLineBreakMode", { view.suggestionLineBreakMode }, { view.suggestionLineBreakMode = it }) {
            named(CYLLineBreakMode.entries, it)
        }
        set("suggestionCacheFooterTitle", { view.suggestionCacheFooterTitle }, { view.suggestionCacheFooterTitle = it }) {
            it as? String
        }
        set("showsEmptySuggestionsPlaceholder", { view.showsEmptySuggestionsPlaceholder },
            { view.showsEmptySuggestionsPlaceholder = it; view.showSuggestions() }) { it as? Boolean }
        set("emptySuggestionsScenario", { view.emptySuggestionsScenario },
            { view.emptySuggestionsScenario = it; view.showSuggestions() }) { named(CYLPlaceholderScenario.entries, it) }
        set("animationDuration", { view.animationDuration }, { view.animationDuration = it }) { (it as? Number)?.toDouble() }
        set("closesOnSubmit", { view.closesOnSubmit }, { view.closesOnSubmit = it }) { it as? Boolean }
        set("showsSuggestionsLaunchView", { view.showsSuggestionsLaunchView }, { view.showsSuggestionsLaunchView = it }) {
            it as? Boolean
        }
        set("alwaysShowsSearchResultsController", { view.alwaysShowsSearchResultsController },
            { view.alwaysShowsSearchResultsController = it }) { it as? Boolean }
        set("showsVoiceButton", { view.searchBarView.showsVoiceButton }, { view.searchBarView.showsVoiceButton = it }) {
            it as? Boolean
        }
        set("suggestionFilter", { view.suggestionFilter }, { view.suggestionFilter = it }) { matches ->
            (matches as? Boolean)?.takeIf { it }?.let { _ -> { suggestion: String, _: String -> suggestion in suggestionMatches } }
        }
        applyMatches()
        applyHeader()
        applyImage()
    }

    private var suggestionMatches: Set<String> = emptySet()
    private var header: Pair<String, String>? = null
    private var headerProvider: ((String) -> String?)? = null

    private fun applyMatches() {
        val matches = (values["suggestionMatches"] as? List<*>)?.filterIsInstance<String>()?.toSet() ?: emptySet()
        if (matches == suggestionMatches) return
        suggestionMatches = matches
        view.showSuggestions()
    }

    private fun applyHeader() {
        val title = values["resultsHeaderTitle"] as? String
        val next = title?.let { it to (values["resultsHeaderQuery"] as? String).orEmpty() }
        if (next == header) return
        header = next
        if (next == null) {
            if (view.resultsHeaderTitleProvider === headerProvider) view.resultsHeaderTitleProvider = null
            headerProvider = null
            return
        }
        // Assigned again for each answer: the assignment is what redraws the header.
        val provider: (String) -> String? = { query -> next.first.takeIf { query == next.second } }
        headerProvider = provider
        view.resultsHeaderTitleProvider = provider
    }

    // An image loads once per location; taking the key back restores the icon the view had.
    private fun applyImage() {
        val location = values["suggestionImage"] as? String
        if (location == applied["suggestionImage"]) return
        if (location == null) {
            applied.remove("suggestionImage")
            restores.remove("suggestionImage")?.invoke()
            return
        }
        if ("suggestionImage" !in restores) {
            val original = view.suggestionImage
            restores["suggestionImage"] = { view.suggestionImage = original }
        }
        applied["suggestionImage"] = location
        if (location.isEmpty()) {
            view.suggestionImage = null
            return
        }
        loadImage(location) { drawable -> if (applied["suggestionImage"] == location) view.suggestionImage = drawable }
    }

    private fun <T> set(key: String, get: () -> T, set: (T) -> Unit, read: (Any) -> T?) {
        val raw = values[key]
        val value = raw?.let(read)
        if (raw == null || value == null) {
            applied.remove(key)
            restores.remove(key)?.invoke()
            return
        }
        // Only a changed value is set again: several setters redraw the list.
        if (applied[key] == raw) return
        if (key !in restores) {
            val original = get()
            restores[key] = { set(original) }
        }
        applied[key] = raw
        set(value)
    }

    private fun color(value: Any): Int? = when (value) {
        is Number -> value.toInt()
        is String -> runCatching { android.graphics.Color.parseColor(value) }.getOrNull()
        else -> null
    }

    private fun <E : Enum<E>> named(entries: List<E>, value: Any): E? =
        entries.firstOrNull { it.name.equals(value as? String, ignoreCase = true) }

    /**
     * What the view shows now, as plain values: `isActive`, `searchOpen`, `isRefreshing`, `isEmptyViewShowing`,
     * `searchBarMaxY` (dp), `filteredSuggestions` and `listsContent` (false while nothing is listed under the bar, so a
     * host may show a view of its own there).
     */
    fun state(): Map<String, Any> {
        val density = context.resources.displayMetrics.density
        return mapOf(
            "isActive" to view.isActive,
            "searchOpen" to view.isSearchOpen,
            "isRefreshing" to view.isRefreshing,
            "isEmptyViewShowing" to view.isEmptyViewShowing,
            "searchBarMaxY" to view.searchBarMaxY / density.toDouble(),
            "filteredSuggestions" to view.filteredSuggestions,
            "listsContent" to view.listsContent,
            "history" to view.suggestionCache?.cachedQueries().orEmpty(),
        )
    }

    /**
     * `showEmptyView` from plain values: `scenario` (a `CYLPlaceholderScenario` name) shows that placeholder, else
     * `text`, `detailText` and `buttonTitle` do; `buttonAction` runs on a tap of the button.
     */
    fun showEmptyView(map: Map<*, *>, buttonAction: () -> Unit) {
        val scenario = map["scenario"]?.let { named(CYLPlaceholderScenario.entries, it) }
        if (scenario != null) {
            view.showEmptyView(scenario)
            return
        }
        val buttonTitle = (map["buttonTitle"] as? String)?.takeIf { it.isNotEmpty() }
        view.showEmptyView(
            map["text"] as? String, map["detailText"] as? String, buttonTitle, buttonAction.takeIf { buttonTitle != null })
    }

    private val context: Context get() = view.context

    companion object {
        /**
         * `CYLSearchListView.showEmptyView` from the same values as the search view's `showEmptyView`.
         */
        @JvmStatic
        fun showEmptyView(list: CYLSearchListView, map: Map<*, *>, buttonAction: () -> Unit) {
            val scenario = CYLPlaceholderScenario.entries.firstOrNull { it.name.equals(map["scenario"] as? String, ignoreCase = true) }
            if (scenario != null) {
                list.showEmptyView(scenario)
                return
            }
            val buttonTitle = (map["buttonTitle"] as? String)?.takeIf { it.isNotEmpty() }
            list.showEmptyView(
                map["text"] as? String, map["detailText"] as? String, buttonTitle, buttonAction.takeIf { buttonTitle != null })
        }
    }
}
