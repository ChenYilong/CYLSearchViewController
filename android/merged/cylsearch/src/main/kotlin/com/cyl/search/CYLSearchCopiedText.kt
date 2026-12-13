package com.cyl.search

import android.content.ClipDescription
import android.content.ClipboardManager
import android.content.Context

/**
 * The decisions of the reserved "Text that you copied" tag (`CYLSearchView.showsCopiedTextTag`): whether it shows, and
 * what a tap makes of the clipboard.
 */
internal object CYLSearchCopiedText {

    fun shouldShow(hasText: Boolean, enabled: Boolean): Boolean = enabled && hasText

    /** The text to search, trimmed; null when there is nothing but white space. */
    fun normalized(text: CharSequence?): String? = text?.toString()?.trim()?.takeIf { it.isNotEmpty() }

    /** Asks the clipboard what it holds (no read of the content, so Android 12 and later shows no notice). */
    fun clipboardHasText(context: Context): Boolean {
        val manager = context.getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager ?: return false
        return try {
            manager.hasPrimaryClip() && manager.primaryClipDescription?.let {
                it.hasMimeType(ClipDescription.MIMETYPE_TEXT_PLAIN) || it.hasMimeType(ClipDescription.MIMETYPE_TEXT_HTML)
            } == true
        } catch (_: SecurityException) {
            false
        }
    }

    /** Reads the clipboard; null when it is empty or the system refuses. Call it only after a tap. */
    fun readClipboard(context: Context): CharSequence? {
        val manager = context.getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager ?: return null
        return try {
            manager.primaryClip?.takeIf { it.itemCount > 0 }?.getItemAt(0)?.coerceToText(context)
        } catch (_: SecurityException) {
            null
        }
    }
}
