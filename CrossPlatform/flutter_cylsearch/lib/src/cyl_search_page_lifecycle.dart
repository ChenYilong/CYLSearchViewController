/// Runs a teardown when a page object (a controller, a state) is garbage collected (iOS `CYLSearchPageLifecycle`). It uses
/// `Finalizer` (Dart 2.17+): the teardown runs asynchronously after the collection, not at once as on iOS, and not at all
/// when the app exits first. The teardown must not capture the page itself. The asynchronous teardown is accepted (owner,
/// 2026-12-23).
class CYLSearchPageLifecycle {
  CYLSearchPageLifecycle._();

  static int _nextIdentifier = 1;
  static final Map<int, void Function()> _pending = <int, void Function()>{};
  // One detach token per teardown: cancelling one must not drop another teardown of the same page.
  static final Map<int, Object> _tokens = <int, Object>{};
  static final Finalizer<int> _finalizer = Finalizer<int>(_runPending);

  /// Calls [teardown] once after [page] is collected; returns the identifier for [cancelTeardown].
  static int onPageDealloc(Object page, void Function() teardown) {
    final identifier = _nextIdentifier++;
    _pending[identifier] = teardown;
    final token = Object();
    _tokens[identifier] = token;
    _finalizer.attach(page, identifier, detach: token);
    return identifier;
  }

  /// Cancels the teardown that [onPageDealloc] returned [identifier] for; false when it already ran or was cancelled.
  static bool cancelTeardown(Object page, int identifier) {
    final wasPending = _pending.remove(identifier) != null;
    final token = _tokens.remove(identifier);
    if (wasPending && token != null) _finalizer.detach(token);
    return wasPending;
  }

  /// The finalizer's callback: runs the teardown of [identifier] if it is still pending, at most once.
  static bool _runPending(int identifier) {
    final teardown = _pending.remove(identifier);
    _tokens.remove(identifier);
    if (teardown == null) return false;
    teardown();
    return true;
  }
}

/// Runs the pending teardown of [identifier] as the finalizer would, for the package's tests; not exported.
bool cylRunPendingTeardown(int identifier) => CYLSearchPageLifecycle._runPending(identifier);
