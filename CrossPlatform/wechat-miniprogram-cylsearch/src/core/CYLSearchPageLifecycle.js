// CYLSearchPageLifecycle for the mini program (iOS `CYLSearchPageLifecycle`). UNVERIFIED (static): built on
// `FinalizationRegistry`; whether the mini program runtime has it is for the owner to check. The teardown runs asynchronously
// after the page object was collected, not at once as on iOS, and not at all when the app exits first. It must not capture the page.
'use strict';

const pending = new Map();
let nextIdentifier = 1;
let registry;

class CYLSearchPageLifecycle {
  /** Calls `teardown` once after `page` is collected; returns the identifier for `cancelTeardown`. */
  static onPageDealloc(page, teardown) {
    const identifier = nextIdentifier;
    nextIdentifier += 1;
    pending.set(identifier, teardown);
    if (!registry) registry = new FinalizationRegistry((id) => CYLSearchPageLifecycle.runPending(id));
    registry.register(page, identifier, page);
    return identifier;
  }

  /** Cancels the teardown that `onPageDealloc` returned `identifier` for; false when it already ran or was cancelled. */
  static cancelTeardown(page, identifier) {
    const wasPending = pending.delete(identifier);
    if (wasPending && registry) registry.unregister(page);
    return wasPending;
  }

  /** The registry's callback: runs the teardown of `identifier` if it is still pending, at most once. */
  static runPending(identifier) {
    const teardown = pending.get(identifier);
    if (!teardown) return false;
    pending.delete(identifier);
    teardown();
    return true;
  }
}

module.exports = { CYLSearchPageLifecycle };
