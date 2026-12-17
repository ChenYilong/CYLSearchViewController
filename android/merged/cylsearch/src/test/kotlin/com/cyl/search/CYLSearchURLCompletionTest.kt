package com.cyl.search

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * The scheme completion of the URL field (`CYLSearchURLCompletion.completedURL`): the documented rule, case by case.
 */
class CYLSearchURLCompletionTest {

    private fun completed(text: String) = CYLSearchURLCompletion.completedURL(text)

    @Test
    fun aTextWithoutASchemeGetsHttps() {
        assertEquals("https://example.com", completed("example.com"))
        assertEquals("https://example.com/a?b=c#d", completed("example.com/a?b=c#d"))
        assertEquals("https://example.com:8443/x", completed("example.com:8443/x"))
        assertEquals("https://user@example.com", completed("user@example.com"))
        assertEquals("https://localhost.example.com", completed("localhost.example.com"))
        assertEquals("https://1.2.3.example", completed("1.2.3.example"))
        assertEquals("https://999.1.1.1", completed("999.1.1.1"))
    }

    @Test
    fun localhostAndIPLiteralsGetHttp() {
        assertEquals("http://localhost", completed("localhost"))
        assertEquals("http://localhost:8080", completed("localhost:8080"))
        assertEquals("http://localhost:8766/tall.html", completed("localhost:8766/tall.html"))
        assertEquals("http://LOCALHOST/x", completed("LOCALHOST/x"))
        assertEquals("http://app.localhost:3000", completed("app.localhost:3000"))
        assertEquals("http://127.0.0.1", completed("127.0.0.1"))
        assertEquals("http://127.0.0.1:8000/index.html", completed("127.0.0.1:8000/index.html"))
        assertEquals("http://10.0.2.2:8766", completed("10.0.2.2:8766"))
        assertEquals("http://192.168.1.20/admin", completed("192.168.1.20/admin"))
        assertEquals("http://[::1]:8080/x", completed("[::1]:8080/x"))
        assertEquals("http://[fe80::1]", completed("[fe80::1]"))
        assertEquals("http://user@localhost:9000", completed("user@localhost:9000"))
    }

    @Test
    fun aTextWithASchemeStays() {
        for (text in listOf(
            "https://example.com", "http://example.com", "HTTP://EXAMPLE.COM", "file:///sdcard/a.html", "ftp://host/x",
            "about:blank", "mailto:someone@example.com", "data:text/html,<b>x</b>", "javascript:void(0)", "tel:+123",
            "http://localhost:8080",
        )) {
            assertEquals(text, completed(text))
            assertTrue(text, CYLSearchURLCompletion.hasScheme(text))
        }
    }

    @Test
    fun aHostWithAPortIsNotAScheme() {
        assertFalse(CYLSearchURLCompletion.hasScheme("localhost:8080"))
        assertFalse(CYLSearchURLCompletion.hasScheme("example.com:80/path"))
        assertFalse(CYLSearchURLCompletion.hasScheme("example.com:65535?x=1"))
        assertFalse(CYLSearchURLCompletion.hasScheme("example.com"))
        assertFalse(CYLSearchURLCompletion.hasScheme("//example.com"))
        assertTrue("six digits are no port", CYLSearchURLCompletion.hasScheme("name:123456"))
    }

    @Test
    fun submittedTextThatIsNoAddressIsSearched() {
        fun address(text: String) = CYLSearchURLCompletion.addressFor(text, "https://s.example/?q={query}")
        assertEquals("https://s.example/?q=swift", address("swift"))
        assertEquals("https://s.example/?q=a%20%26%20b", address("a & b"))
        assertEquals("https://s.example/?q=%E4%B8%AD%E6%96%87", address("中文"))
        assertEquals("https://example.com/a", address("example.com/a"))
        assertEquals("http://localhost:8080", address("localhost:8080"))
        assertEquals("https://myhost:3000/x", address("myhost:3000/x"))
        assertEquals("https://a.b/c d", address("https://a.b/c d"))
        assertEquals("", address("  "))
    }

    @Test
    fun whitespaceIsTrimmedAndAnEmptyTextStaysEmpty() {
        assertEquals("https://example.com", completed("  example.com \n"))
        assertEquals("https://example.com", completed(" https://example.com "))
        assertEquals("", completed(""))
        assertEquals("", completed("   "))
    }

    @Test
    fun aProtocolRelativeTextGetsOnlyTheScheme() {
        assertEquals("https://example.com/x", completed("//example.com/x"))
        assertEquals("http://localhost:8080", completed("//localhost:8080"))
    }
}
