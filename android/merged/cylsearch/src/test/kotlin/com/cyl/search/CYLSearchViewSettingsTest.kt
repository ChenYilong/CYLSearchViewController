package com.cyl.search

import android.app.Activity
import android.graphics.Color
import android.graphics.drawable.ColorDrawable
import com.cyl.placeholder.CYLPlaceholderScenario
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertSame
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CYLSearchViewSettingsTest {
    private val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
    private val view = CYLSearchView(activity).apply {
        suggestionCachePolicy = CYLSearchSuggestionCachePolicy.None
        suggestions = listOf("apple", "banana", "grape")
        closesOnSubmit = false
    }
    private val loaded = ColorDrawable(Color.RED)
    private val settings = CYLSearchViewSettings(view) { _, done -> done(loaded) }

    @Test
    fun everyValueIsSetAndGivenBack() {
        val icon = view.suggestionImage
        val scenario = view.emptySuggestionsScenario
        val duration = view.animationDuration
        settings.apply(mapOf(
            "dividerColor" to "#010203", "backgroundColor" to 0xFF040506L, "resultsHeaderTextColor" to "#070809",
            "suggestionImageTintColor" to "#0A0B0C", "suggestionBackgroundColor" to "#0D0E0F", "suggestionTextColor" to "#101112",
            "suggestionLineBreakMode" to "truncatingTail", "suggestionCacheFooterTitle" to "Clear",
            "showsEmptySuggestionsPlaceholder" to false, "emptySuggestionsScenario" to "networkUnavailable",
            "animationDuration" to 0.5, "closesOnSubmit" to true, "showsSuggestionsLaunchView" to true,
            "alwaysShowsSearchResultsController" to false, "showsVoiceButton" to true, "suggestionImage" to "star",
        ))
        assertEquals(Color.parseColor("#010203"), view.dividerColor)
        assertEquals(0xFF040506.toInt(), view.pageBackgroundColor)
        assertEquals(Color.parseColor("#070809"), view.resultsHeaderTextColor)
        assertEquals(Color.parseColor("#0A0B0C"), view.suggestionImageTintColor)
        assertEquals(Color.parseColor("#0D0E0F"), view.suggestionBackgroundColor)
        assertEquals(Color.parseColor("#101112"), view.suggestionTextColor)
        assertEquals(CYLLineBreakMode.TruncatingTail, view.suggestionLineBreakMode)
        assertEquals("Clear", view.suggestionCacheFooterTitle)
        assertEquals(false, view.showsEmptySuggestionsPlaceholder)
        assertEquals(CYLPlaceholderScenario.NetworkUnavailable, view.emptySuggestionsScenario)
        assertEquals(0.5, view.animationDuration, 0.0)
        assertEquals(true, view.closesOnSubmit)
        assertEquals(true, view.showsSuggestionsLaunchView)
        assertEquals(true, view.searchBarView.showsVoiceButton)
        assertSame(loaded, view.suggestionImage)

        settings.apply(emptyMap<String, Any>())
        assertNull(view.dividerColor)
        assertNull(view.pageBackgroundColor)
        assertNull(view.suggestionTextColor)
        assertNull(view.suggestionCacheFooterTitle)
        assertEquals(CYLLineBreakMode.WordWrapping, view.suggestionLineBreakMode)
        assertEquals(true, view.showsEmptySuggestionsPlaceholder)
        assertEquals(scenario, view.emptySuggestionsScenario)
        assertEquals(duration, view.animationDuration, 0.0)
        assertEquals(false, view.closesOnSubmit)
        assertEquals(false, view.showsSuggestionsLaunchView)
        assertEquals(false, view.searchBarView.showsVoiceButton)
        assertSame(icon, view.suggestionImage)
    }

    @Test
    fun theHostsFilterDecidesAndIsTakenBack() {
        view.showSearch(false)
        view.query = "ap"
        assertEquals(listOf("apple", "grape"), view.filteredSuggestions)
        // A match the core's own "contains" would drop.
        settings.apply(mapOf("suggestionFilter" to true, "suggestionMatches" to listOf("banana")))
        assertEquals(listOf("banana"), view.filteredSuggestions)
        settings.apply(mapOf("suggestionFilter" to true, "suggestionMatches" to listOf("grape", "apple")))
        assertEquals(listOf("apple", "grape"), view.filteredSuggestions)
        settings.apply(emptyMap<String, Any>())
        assertEquals(listOf("apple", "grape"), view.filteredSuggestions)
        assertNull(view.suggestionFilter)
    }

    @Test
    fun theHeaderAnswersItsOwnQueryOnly() {
        settings.apply(mapOf("resultsHeaderTitle" to "2 fruits", "resultsHeaderQuery" to "ap"))
        assertEquals("2 fruits", view.resultsHeaderTitleProvider?.invoke("ap"))
        assertNull(view.resultsHeaderTitleProvider?.invoke("a"))
        settings.apply(emptyMap<String, Any>())
        assertNull(view.resultsHeaderTitleProvider)
    }

    @Test
    fun anEmptyImageShowsNoIcon() {
        settings.apply(mapOf("suggestionImage" to ""))
        assertNull(view.suggestionImage)
    }

    @Test
    fun theEmptyViewFromPlainValues() {
        view.showSearch(false)
        view.query = "zzz"
        settings.showEmptyView(mapOf("text" to "Nothing", "detailText" to "Try again")) {}
        assertEquals(true, view.isEmptyViewShowing)
        view.hideEmptyView()
        settings.showEmptyView(mapOf("scenario" to "networkUnavailable")) {}
        assertEquals(true, view.isEmptyViewShowing)
    }

    @Test
    fun theListShowsAScenarioAndTheEmptyViewFromPlainValues() {
        val list = CYLSearchListView(activity)
        list.showEmptyView(CYLPlaceholderScenario.NetworkUnavailable)
        assertEquals(true, list.isEmptyViewShowing)
        list.hideEmptyView()
        assertEquals(false, list.isEmptyViewShowing)
        for (values in listOf(mapOf("scenario" to "noContent"), mapOf("text" to "Nothing", "buttonTitle" to "Retry"))) {
            CYLSearchViewSettings.showEmptyView(list, values) {}
            assertEquals(true, list.isEmptyViewShowing)
            list.hideEmptyView()
        }
    }

    @Test
    fun anItemReadsItsTextAttributesAndAnimatedImage() {
        val item = CYLSearchBarItem.fromMap(activity, mapOf(
            "style" to "text", "title" to "Go",
            "titleTextAttributes" to mapOf("normal" to mapOf("color" to "#010203", "fontSize" to 15, "weight" to 700)),
            "badgeTextAttributes" to mapOf("selected" to mapOf("color" to 0xFF040506L)),
            "animatedImage" to mapOf("images" to listOf("camera", "mic"), "duration" to 0.4),
        ))!!
        val title = item.titleTextAttributes(CYLSearchBarItemState.Normal)!!
        assertEquals(Color.parseColor("#010203"), title.color)
        assertEquals(15f, title.sizeSp)
        // Robolectric reports no weight or bold for a built typeface: only that a weight makes one.
        assertEquals(true, title.typeface != null)
        assertEquals(0xFF040506.toInt(), item.badgeTextAttributes(CYLSearchBarItemState.Selected)?.color)
        assertNull(item.titleTextAttributes(CYLSearchBarItemState.Selected))
        val animation = item.animatedImage as android.graphics.drawable.AnimationDrawable
        assertEquals(2, animation.numberOfFrames)
        assertEquals(200, animation.getDuration(0))
    }

    @Test
    fun aSavedFieldLookComesBackAfterEveryPreset() {
        val bar = CYLSearchBarView(activity)
        fun look() = listOf(
            bar.searchBarStyle, bar.fieldBorderColor, bar.fieldBorderWidth, bar.fieldBackgroundColor, bar.fieldCornerRadius,
            bar.fieldShadowOpacity, bar.centersPlaceholder, bar.searchIcon, bar.fontSize)
        val before = look()
        val restore = bar.saveFieldLook()
        for (preset in CYLSearchBarPreset.entries) {
            bar.applyPreset(preset)
            restore()
            assertEquals(preset.name, before, look())
        }
    }

    @Test
    fun theStateTellsWhatIsListed() {
        view.showSearch(false)
        view.query = "zzz"
        val nothing = settings.state()
        assertEquals(true, nothing["isActive"])
        assertEquals(emptyList<String>(), nothing["filteredSuggestions"])
        assertEquals(false, nothing["listsContent"])
        view.query = "ban"
        assertEquals(true, settings.state()["listsContent"])
        assertEquals(listOf("banana"), settings.state()["filteredSuggestions"])
    }
}
