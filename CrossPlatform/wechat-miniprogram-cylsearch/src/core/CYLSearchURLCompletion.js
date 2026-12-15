// CYLSearchURLCompletion.kt for the mini program: the scheme completion of a URL field. Plain text logic, no view, no network.
'use strict';

const schemeWithAuthority = /^[A-Za-z][A-Za-z0-9+.-]*:\/\//;
const schemePrefix = /^[A-Za-z][A-Za-z0-9+.-]*:/;
const port = /^\d{1,5}([/?#].*)?$/s;
const ipv4Octet = '(25[0-5]|2[0-4]\\d|1?\\d?\\d)';
const ipv4 = new RegExp(`^${ipv4Octet}(\\.${ipv4Octet}){3}$`);

// The host of a text without a scheme: up to the path, query or fragment, without user information and port.
function hostOf(text) {
  const end = text.search(/[/?#]/);
  const head = end < 0 ? text : text.slice(0, end);
  const authority = head.slice(head.lastIndexOf('@') + 1);
  if (authority.startsWith('[')) {
    const close = authority.indexOf(']');
    return (close < 0 ? authority : authority.slice(0, close)) + ']';
  }
  const colon = authority.indexOf(':');
  return colon < 0 ? authority : authority.slice(0, colon);
}

function isLocalOrLiteralHost(host) {
  const name = host.toLowerCase();
  return name === 'localhost' || name.endsWith('.localhost') || ipv4.test(name) || (name.startsWith('[') && name.endsWith(']'));
}

/**
 * Whether `text` already names a scheme (rule 2 of `completedURL`).
 */
function hasScheme(text) {
  const trimmed = String(text).trim();
  if (schemeWithAuthority.test(trimmed)) return true;
  const prefix = schemePrefix.exec(trimmed);
  if (!prefix) return false;
  return !port.test(trimmed.slice(prefix[0].length));
}

/**
 * The address for `text`: trimmed; an empty text stays empty; a text with a scheme stays (`localhost:8080` is a host with a
 * port); `//host` gets a scheme; `http://` for `localhost`, `*.localhost` and IP literals, else `https://`.
 */
function completedURL(text) {
  const trimmed = String(text).trim();
  if (trimmed === '' || hasScheme(trimmed)) return trimmed;
  const rest = trimmed.startsWith('//') ? trimmed.slice(2) : trimmed;
  return `${isLocalOrLiteralHost(hostOf(rest)) ? 'http' : 'https'}://${rest}`;
}

const defaultTemplate = 'https://www.google.com/search?q={query}';

// A text with a scheme, or one without spaces whose host has a dot, has a port, or is local or an IP literal.
function isWebAddress(text) {
  if (hasScheme(text)) return true;
  if (/\s/.test(text)) return false;
  const rest = text.startsWith('//') ? text.slice(2) : text;
  const name = hostOf(rest);
  if (isLocalOrLiteralHost(name)) return true;
  if (name.includes('.') && !name.startsWith('.') && !name.endsWith('.')) return true;
  const end = rest.search(/[/?#]/);
  const head = end < 0 ? rest : rest.slice(0, end);
  return head.includes(':') && port.test(head.slice(head.lastIndexOf(':') + 1));
}

// Percent-encoded UTF-8, `!'()*` too (a space is `%20`, not `+`), as the Android core encodes it.
function encodeQuery(text) {
  return encodeURIComponent(text).replace(/[!'()*]/g, (c) => `%${c.codePointAt(0).toString(16).toUpperCase()}`);
}

/**
 * Turns what a person typed into a URL field into the address to load (iOS `CYLSearchURLCompletion`).
 */
class CYLSearchURLCompletion {
  /**
   * The address for `text`: trimmed; an empty text stays empty; a text with a scheme stays; `//host` gets a scheme; `http://`
   * for `localhost`, `*.localhost` and IP literals, else `https://`.
   */
  static completedURL(text) {
    return completedURL(text);
  }

  /** Whether `text` already names a scheme. */
  static hasScheme(text) {
    return hasScheme(text);
  }

  /**
   * The address to load for a submitted `text`: a web address is completed as `completedURL` does; anything else is
   * searched with `searchEngineURLTemplate` (`{query}` is the encoded text). An empty text stays empty.
   */
  static address(text, searchEngineURLTemplate = defaultTemplate) {
    const trimmed = String(text == null ? '' : text).trim();
    if (trimmed === '' || isWebAddress(trimmed)) return completedURL(trimmed);
    return String(searchEngineURLTemplate).split('{query}').join(encodeQuery(trimmed));
  }
}

CYLSearchURLCompletion.defaultSearchEngineURLTemplate = defaultTemplate;

module.exports = { CYLSearchURLCompletion };
