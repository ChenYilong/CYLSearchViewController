/// UNVERIFIED (static, not analyzed or run: no Dart SDK on the writing machine).
///
/// Runs a teardown when a page object (a controller, a state) is garbage collected (iOS `CYLSearchPageLifecycle`). It uses
/// `Finalizer` (Dart 2.17+): the teardown runs asynchronously after the collection, not at once as on iOS, and not at all
/// when the app exits first. The teardown must not capture the page itself.
class CYLSearchPageLifecycle {
  CYLSearchPageLifecycle._();

  static int _nextIdentifier = 1;
  static final Map<int, void Function()> _pending = <int, void Function()>{};
  static final Finalizer<int> _finalizer = Finalizer<int>(runPending);

  /// Calls [teardown] once after [page] is collected; returns the identifier for [cancelTeardown].
  static int onPageDealloc(Object page, void Function() teardown) {
    final identifier = _nextIdentifier++;
    _pending[identifier] = teardown;
    _finalizer.attach(page, identifier, detach: page);
    return identifier;
  }

  /// Cancels the teardown that [onPageDealloc] returned [identifier] for; false when it already ran or was cancelled.
  static bool cancelTeardown(Object page, int identifier) {
    final wasPending = _pending.remove(identifier) != null;
    if (wasPending) _finalizer.detach(page);
    return wasPending;
  }

  /// The finalizer's callback: runs the teardown of [identifier] if it is still pending, at most once.
  static bool runPending(int identifier) {
    final teardown = _pending.remove(identifier);
    if (teardown == null) return false;
    teardown();
    return true;
  }
}
