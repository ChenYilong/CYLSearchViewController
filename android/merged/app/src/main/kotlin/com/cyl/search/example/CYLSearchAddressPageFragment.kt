package com.cyl.search.example

import android.content.Context
import android.net.Uri
import android.view.View
import android.view.ViewGroup
import android.webkit.WebChromeClient
import android.webkit.WebResourceError
import android.webkit.WebResourceRequest
import android.webkit.WebResourceResponse
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.FrameLayout
import android.widget.LinearLayout
import com.cyl.search.CYLSearchBarPreset
import com.cyl.search.CYLSearchBarCancelButtonStyle
import com.cyl.search.CYLSearchBarView
import com.cyl.search.CYLSearchBarViewDelegate
import com.cyl.search.CYLSearchPageLoadCoordinator
import com.cyl.search.CYLSearchTagListStyle
import com.cyl.search.CYLSearchURLCompletion
import com.cyl.search.CYLSearchView
import com.cyl.search.CYLSearchViewDelegate
import java.io.InputStream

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
 * The address page of a browser (docs/web-view-support.md), as in the iOS example: a `WebView` under a first-level URL
 * field, whose load `CYLSearchPageLoadCoordinator` shows (the field, the progress bar, the error page, pull to refresh).
 * A tap on the field opens the core's search page with the address in its field, selected, above the built-in launch view
 * with the recent addresses and the popular ones. Nothing here needs a network: the pages come from the `cyl-demo`
 * scheme, and a closed local port gives a load that fails.
 */
class CYLSearchAddressPageFragment : CYLExamplePage(), CYLSearchViewDelegate, CYLSearchBarViewDelegate {

    private lateinit var addressBar: CYLSearchBarView
    private var webView: WebView? = null
    private var pageContainer: FrameLayout? = null
    private var coordinator: CYLSearchPageLoadCoordinator? = null
    private var searchView: CYLSearchView? = null

    // The address of the last load: Retry and pull to refresh load it again.
    private var requested = POPULAR[0]

    // Whether a load runs: the web view still reports progress after a stopped or failed load.
    private var loading = false

    override fun pageTitle(context: Context) = context.getString(R.string.example_address_page)

    override fun createContent(context: Context): View {
        addressBar = CYLSearchBarView(context).apply {
            applyPreset(CYLSearchBarPreset.NavigationField)
            applyURLFieldInput()
            placeholder = context.getString(R.string.example_address_placeholder)
            delegate = this@CYLSearchAddressPageFragment
        }
        val web = WebView(context).apply {
            webViewClient = client(context)
            webChromeClient = object : WebChromeClient() {
                override fun onProgressChanged(view: WebView, newProgress: Int) {
                    if (loading) coordinator?.progressChanged(newProgress / 100f)
                }
            }
        }
        webView = web
        val container = FrameLayout(context).apply {
            addView(web, FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT))
        }
        pageContainer = container
        coordinator = CYLSearchPageLoadCoordinator(container, web, addressBar).apply {
            retryHandler = { loadRequested() }
            refreshHandler = { loadRequested() }
        }
        loadRequested()
        return LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            addView(addressBar, LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT))
            addView(container, LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f))
        }
    }

    // A web view is not one of the lists the base page pads, and padding it would not move its page: its container ends
    // above the tab bar.
    override fun viewsEndingAboveTabBar(content: View) = listOfNotNull<ViewGroup>(pageContainer)

    override fun onDestroyView() {
        searchView?.let {
            it.closeSearch(false)
            (it.parent as? ViewGroup)?.removeView(it)
        }
        searchView = null
        loading = false
        coordinator?.pageLeft()
        coordinator = null
        webView?.destroy()
        webView = null
        pageContainer = null
        super.onDestroyView()
    }

    private fun load(address: String) {
        requested = CYLSearchURLCompletion.completedURL(address)
        loadRequested()
    }

    private fun loadRequested() {
        val web = webView ?: return
        // In the field at once: a first load can report its progress well before its start.
        coordinator?.addressChanged(requested)
        if (!allows(Uri.parse(requested))) {
            web.stopLoading()
            loading = false
            coordinator?.pageFailed(requested, web.context.getString(R.string.example_address_refused))
            return
        }
        loading = true
        web.loadUrl(requested)
    }

    private fun client(context: Context): WebViewClient {
        val row = context.cylDemoText("sample.result")
        val refused = context.getString(R.string.example_address_refused)
        return object : WebViewClient() {
            // Only this demo's own addresses open: a link to anything else stops the load and says why.
            override fun shouldOverrideUrlLoading(view: WebView, request: WebResourceRequest): Boolean {
                if (allows(request.url)) return false
                if (request.isForMainFrame) {
                    view.stopLoading()
                    loading = false
                    coordinator?.pageFailed(request.url.toString(), refused)
                }
                return true
            }

            override fun shouldInterceptRequest(view: WebView, request: WebResourceRequest): WebResourceResponse? =
                if (request.url.scheme == SCHEME) demoPage(request.url.lastPathSegment.orEmpty(), row) else null

            override fun onPageStarted(view: WebView, url: String?, favicon: android.graphics.Bitmap?) {
                if (url == requested) coordinator?.pageStarted(url)
            }

            override fun onPageFinished(view: WebView, url: String?) {
                if (url != requested) return
                loading = false
                coordinator?.pageFinished(url)
            }

            override fun onReceivedError(view: WebView, request: WebResourceRequest, error: WebResourceError) {
                if (request.isForMainFrame) failed(request, error.description.toString())
            }

            override fun onReceivedHttpError(view: WebView, request: WebResourceRequest, errorResponse: WebResourceResponse) {
                if (request.isForMainFrame) failed(request, "${errorResponse.statusCode} ${errorResponse.reasonPhrase}")
            }

            private fun failed(request: WebResourceRequest, description: String) {
                if (request.url.toString() != requested) return
                loading = false
                coordinator?.pageFailed(requested, description)
            }
        }
    }

    // `cyl-demo://example/…` arrives in pieces over three seconds, so the progress bar and the stop button can be seen;
    // `…/missing` fails after one second. Both run on a thread of the web view, never the main one.
    private fun demoPage(name: String, row: String): WebResourceResponse {
        if (name == "missing") {
            Thread.sleep(1000)
            return WebResourceResponse("text/html", "utf-8", 404, "Not Found", emptyMap(), ByteArray(0).inputStream())
        }
        val rows = (1..60).joinToString("") { "<p>$name · ${row.format(it)}</p>" }
        val page = "<!doctype html><meta charset=utf-8><meta name=viewport content='width=device-width'>" +
            "<meta name=color-scheme content='light dark'><body>$rows"
        return WebResourceResponse("text/html", "utf-8", SlowStream(page.toByteArray()))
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
        page.setQuery(requested, false)
        page.showSearch(requireActivity())
    }

    override fun searchBarViewStopButtonClicked(searchBarView: CYLSearchBarView) {
        loading = false
        webView?.stopLoading()
        coordinator?.pageFinished(requested)
    }

    // Go, or a tag: the page recorded the completed address; false lets it close.
    override fun searchViewDidSubmitText(searchView: CYLSearchView, text: String): Boolean {
        load(text)
        return false
    }

    private class SlowStream(private val data: ByteArray) : InputStream() {
        private var position = 0

        override fun read(): Int {
            val one = ByteArray(1)
            return if (read(one, 0, 1) < 0) -1 else one[0].toInt() and 0xFF
        }

        override fun read(buffer: ByteArray, offset: Int, length: Int): Int {
            if (position >= data.size) return -1
            val piece = data.size / PIECES + 1
            // One wait at the start of each piece.
            if (position % piece == 0) Thread.sleep(500)
            val count = minOf(length, piece - position % piece, data.size - position)
            data.copyInto(buffer, offset, position, position + count)
            position += count
            return count
        }
    }

    private companion object {
        const val SCHEME = "cyl-demo"
        const val PIECES = 6
        val POPULAR = listOf(
            "cyl-demo://example/first",
            "cyl-demo://example/second",
            "https://127.0.0.1:59999/closed",
            "cyl-demo://example/missing",
        )

        // The only addresses this demo opens: its own pages, and the closed port that shows a load that fails.
        fun allows(url: Uri) = url.scheme == SCHEME || (url.scheme == "https" && url.host == "127.0.0.1" && url.port == 59999)
    }
}
