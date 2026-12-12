//
//  CYLSearchURLCompletion.swift
//  CYLSearchViewController
//
//  The scheme completion of a URL field, ported from the Android core (`CYLSearchURLCompletion.kt`): plain text logic, no
//  view, no network, no search engine. Foundation only.
//

import Foundation

/**
 * Turns what a person typed into a URL field into the address to load (scheme completion), and says whether a text names a
 * scheme. The same rule on every platform.
 */
@objc(CYLSearchURLCompletion)
public final class CYLSearchURLCompletion: NSObject {

    private static let schemeWithAuthority = makeRegex("^[A-Za-z][A-Za-z0-9+.-]*://")
    private static let schemePrefix = makeRegex("^[A-Za-z][A-Za-z0-9+.-]*:")
    private static let port = makeRegex("^[0-9]{1,5}([/?#].*)?$", dotAll: true)
    private static let ipv4 = makeRegex("^(25[0-5]|2[0-4][0-9]|1?[0-9]?[0-9])(\\.(25[0-5]|2[0-4][0-9]|1?[0-9]?[0-9])){3}$")

    private static func makeRegex(_ pattern: String, dotAll: Bool = false) -> NSRegularExpression {
        // The patterns are constants of this file: a failure here is a programming error.
        do {
            return try NSRegularExpression(pattern: pattern, options: dotAll ? [.dotMatchesLineSeparators] : [])
        } catch {
            preconditionFailure("Invalid regular expression \(pattern): \(error)")
        }
    }

    private static func range(of expression: NSRegularExpression, in text: String) -> NSRange? {
        let whole = NSRange(text.startIndex..., in: text)
        return expression.firstMatch(in: text, options: [], range: whole)?.range
    }

    /**
     * The address for `text`: trimmed; an empty text stays empty; a text with a scheme stays (`localhost:8080` is a host with
     * a port); `//host` gets a scheme; `http://` for `localhost`, `*.localhost` and IP literals, else `https://`.
     */
    @objc(completedURLForText:)
    public static func completedURL(_ text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty || hasScheme(trimmed) { return trimmed }
        let rest = trimmed.hasPrefix("//") ? String(trimmed.dropFirst(2)) : trimmed
        return (isLocalOrLiteralHost(host(of: rest)) ? "http" : "https") + "://" + rest
    }

    /**
     * Whether `text` already names a scheme: `name://…`, or `name:…` when what follows the colon is not a port number.
     */
    @objc(hasSchemeInText:)
    public static func hasScheme(_ text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if range(of: schemeWithAuthority, in: trimmed) != nil { return true }
        guard let prefix = range(of: schemePrefix, in: trimmed), let end = Range(prefix, in: trimmed) else { return false }
        return range(of: port, in: String(trimmed[end.upperBound...])) == nil
    }

    // The host of a text without a scheme: up to the path, query or fragment, without user information and port.
    private static func host(of text: String) -> String {
        let head = text.prefix { $0 != "/" && $0 != "?" && $0 != "#" }
        let authority = head.split(separator: "@", omittingEmptySubsequences: false).last.map(String.init) ?? ""
        if authority.hasPrefix("[") {
            return (authority.split(separator: "]", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init) ?? authority) + "]"
        }
        return authority.split(separator: ":", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init) ?? authority
    }

    private static func isLocalOrLiteralHost(_ host: String) -> Bool {
        let name = host.lowercased()
        return name == "localhost" || name.hasSuffix(".localhost") || range(of: ipv4, in: name) != nil
            || (name.hasPrefix("[") && name.hasSuffix("]"))
    }
}
