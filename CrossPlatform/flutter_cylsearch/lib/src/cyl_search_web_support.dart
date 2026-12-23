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

// A text with a scheme, or one without spaces whose host has a dot, has a port, or is local or an IP literal.
bool _isWebAddress(String text) {
  if (CYLSearchURLCompletion.hasScheme(text)) return true;
  if (text.contains(RegExp(r'\s'))) return false;
  final rest = text.startsWith('//') ? text.substring(2) : text;
  final name = _hostOf(rest);
  if (_isLocalOrLiteralHost(name)) return true;
  if (name.contains('.') && !name.startsWith('.') && !name.endsWith('.')) return true;
  final end = rest.indexOf(RegExp(r'[/?#]'));
  final head = end < 0 ? rest : rest.substring(0, end);
  return head.contains(':') && _port.hasMatch(head.substring(head.lastIndexOf(':') + 1));
}

/// Turns what a person typed into a URL field into the address to load, and says whether a text names a scheme.
abstract final class CYLSearchURLCompletion {
  /// The default search engine of [address]: `{query}` stands for the encoded text (iOS
  /// `defaultSearchEngineURLTemplate`).
  static const String defaultSearchEngineURLTemplate = 'https://www.google.com/search?q={query}';

  /// The address to load for a submitted [text] (iOS `address(forText:searchEngineURLTemplate:)`): a web address is
  /// completed as [completedURL] does; anything else is searched with [searchEngineURLTemplate]. An empty text stays
  /// empty.
  static String address(String text, {String searchEngineURLTemplate = defaultSearchEngineURLTemplate}) {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isWebAddress(trimmed)) return completedURL(trimmed);
    final query = Uri.encodeQueryComponent(trimmed).replaceAll('+', '%20');
    return searchEngineURLTemplate.replaceAll('{query}', query);
  }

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
enum CYLSearchPageLoadPhase {
  idle,
  loading,
  finished,
  failed,
}

/// The state machine of a page load, without views: feed it the events of a page and show what it says.
class CYLSearchPageLoadState {
  CYLSearchPageLoadPhase _phase = CYLSearchPageLoadPhase.idle;
  double _progress = 0;
  final _observers = <(Object, void Function(CYLSearchPageLoadState))>[];

  /// Where the load stands.
  CYLSearchPageLoadPhase get phase => _phase;

  /// The load progress, 0 to 1.
  double get progress => _progress;

  /// Calls [handler], on the thread of the event, after [phase] or [progress] changed, or a second failure replaced the text or address (iOS `addChangeObserver(_:)`).
  /// Any number of observers (the search icon of `CYLSearchBarWidgetController.bindLoadState`, a
  /// [CYLSearchLoadProgressHUD]); keep the token and pass it to [removeChangeObserver].
  Object addChangeObserver(void Function(CYLSearchPageLoadState state) handler) {
    final token = Object();
    _observers.add((token, handler));
    return token;
  }

  /// Stops the calls of the observer that [addChangeObserver] returned [token] for (iOS `removeChangeObserver(_:)`).
  void removeChangeObserver(Object token) => _observers.removeWhere((entry) => identical(entry.$1, token));

  void _setPhase(CYLSearchPageLoadPhase value) {
    final changed = _phase != value;
    _phase = value;
    if (changed) _notify();
  }

  void _setProgress(double value) {
    final changed = _progress != value;
    _progress = value;
    if (changed) _notify();
  }

  // A copy: an observer may add or remove observers while it is called.
  void _notify() {
    final copy = [..._observers];
    for (final entry in copy) {
      entry.$2(this);
    }
  }

  /// The address of the page that loads, is shown or failed; null before the first page and after it was left.
  String? url;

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
    if (phase != CYLSearchPageLoadPhase.loading) _setProgress(0);
    _setPhase(CYLSearchPageLoadPhase.loading);
    failureDescription = null;
    if (url != null) this.url = url;
  }

  void progressChanged(double progress) {
    if (phase == CYLSearchPageLoadPhase.failed) return;
    final value = progress.isNaN ? 0.0 : progress.clamp(0.0, 1.0).toDouble();
    if (value < 1 && phase != CYLSearchPageLoadPhase.loading) {
      _setPhase(CYLSearchPageLoadPhase.loading);
      _startReported = false;
    }
    if (phase == CYLSearchPageLoadPhase.loading) _setProgress(value);
  }

  void pageFinished(String? url) {
    _failedBeforeStart = null;
    _startReported = false;
    isRefreshing = false;
    if (phase == CYLSearchPageLoadPhase.failed) return;
    _setPhase(CYLSearchPageLoadPhase.finished);
    _setProgress(1);
    if (url != null) this.url = url;
  }

  void pageFailed(String? url, String? description) {
    // A second failure changes no phase, so the observers are told here.
    final replaced = phase == CYLSearchPageLoadPhase.failed &&
        (failureDescription != description || (url != null && url != this.url));
    _failedBeforeStart = _startReported && (url == null || url == this.url) ? null : url;
    _startReported = false;
    isRefreshing = false;
    // The text and the address first: an observer called by the phase change reads both (as on iOS).
    failureDescription = description;
    if (url != null) this.url = url;
    _setPhase(CYLSearchPageLoadPhase.failed);
    if (replaced) _notify();
  }

  void pageLeft() {
    _setPhase(CYLSearchPageLoadPhase.idle);
    url = null;
    _setProgress(0);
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
    _setPhase(CYLSearchPageLoadPhase.loading);
    _setProgress(0);
    failureDescription = null;
    _failedBeforeStart = null;
    _startReported = false;
  }
}
