// CYLSearchPageLifecycle for the mini program (iOS `CYLSearchPageLifecycle`). UNVERIFIED (static): built on
// `FinalizationRegistry`; whether the mini program runtime has it is for the owner to check. The teardown runs asynchronously
// after the page object was collected, not at once as on iOS, and not at all when the app exits first. It must not capture the page.
'use strict';

const pending = new Map();
// One unregister token per teardown: cancelling one must not drop another teardown of the same page.
const tokens = new Map();
let nextIdentifier = 1;
let registry;

class CYLSearchPageLifecycle {
  /** Calls `teardown` once after `page` is collected; returns the identifier for `cancelTeardown`. */
  static onPageDealloc(page, teardown) {
    const identifier = nextIdentifier;
    nextIdentifier += 1;
    // No registry on this runtime: the teardown can never run by collection, so keep nothing (the closure may capture the page)
    // and let cancelTeardown report false.
    if (typeof FinalizationRegistry === 'undefined') return identifier;
    pending.set(identifier, teardown);
    if (!registry) registry = new FinalizationRegistry((id) => CYLSearchPageLifecycle.runPending(id));
    const token = {};
    tokens.set(identifier, token);
    registry.register(page, identifier, token);
    return identifier;
  }

  /** Cancels the teardown that `onPageDealloc` returned `identifier` for; false when it already ran or was cancelled. */
  static cancelTeardown(page, identifier) {
    const wasPending = pending.delete(identifier);
    const token = tokens.get(identifier);
    tokens.delete(identifier);
    if (wasPending && token && registry) registry.unregister(token);
    return wasPending;
  }

  /** The registry's callback: runs the teardown of `identifier` if it is still pending, at most once. */
  static runPending(identifier) {
    const teardown = pending.get(identifier);
    if (!teardown) return false;
    pending.delete(identifier);
    tokens.delete(identifier);
    teardown();
    return true;
  }
}

module.exports = { CYLSearchPageLifecycle };
