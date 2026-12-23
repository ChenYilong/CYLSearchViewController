// Web view support of the Android core ported to the React Native package, as plain TypeScript (no native view): the scheme
// completion of a URL field (`CYLSearchURLCompletion`) and the state machine of a page load (`CYLSearchPageLoadState`). The
// events keep the names of the Android `CYLSearchPageLoadCoordinator`; the container reports them from its web view.

const schemeWithAuthority = /^[A-Za-z][A-Za-z0-9+.-]*:\/\//;
const schemePrefix = /^[A-Za-z][A-Za-z0-9+.-]*:/;
const port = /^\d{1,5}([/?#].*)?$/s;
const defaultTemplate = 'https://www.google.com/search?q={query}';
const ipv4Octet = '(25[0-5]|2[0-4]\\d|1?\\d?\\d)';
const ipv4 = new RegExp(`^${ipv4Octet}(\\.${ipv4Octet}){3}$`);

// The host of a text without a scheme: up to the path, query or fragment, without user information and port.
function hostOf(text: string): string {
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

function isLocalOrLiteralHost(host: string): boolean {
  const name = host.toLowerCase();
  return (
    name === 'localhost' ||
    name.endsWith('.localhost') ||
    ipv4.test(name) ||
    (name.startsWith('[') && name.endsWith(']'))
  );
}

// The text as the Android core encodes it: percent-encoded UTF-8, `!'()*` too (a space is `%20`, not `+`).
function encodeQuery(text: string): string {
  return encodeURIComponent(text).replace(
    /[!'()*]/g,
    (c) => '%' + (c.codePointAt(0) ?? 0).toString(16).toUpperCase()
  );
}

// A text with a scheme, or one without spaces whose host has a dot, has a port, or is local or an IP literal.
function isWebAddress(text: string): boolean {
  if (CYLSearchURLCompletion.hasScheme(text)) {
    return true;
  }
  if (/\s/.test(text)) {
    return false;
  }
  const rest = text.startsWith('//') ? text.slice(2) : text;
  const name = hostOf(rest);
  if (isLocalOrLiteralHost(name)) {
    return true;
  }
  if (name.includes('.') && !name.startsWith('.') && !name.endsWith('.')) {
    return true;
  }
  const end = rest.search(/[/?#]/);
  const head = end < 0 ? rest : rest.slice(0, end);
  return head.includes(':') && port.test(head.slice(head.lastIndexOf(':') + 1));
}

/**
 * Turns what a person typed into a URL field into the address to load, and says whether a text names a scheme.
 */
export const CYLSearchURLCompletion = {
  /**
   * The default search engine of `address`: `{query}` stands for the encoded text (`defaultSearchEngineURLTemplate`).
   */
  defaultSearchEngineURLTemplate: defaultTemplate,

  /**
   * Whether `text` already names a scheme: `name://…`, or `name:…` when what follows the colon is not a port number
   * (`about:blank`, `mailto:a@b.c`); `localhost:8080` is a host with a port.
   */
  hasScheme(text: string): boolean {
    const trimmed = text.trim();
    if (schemeWithAuthority.test(trimmed)) {
      return true;
    }
    const prefix = schemePrefix.exec(trimmed);
    return prefix != null && !port.test(trimmed.slice(prefix[0].length));
  },

  /**
   * The address for `text`: trimmed; an empty text stays empty; a text with a scheme stays; `//host` gets a scheme; `http://`
   * for `localhost`, `*.localhost` and IP literals, else `https://`.
   */
  completedURL(text: string): string {
    const trimmed = text.trim();
    if (trimmed === '' || CYLSearchURLCompletion.hasScheme(trimmed)) {
      return trimmed;
    }
    const rest = trimmed.startsWith('//') ? trimmed.slice(2) : trimmed;
    return `${isLocalOrLiteralHost(hostOf(rest)) ? 'http' : 'https'}://${rest}`;
  },

  /**
   * The address to load for a submitted `text` (`address(forText:searchEngineURLTemplate:)`): a web address is completed as
   * `completedURL` does; anything else is searched with `searchEngineURLTemplate`. An empty text stays empty.
   */
  address(
    text: string,
    searchEngineURLTemplate: string = defaultTemplate
  ): string {
    const trimmed = text.trim();
    if (trimmed === '' || isWebAddress(trimmed)) {
      return CYLSearchURLCompletion.completedURL(trimmed);
    }
    const query = encodeQuery(trimmed);
    return searchEngineURLTemplate.split('{query}').join(query);
  },
};

/** Where the load of a page stands (`CYLSearchPageLoadState.phase`). */
export const CYLSearchPageLoadPhase = {
  Idle: 'Idle',
  Loading: 'Loading',
  Finished: 'Finished',
  Failed: 'Failed',
} as const;
export type CYLSearchPageLoadPhase =
  (typeof CYLSearchPageLoadPhase)[keyof typeof CYLSearchPageLoadPhase];

/** The state machine of a page load, without views: feed it the events of a page and show what it says. */
export class CYLSearchPageLoadState {
  private phaseValue: CYLSearchPageLoadPhase = CYLSearchPageLoadPhase.Idle;
  private progressValue = 0;
  private observers: {
    token: object;
    handler: (state: CYLSearchPageLoadState) => void;
  }[] = [];

  /** Where the load stands. */
  get phase(): CYLSearchPageLoadPhase {
    return this.phaseValue;
  }

  /** The load progress, 0 to 1. */
  get progress(): number {
    return this.progressValue;
  }

  /**
   * Calls `handler`, on the thread of the event, after `phase` or `progress` changed, or a second failure replaced the text or address (`addChangeObserver(_:)`). Any number
   * of observers (the search icon of `useCYLSearchLoadState`, a `CYLSearchLoadProgressHUD`); keep the token and pass it to
   * `removeChangeObserver`.
   */
  addChangeObserver(handler: (state: CYLSearchPageLoadState) => void): object {
    const token = {};
    this.observers.push({ token, handler });
    return token;
  }

  /** Stops the calls of the observer that `addChangeObserver` returned `token` for (`removeChangeObserver(_:)`). */
  removeChangeObserver(token: object): void {
    this.observers = this.observers.filter((entry) => entry.token !== token);
  }

  private setPhase(value: CYLSearchPageLoadPhase): void {
    const changed = this.phaseValue !== value;
    this.phaseValue = value;
    if (changed) {
      this.notifyObservers();
    }
  }

  private setProgress(value: number): void {
    const changed = this.progressValue !== value;
    this.progressValue = value;
    if (changed) {
      this.notifyObservers();
    }
  }

  // A copy: an observer may add or remove observers while it is called.
  private notifyObservers(): void {
    [...this.observers].forEach((entry) => entry.handler(this));
  }

  /** The address of the page that loads, is shown or failed; null before the first page and after it was left. */
  url: string | null = null;
  /** The description of the failure while `phase` is `Failed`, else null. */
  failureDescription: string | null = null;
  /** True from a pull to refresh until the page finishes, fails or is left. */
  isRefreshing = false;

  private startReported = false;
  private failedBeforeStart: string | null = null;

  /** Whether the field shows its stop button: a page is loading. */
  get isLoading(): boolean {
    return this.phase === CYLSearchPageLoadPhase.Loading;
  }

  /** Whether the progress shows: loading, not at the end yet, and no pull to refresh shows its own indicator. */
  get showsProgress(): boolean {
    return this.isLoading && !this.isRefreshing && this.progress < 1;
  }

  /** Whether the error page shows. */
  get showsFailure(): boolean {
    return this.phase === CYLSearchPageLoadPhase.Failed;
  }

  pageStarted(url: string | null): void {
    const keepsFailure =
      this.phase === CYLSearchPageLoadPhase.Failed &&
      url != null &&
      url === this.failedBeforeStart;
    this.failedBeforeStart = null;
    this.startReported = true;
    if (keepsFailure) {
      return;
    }
    if (this.phase !== CYLSearchPageLoadPhase.Loading) {
      this.setProgress(0);
    }
    this.setPhase(CYLSearchPageLoadPhase.Loading);
    this.failureDescription = null;
    if (url != null) {
      this.url = url;
    }
  }

  progressChanged(progress: number): void {
    if (this.phase === CYLSearchPageLoadPhase.Failed) {
      return;
    }
    const value = Number.isNaN(progress)
      ? 0
      : Math.min(1, Math.max(0, progress));
    if (value < 1 && this.phase !== CYLSearchPageLoadPhase.Loading) {
      this.setPhase(CYLSearchPageLoadPhase.Loading);
      this.startReported = false;
    }
    if (this.phase === CYLSearchPageLoadPhase.Loading) {
      this.setProgress(value);
    }
  }

  pageFinished(url: string | null): void {
    this.failedBeforeStart = null;
    this.startReported = false;
    this.isRefreshing = false;
    if (this.phase === CYLSearchPageLoadPhase.Failed) {
      return;
    }
    this.setPhase(CYLSearchPageLoadPhase.Finished);
    this.setProgress(1);
    if (url != null) {
      this.url = url;
    }
  }

  pageFailed(url: string | null, description: string | null): void {
    // A second failure changes no phase, so the observers are told here.
    const replaced =
      this.phase === CYLSearchPageLoadPhase.Failed &&
      (this.failureDescription !== description ||
        (url != null && url !== this.url));
    this.failedBeforeStart =
      this.startReported && (url == null || url === this.url) ? null : url;
    this.startReported = false;
    this.isRefreshing = false;
    // The text and the address first: an observer called by the phase change reads both (as on iOS).
    this.failureDescription = description;
    if (url != null) {
      this.url = url;
    }
    this.setPhase(CYLSearchPageLoadPhase.Failed);
    if (replaced) {
      this.notifyObservers();
    }
  }

  pageLeft(): void {
    this.setPhase(CYLSearchPageLoadPhase.Idle);
    this.url = null;
    this.setProgress(0);
    this.failureDescription = null;
    this.isRefreshing = false;
    this.startReported = false;
    this.failedBeforeStart = null;
  }

  addressChanged(url: string | null): void {
    if (url != null) {
      this.url = url;
    }
  }

  refreshStarted(): void {
    this.isRefreshing = true;
    this.failedBeforeStart = null;
  }

  retryStarted(): void {
    this.setPhase(CYLSearchPageLoadPhase.Loading);
    this.setProgress(0);
    this.failureDescription = null;
    this.failedBeforeStart = null;
    this.startReported = false;
  }
}

/**
 * Compiled and unit tested, not run on a device: the address field a `CYLSearchPageLoadCoordinator` drives (`searchBarView`): the fields of
 * a `CYLSearchBarView` that follow a page. The app keeps them in its state and passes them as the bar's props `text`,
 * `isLoading`, `canGoBack` and `canGoForward`; `isActive` says the person is editing (set it from the bar's
 * `onActiveChange`).
 */
export type CYLSearchPageLoadBar = {
  text: string;
  isLoading: boolean;
  canGoBack: boolean;
  canGoForward: boolean;
  isActive: boolean;
};

/**
 * Compiled and unit tested, not run on a device: drives what a page shows while it loads, together: the address field, the progress, the
 * error page and pull to refresh (`CYLSearchPageLoadCoordinator`). The owner of the page reports its events (`pageStarted`,
 * `progressChanged`, `pageFinished`, `pageFailed`, `pageLeft`, `addressChanged`, `historyChanged`); the views follow
 * `state`: `CYLSearchLoadProgressHUD` and `CYLSearchLoadErrorPage` take it as their prop, and a `RefreshControl` takes
 * `state.isRefreshing` and `beginRefreshing()`. The coordinator knows no web view class.
 */
export class CYLSearchPageLoadCoordinator {
  /** The state the views show: the phase, the address, the progress, the failure. */
  readonly state = new CYLSearchPageLoadState();

  /** Called by `retry()`: load the failed address again here (a web view's `reload`). */
  retryHandler: (() => void) | null = null;

  /**
   * Non-null enables pull to refresh: `beginRefreshing()` calls it, reload the page here; the indicator ends with
   * `pageFinished`, `pageFailed` or `pageLeft`. No progress bar shows during a pull.
   */
  refreshHandler: (() => void) | null = null;

  private bar: CYLSearchPageLoadBar | null = null;
  private readonly onChange: (() => void) | null = null;
  private shownURL: string | null = null;

  /**
   * `onChange` is called after every event: the field is a plain object, so re-render here to draw its new values.
   */
  constructor(
    searchBarView: CYLSearchPageLoadBar | null = null,
    onChange: (() => void) | null = null
  ) {
    this.bar = searchBarView;
    this.render();
    // Set after the first draw: nothing has changed yet, and the owner is still constructing.
    this.onChange = onChange;
  }

  /**
   * The address field, or null: its text follows the page's address (not while the person edits it), its `isLoading` the
   * load, and `historyChanged` sets its `canGoBack` and `canGoForward`.
   */
  get searchBarView(): CYLSearchPageLoadBar | null {
    return this.bar;
  }

  set searchBarView(value: CYLSearchPageLoadBar | null) {
    this.bar = value;
    this.shownURL = null;
    this.render();
  }

  /** A page starts to load, a reload too: the error page goes away, the field shows `url` and its stop button. */
  pageStarted(url: string | null): void {
    this.state.pageStarted(url);
    this.render();
  }

  /** The load progress, 0 to 1. Progress below 1 before `pageStarted` starts the loading state too. Ignored while the error page shows. */
  progressChanged(progress: number): void {
    this.state.progressChanged(progress);
    this.render();
  }

  /** The load ended: the progress and the refresh indicator end, the field shows its search button again. */
  pageFinished(url: string | null): void {
    this.state.pageFinished(url);
    this.render();
  }

  /** The page could not be loaded (main frame): the error page shows `description`. */
  pageFailed(url: string | null, description: string | null): void {
    this.state.pageFailed(url, description);
    this.render();
  }

  /** The page is gone and nothing loads: the progress, the error page and the refresh indicator go away; the field keeps its text. */
  pageLeft(): void {
    this.state.pageLeft();
    this.render();
  }

  /** The address changed without a new load being reported (a redirect, Back, a fragment): the field shows it, unless the person is editing. */
  addressChanged(url: string | null): void {
    this.state.addressChanged(url);
    this.render();
  }

  /** Whether the page can go back and forward: sets the field's `canGoBack` and `canGoForward`. */
  historyChanged(canGoBack: boolean, canGoForward: boolean): void {
    if (this.bar == null) {
      return;
    }
    this.bar.canGoBack = canGoBack;
    this.bar.canGoForward = canGoForward;
    this.onChange?.();
  }

  /** What the error page's Retry button does: the error page goes away, the loading state starts, `retryHandler` is called. */
  retry(): void {
    this.state.retryStarted();
    this.render();
    this.retryHandler?.();
  }

  /** A pull to refresh, or a refresh from code: shows the indicator (`state.isRefreshing`) and calls `refreshHandler`. Nothing without it, or while a refresh runs. */
  beginRefreshing(): void {
    if (this.refreshHandler == null || this.state.isRefreshing) {
      return;
    }
    this.state.refreshStarted();
    this.render();
    this.refreshHandler();
  }

  // Shows the state in the field; the progress and the error page follow the state themselves.
  private render(): void {
    const bar = this.bar;
    if (bar != null) {
      this.show(bar);
    }
    this.onChange?.();
  }

  private show(bar: CYLSearchPageLoadBar): void {
    bar.isLoading = this.state.isLoading;
    // Only an address the field has not shown yet: between a submit and the start of its page the state still holds the old
    // address, and the text the owner put into the field stays.
    const url = this.state.url;
    if (url != null && url !== this.shownURL && !bar.isActive) {
      this.shownURL = url;
      bar.text = url;
    }
  }
}

/**
 * Compiled and unit tested, not run on a device: runs a teardown when a page object (a web view ref, a page model) is collected (iOS
 * `CYLSearchPageLifecycle`). It uses `FinalizationRegistry` (Hermes support is for the owner to check): the teardown runs
 * asynchronously after the collection, not on the thread the page is freed on as on iOS, and not at all when the app exits
 * first. The teardown must not capture the page itself. The asynchronous teardown is accepted (owner, 2026-12-23).
 */
export class CYLSearchPageLifecycle {
  private static nextIdentifier = 1;
  private static readonly pending = new Map<number, () => void>();
  /** One unregister token per teardown: cancelling one must not drop another teardown of the same page. */
  private static readonly tokens = new Map<number, object>();
  private static registry: FinalizationRegistry<number> | undefined;

  /** Calls `teardown` once after `page` is collected; returns the identifier for `cancelTeardown`. */
  static onPageDealloc(page: object, teardown: () => void): number {
    const identifier = CYLSearchPageLifecycle.nextIdentifier++;
    if (typeof FinalizationRegistry === 'undefined') {
      // No registry on this runtime: the teardown can never run by collection, so keep nothing (the closure may capture the
      // page) and let cancelTeardown report false.
      return identifier;
    }
    CYLSearchPageLifecycle.pending.set(identifier, teardown);
    CYLSearchPageLifecycle.registry ??= new FinalizationRegistry<number>((id) =>
      CYLSearchPageLifecycle.runPending(id)
    );
    const token = {};
    CYLSearchPageLifecycle.tokens.set(identifier, token);
    CYLSearchPageLifecycle.registry.register(page, identifier, token);
    return identifier;
  }

  /** Cancels the teardown that `onPageDealloc` returned `identifier` for; false when it already ran or was cancelled. */
  static cancelTeardown(_page: object, identifier: number): boolean {
    const wasPending = CYLSearchPageLifecycle.pending.delete(identifier);
    const token = CYLSearchPageLifecycle.tokens.get(identifier);
    CYLSearchPageLifecycle.tokens.delete(identifier);
    if (wasPending && token !== undefined) {
      CYLSearchPageLifecycle.registry?.unregister(token);
    }
    return wasPending;
  }

  /** The registry's callback: runs the teardown of `identifier` if it is still pending, at most once. */
  private static runPending(identifier: number): boolean {
    const teardown = CYLSearchPageLifecycle.pending.get(identifier);
    if (teardown === undefined) {
      return false;
    }
    CYLSearchPageLifecycle.pending.delete(identifier);
    CYLSearchPageLifecycle.tokens.delete(identifier);
    teardown();
    return true;
  }
}
