package com.cyl.search

import java.net.URLEncoder

/**
 * Turns what a person typed into a URL field into the address to load (scheme completion), for a `CYLSearchBarView`
 * with `applyURLFieldInput()`. Plain text logic: no view, no network, no search engine.
 */
object CYLSearchURLCompletion {

    private val schemeWithAuthority = Regex("^[A-Za-z][A-Za-z0-9+.-]*://")
    private val schemePrefix = Regex("^[A-Za-z][A-Za-z0-9+.-]*:")
    private val port = Regex("^[0-9]{1,5}([/?#].*)?$")
    private val ipv4 = Regex("^(25[0-5]|2[0-4][0-9]|1?[0-9]?[0-9])(\\.(25[0-5]|2[0-4][0-9]|1?[0-9]?[0-9])){3}$")

    /**
     * The address for `text`. The rule, in order:
     * 1. The text is trimmed; an empty text stays empty.
     * 2. A text with a scheme is returned as it is: `name://…` (`https://a.com`, `file:///x`), or `name:…` when what follows the
     *    colon is not a port number (`about:blank`, `mailto:a@b.c`, `data:…`). `localhost:8080` and `example.com:8080/x` are a
     *    host with a port, not a scheme.
     * 3. A text that starts with `//` gets the scheme of rule 4 and a colon.
     * 4. Any other text gets `http://` when its host is `localhost`, ends with `.localhost`, or is an IP literal (IPv4 such as
     *    `127.0.0.1` or `10.0.2.2`, IPv6 in brackets such as `[::1]`), with or without a port: such hosts rarely have a
     *    certificate. Every other text gets `https://`.
     */
    @JvmStatic
    fun completedURL(text: String): String {
        val trimmed = text.trim()
        if (trimmed.isEmpty() || hasScheme(trimmed)) return trimmed
        val rest = trimmed.removePrefix("//")
        val scheme = if (isLocalOrLiteralHost(host(rest))) "http" else "https"
        return "$scheme://$rest"
    }

    /** The default search engine of `addressFor`: `{query}` stands for the encoded text. */
    const val DEFAULT_SEARCH_ENGINE_URL_TEMPLATE = "https://www.google.com/search?q={query}"

    /**
     * The address to load for a submitted `text`: a web address is completed as `completedURL` does; anything else is
     * searched with `searchEngineURLTemplate`. An empty text stays empty.
     */
    @JvmStatic
    fun addressFor(text: String, searchEngineURLTemplate: String): String {
        val trimmed = text.trim()
        if (trimmed.isEmpty() || isWebAddress(trimmed)) return completedURL(trimmed)
        val query = URLEncoder.encode(trimmed, "UTF-8").replace("+", "%20").replace("*", "%2A").replace("%7E", "~")
        return searchEngineURLTemplate.replace("{query}", query)
    }

    // A text with a scheme, or one without spaces whose host has a dot, has a port, or is local or an IP literal.
    private fun isWebAddress(text: String): Boolean {
        if (hasScheme(text)) return true
        if (text.any { it.isWhitespace() }) return false
        val rest = text.removePrefix("//")
        val name = host(rest)
        if (isLocalOrLiteralHost(name)) return true
        if (name.contains('.') && !name.startsWith('.') && !name.endsWith('.')) return true
        val head = rest.takeWhile { it != '/' && it != '?' && it != '#' }
        return head.contains(':') && port.matches(head.substringAfterLast(':'))
    }

    /**
     * Whether `text` already names a scheme (rule 2 of `completedURL`).
     */
    @JvmStatic
    fun hasScheme(text: String): Boolean {
        val trimmed = text.trim()
        if (schemeWithAuthority.containsMatchIn(trimmed)) return true
        val prefix = schemePrefix.find(trimmed) ?: return false
        return !port.matches(trimmed.substring(prefix.value.length))
    }

    // The host of a text without a scheme: up to the path, query or fragment, without user information and port.
    private fun host(text: String): String {
        val authority = text.takeWhile { it != '/' && it != '?' && it != '#' }.substringAfterLast('@')
        if (authority.startsWith("[")) return authority.substringBefore(']') + "]"
        return authority.substringBefore(':')
    }

    private fun isLocalOrLiteralHost(host: String): Boolean {
        val name = host.lowercase()
        return name == "localhost" || name.endsWith(".localhost") || ipv4.matches(name) || (name.startsWith("[") && name.endsWith("]"))
    }
}
