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

const CYLSearchURLCompletion = { completedURL, hasScheme };

module.exports = { CYLSearchURLCompletion };
