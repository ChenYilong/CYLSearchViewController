/// Web view support of the Android core ported to Flutter, as plain Dart (no widget, no platform channel): the scheme
/// completion of a URL field ([CYLSearchURLCompletion]) and the state machine of a page load ([CYLSearchPageLoadState]).
/// The events keep the names of the Android `CYLSearchPageLoadCoordinator`; the container reports them from its web view.
library;

final RegExp _schemeWithAuthority = RegExp(r'^[A-Za-z][A-Za-z0-9+.-]*://');
final RegExp _schemePrefix = RegExp(r'^[A-Za-z][A-Za-z0-9+.-]*:');
final RegExp _port = RegExp(r'^[0-9]{1,5}([/?#].*)?$', dotAll: true);
final RegExp _ipv4 = RegExp(r'^(25[0-5]|2[0-4][0-9]|1?[0-9]?[0-9])(\.(25[0-5]|2[0-4][0-9]|1?[0-9]?[0-9])){3}$');

// The host of a text without a scheme: up to the path, query or fragment, without user information and port.
String _hostOf(String text) {
  final end = text.indexOf(RegExp(r'[/?#]'));
  final head = end < 0 ? text : text.substring(0, end);
  final authority = head.substring(head.lastIndexOf('@') + 1);
  if (authority.startsWith('[')) {
    final close = authority.indexOf(']');
    return '${close < 0 ? authority : authority.substring(0, close)}]';
  }
  final colon = authority.indexOf(':');
  return colon < 0 ? authority : authority.substring(0, colon);
}

bool _isLocalOrLiteralHost(String host) {
  final name = host.toLowerCase();
  return name == 'localhost' ||
      name.endsWith('.localhost') ||
      _ipv4.hasMatch(name) ||
      (name.startsWith('[') && name.endsWith(']'));
}

/// Turns what a person typed into a URL field into the address to load, and says whether a text names a scheme.
abstract final class CYLSearchURLCompletion {
  /// Whether [text] already names a scheme: `name://…`, or `name:…` when what follows the colon is not a port number
  /// (`about:blank`, `mailto:a@b.c`); `localhost:8080` is a host with a port.
  static bool hasScheme(String text) {
    final trimmed = text.trim();
    if (_schemeWithAuthority.hasMatch(trimmed)) return true;
    final prefix = _schemePrefix.firstMatch(trimmed);
    if (prefix == null) return false;
    return !_port.hasMatch(trimmed.substring(prefix.end));
  }

  /// The address for [text]: trimmed; an empty text stays empty; a text with a scheme stays; `//host` gets a scheme;
  /// `http://` for `localhost`, `*.localhost` and IP literals, else `https://`.
  static String completedURL(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty || hasScheme(trimmed)) return trimmed;
    final rest = trimmed.startsWith('//') ? trimmed.substring(2) : trimmed;
    return '${_isLocalOrLiteralHost(_hostOf(rest)) ? 'http' : 'https'}://$rest';
  }
}

/// Where the load of a page stands ([CYLSearchPageLoadState.phase]).
enum CYLSearchPageLoadPhase { idle, loading, finished, failed }

/// The state machine of a page load, without views: feed it the events of a page and show what it says.
class CYLSearchPageLoadState {
  /// Where the load stands.
  CYLSearchPageLoadPhase phase = CYLSearchPageLoadPhase.idle;

  /// The address of the page that loads, is shown or failed; null before the first page and after it was left.
  String? url;

  /// The load progress, 0 to 1.
  double progress = 0;

  /// The description of the failure while [phase] is `failed`, else null.
  String? failureDescription;

  /// True from a pull to refresh until the page finishes, fails or is left.
  bool isRefreshing = false;

  bool _startReported = false;
  String? _failedBeforeStart;

  /// Whether the field shows its stop button: a page is loading.
  bool get isLoading => phase == CYLSearchPageLoadPhase.loading;

  /// Whether the progress shows: loading, not at the end yet, and no pull to refresh shows its own indicator.
  bool get showsProgress => isLoading && !isRefreshing && progress < 1;

  /// Whether the error page shows.
  bool get showsFailure => phase == CYLSearchPageLoadPhase.failed;

  void pageStarted(String? url) {
    final keepsFailure = phase == CYLSearchPageLoadPhase.failed && url != null && url == _failedBeforeStart;
    _failedBeforeStart = null;
    _startReported = true;
    if (keepsFailure) return;
    if (phase != CYLSearchPageLoadPhase.loading) progress = 0;
    phase = CYLSearchPageLoadPhase.loading;
    failureDescription = null;
    if (url != null) this.url = url;
  }

  void progressChanged(double progress) {
    if (phase == CYLSearchPageLoadPhase.failed) return;
    final value = progress.isNaN ? 0.0 : progress.clamp(0.0, 1.0).toDouble();
    if (value < 1 && phase != CYLSearchPageLoadPhase.loading) {
      phase = CYLSearchPageLoadPhase.loading;
      _startReported = false;
    }
    if (phase == CYLSearchPageLoadPhase.loading) this.progress = value;
  }

  void pageFinished(String? url) {
    _failedBeforeStart = null;
    _startReported = false;
    isRefreshing = false;
    if (phase == CYLSearchPageLoadPhase.failed) return;
    phase = CYLSearchPageLoadPhase.finished;
    progress = 1;
    if (url != null) this.url = url;
  }

  void pageFailed(String? url, String? description) {
    _failedBeforeStart = _startReported && (url == null || url == this.url) ? null : url;
    _startReported = false;
    isRefreshing = false;
    phase = CYLSearchPageLoadPhase.failed;
    failureDescription = description;
    if (url != null) this.url = url;
  }

  void pageLeft() {
    phase = CYLSearchPageLoadPhase.idle;
    url = null;
    progress = 0;
    failureDescription = null;
    isRefreshing = false;
    _startReported = false;
    _failedBeforeStart = null;
  }

  void addressChanged(String? url) {
    if (url != null) this.url = url;
  }

  void refreshStarted() {
    isRefreshing = true;
    _failedBeforeStart = null;
  }

  void retryStarted() {
    phase = CYLSearchPageLoadPhase.loading;
    progress = 0;
    failureDescription = null;
    _failedBeforeStart = null;
    _startReported = false;
  }
}
