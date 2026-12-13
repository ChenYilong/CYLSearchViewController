package com.cyl.search.example

import android.content.Context
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.widget.LinearLayout
import android.widget.TextView
import com.cyl.search.CYLSearchBarPreset
import com.cyl.search.CYLSearchBarCancelButtonStyle
import com.cyl.search.CYLSearchBarView
import com.cyl.search.CYLSearchBarViewDelegate
import com.cyl.search.CYLSearchTagListStyle
import com.cyl.search.CYLSearchURLCompletion
import com.cyl.search.CYLSearchView
import com.cyl.search.CYLSearchViewDelegate

/**
 * The look switch of the example for the tag lists a `CYLSearchView` owns (docs/instructions/example-demos.md, rule 12):
 * they are Liquid Glass by default, so only the flat choice sets a style, through the core's own parameter.
 */
internal fun CYLSearchView.cylApplyDemoTagLook(includingLaunchTags: Boolean = false) {
    if (CYLDemoAppearance.usesLiquidGlass) return
    CYLSearchTagListStyle.applyBackgroundStyle(CYLDemoAppearance.tagListStyle, suggestionsTagView)
    if (includingLaunchTags) CYLSearchTagListStyle.applyBackgroundStyle(CYLDemoAppearance.tagListStyle, launchTagView)
}

/**
 * The address page of a browser (docs/web-view-support.md, 2026-12-13): a first-level URL field that shows the current
 * address and, on a tap, opens the core's search page over the screen with that address in the field, selected, above the
 * built-in launch view with two sections: the recent addresses (the history, with the list's clear button) and the popular
 * ones. Typing lists the matching addresses as tags; Go, or a tag, loads the completed address, which is what the history
 * records. The page sets no launch view, no tag style and no history code of its own.
 */
class CYLSearchAddressPageFragment : CYLExamplePage(), CYLSearchViewDelegate, CYLSearchBarViewDelegate {

    private lateinit var addressBar: CYLSearchBarView
    private lateinit var statusLabel: TextView
    private var searchView: CYLSearchView? = null
    private var address = HOME

    override fun pageTitle(context: Context) = context.getString(R.string.example_address_page)

    override fun createContent(context: Context): View {
        val density = context.resources.displayMetrics.density
        addressBar = CYLSearchBarView(context).apply {
            applyPreset(CYLSearchBarPreset.NavigationField)
            applyURLFieldInput()
            placeholder = context.getString(R.string.example_address_placeholder)
            text = address
            delegate = this@CYLSearchAddressPageFragment
        }
        statusLabel = TextView(context).apply {
            textSize = 17f
            gravity = Gravity.CENTER
            text = context.getString(R.string.example_address_hint)
        }
        return LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            addView(addressBar, LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT))
            addView(statusLabel, LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f).apply {
                val margin = (16 * density).toInt()
                setMargins(margin, margin, margin, margin)
            })
        }
    }

    override fun onDestroyView() {
        searchView?.let {
            it.closeSearch(false)
            (it.parent as? ViewGroup)?.removeView(it)
        }
        searchView = null
        super.onDestroyView()
    }

    private fun addressPage(context: Context): CYLSearchView = searchView ?: CYLSearchView(context).apply {
        searchBarView.applyURLFieldInput()
        searchBarView.cancelButtonStyle = CYLSearchBarCancelButtonStyle.Icon
        showsCopiedTextTag = true
        searchBarView.placeholder = context.getString(R.string.example_address_placeholder)
        suggestionCacheName = "CYLExampleAddresses"
        suggestions = POPULAR
        submitsOnSuggestionSelection = true
        showsHistoryAndSuggestionsLaunchView = true
        showsLaunchViewUntilTextChanges = true
        cylApplyDemoTagLook(includingLaunchTags = true)
        delegate = this@CYLSearchAddressPageFragment
    }.also { searchView = it }

    // The first-level field is the button that opens the address page: it shows the address and is not edited in place.

    override fun searchBarViewShouldBeginEditing(searchBarView: CYLSearchBarView): Boolean = false

    override fun searchBarViewDidTapWhileNotEditable(searchBarView: CYLSearchBarView) {
        val page = addressPage(requireContext())
        page.setQuery(address, false)
        page.showSearch(requireActivity())
    }

    // Go, or a tag: the page recorded the completed address; false lets it close.
    override fun searchViewDidSubmitText(searchView: CYLSearchView, text: String): Boolean {
        address = CYLSearchURLCompletion.completedURL(text)
        addressBar.text = address
        statusLabel.text = requireContext().getString(R.string.example_address_loaded, address)
        statusLabel.announceForAccessibility(statusLabel.text)
        return false
    }

    private companion object {
        const val HOME = "https://github.com/ChenYilong/CYLSearchViewController"
        val POPULAR = listOf("https://example.com", "https://www.wikipedia.org", "https://developer.android.com", "http://localhost:8765/tall.html")
    }
}
