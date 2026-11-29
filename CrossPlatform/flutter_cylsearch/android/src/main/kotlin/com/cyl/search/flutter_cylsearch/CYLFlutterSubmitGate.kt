package com.cyl.search.flutter_cylsearch

import com.cyl.search.CYLSearchBarView

/**
 * A submit the host is asked about: the channel to the host is asynchronous and the core's question is not, so the core
 * is told no, the host is asked, and a yes runs the submit again, the way the keyboard's search key does.
 */
internal class CYLFlutterSubmitGate(private val bar: () -> CYLSearchBarView, private val ask: (String) -> Unit) {
    /** Whether the host decides; false lets the core submit at once. */
    var asks = false

    private var approved: String? = null

    /** The answer to `searchBarViewShouldSubmitText`. */
    fun allows(text: String): Boolean {
        if (!asks || text == approved) return true
        ask(text)
        return false
    }

    /** The host's yes for `text`; dropped when the field holds another text by now. */
    fun approve(text: String) {
        val target = bar()
        if (target.text.orEmpty() != text) return
        approved = text
        try {
            target.submitFromKeyboard()
        } finally {
            approved = null
        }
    }
}
