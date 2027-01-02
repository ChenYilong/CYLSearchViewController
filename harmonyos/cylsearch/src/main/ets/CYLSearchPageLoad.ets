// Web view support of the Android core on HarmonyOS, without views: the scheme completion of a URL field
// (`CYLSearchURLCompletion`) and the state machine of a page load (`CYLSearchPageLoadState`, `CYLSearchPageLoadPhase`). The
// events keep the names of the Android `CYLSearchPageLoadCoordinator`; a container reports them from its `Web` component and
// shows what the state says. The coordinator (HUD, error page, refresh) is `CYLSearchPageLoadCoordinator`, in
// CYLSearchPageLoadCoordinator.ets.

// MARK: - Pure logic (begin): no ArkUI, no kit; harmonyos/scripts/host-logic-test.mjs runs it with Node.

const CYL_SCHEME_WITH_AUTHORITY: RegExp = /^[A-Za-z][A-Za-z0-9+.-]*:\/\//;
const CYL_SCHEME_PREFIX: RegExp = /^[A-Za-z][A-Za-z0-9+.-]*:/;
const CYL_PORT: RegExp = /^[0-9]{1,5}([/?#][\s\S]*)?$/;
const CYL_IPV4: RegExp = /^(25[0-5]|2[0-4][0-9]|1?[0-9]?[0-9])(\.(25[0-5]|2[0-4][0-9]|1?[0-9]?[0-9])){3}$/;

// The host of a text without a scheme: up to the path, query or fragment, without user information and port.
function cylURLHostOf(text: string): string {
  const end: number = text.search(/[/?#]/);
  const head: string = end < 0 ? text : text.substring(0, end);
  const authority: string = head.substring(head.lastIndexOf('@') + 1);
  if (authority.startsWith('[')) {
    const close: number = authority.indexOf(']');
    return (close < 0 ? authority : authority.substring(0, close)) + ']';
  }
  const colon: number = authority.indexOf(':');
  return colon < 0 ? authority : authority.substring(0, colon);
}

function cylIsLocalOrLiteralHost(host: string): boolean {
  const name: string = host.toLowerCase();
  return name === 'localhost' || name.endsWith('.localhost') || CYL_IPV4.test(name) ||
    (name.startsWith('[') && name.endsWith(']'));
}

const CYL_DEFAULT_SEARCH_ENGINE_URL_TEMPLATE: string = 'https://www.google.com/search?q={query}';

// A text with a scheme, or one without spaces whose host has a dot, has a port, or is local or an IP literal.
function cylIsWebAddress(text: string): boolean {
  if (CYLSearchURLCompletion.hasScheme(text)) {
    return true;
  }
  if (/\s/.test(text)) {
    return false;
  }
  const rest: string = text.startsWith('//') ? text.substring(2) : text;
  const name: string = cylURLHostOf(rest);
  if (cylIsLocalOrLiteralHost(name)) {
    return true;
  }
  if (name.includes('.') && !name.startsWith('.') && !name.endsWith('.')) {
    return true;
  }
  const end: number = rest.search(/[/?#]/);
  const head: string = end < 0 ? rest : rest.substring(0, end);
  return head.includes(':') && CYL_PORT.test(head.substring(head.lastIndexOf(':') + 1));
}

// The text as the Android core encodes it: percent-encoded UTF-8, `!'()*` too (a space is `%20`, not `+`).
function cylEncodeQuery(text: string): string {
  return encodeURIComponent(text).replace(/[!'()*]/g, (c: string): string => '%' + c.charCodeAt(0).toString(16).toUpperCase());
}

/**
 * Turns what a person typed into a URL field into the address to load, and says whether a text names a scheme.
 */
class CYLSearchURLCompletion {
  /**
   * The default search engine of `address`: `{query}` stands for the encoded text (iOS `defaultSearchEngineURLTemplate`).
   */
  static readonly defaultSearchEngineURLTemplate: string = CYL_DEFAULT_SEARCH_ENGINE_URL_TEMPLATE;

  /**
   * The address to load for a submitted `text` (iOS `address(forText:searchEngineURLTemplate:)`): a web address is
   * completed as `completedURL` does; anything else is searched with `searchEngineURLTemplate`. An empty text stays empty.
   */
  static address(text: string, searchEngineURLTemplate: string = CYL_DEFAULT_SEARCH_ENGINE_URL_TEMPLATE): string {
    const trimmed: string = text.trim();
    if (trimmed === '' || cylIsWebAddress(trimmed)) {
      return CYLSearchURLCompletion.completedURL(trimmed);
    }
    return searchEngineURLTemplate.split('{query}').join(cylEncodeQuery(trimmed));
  }

  /**
   * Whether `text` already names a scheme: `name://…`, or `name:…` when what follows the colon is not a port number
   * (`about:blank`, `mailto:a@b.c`); `localhost:8080` is a host with a port.
   */
  static hasScheme(text: string): boolean {
    const trimmed: string = text.trim();
    if (CYL_SCHEME_WITH_AUTHORITY.test(trimmed)) {
      return true;
    }
    const prefix: RegExpExecArray | null = CYL_SCHEME_PREFIX.exec(trimmed);
    return prefix !== null && !CYL_PORT.test(trimmed.substring(prefix[0].length));
  }

  /**
   * The address for `text`: trimmed; an empty text stays empty; a text with a scheme stays; `//host` gets a scheme; `http://`
   * for `localhost`, `*.localhost` and IP literals, else `https://`.
   */
  static completedURL(text: string): string {
    const trimmed: string = text.trim();
    if (trimmed === '' || CYLSearchURLCompletion.hasScheme(trimmed)) {
      return trimmed;
    }
    const rest: string = trimmed.startsWith('//') ? trimmed.substring(2) : trimmed;
    const scheme: string = cylIsLocalOrLiteralHost(cylURLHostOf(rest)) ? 'http' : 'https';
    return `${scheme}://${rest}`;
  }
}

/**
 * The animation engines that can play the animated search icon, by the type names of CYLAnimatedItem (iOS
 * `CYLSearchIconEngines`). An engine is in the app when the app registered it with CYLAnimatedItem's type registry.
 */
class CYLSearchIconEngines {
  /** The Lottie engine (a `.json` or `.lottie` file). */
  static readonly lottie: string = 'Lottie';
  /** The GIF engine. */
  static readonly gif: string = 'GIF';
  /** The Rive engine (`CYLSearchIcon.riv`: artboard `SEARCH`, state machine `SEARCH_Interactivity`, input `active`). */
  static readonly rive: string = 'Rive';
  /** The PAG engine. */
  static readonly pag: string = 'PAG';
  /** The SVGA engine. */
  static readonly svga: string = 'SVGA';
  /** Every engine type, in the order the bar prefers one when the app names none and only one is in the build. */
  static readonly all: string[] = ['Lottie', 'GIF', 'Rive', 'PAG', 'SVGA'];
  private static registered: string[] = [];

  /**
   * Tells the core which engines the app registered (`CYLAnimatedItemTypeRegistry.registeredTypes()` of cyl-animated-item):
   * ArkTS has no way to ask another package at run time without importing it, so the app passes the list once at start.
   */
  static setRegisteredEngines(names: string[]): void {
    CYLSearchIconEngines.registered = names.slice();
  }

  /**
   * The engines the app loaded: those it registered, and GIF, which the platform decodes.
   */
  static available(): string[] {
    return CYLSearchIconEngines.all.filter((name: string): boolean =>
      name === CYLSearchIconEngines.gif || CYLSearchIconEngines.registered.some((r: string): boolean => r.toLowerCase() === name.toLowerCase()));
  }

  /**
   * What the bar plays with: `preferred` when it is loaded; else the only engine besides GIF (GIF is built in, not a
   * loaded library, so it plays only when named); else undefined (none, or several and none named).
   */
  static resolve(preferred: string | undefined, available: string[]): string | undefined {
    if (preferred !== undefined && preferred !== '') {
      return available.find((name: string): boolean => name.toLowerCase() === preferred.toLowerCase());
    }
    const loaded: string[] = available.filter((name: string): boolean => name.toLowerCase() !== 'gif');
    return loaded.length === 1 ? loaded[0] : undefined;
  }
}

/**
 * Where the load of a page stands (`CYLSearchPageLoadState.phase`).
 */
class CYLSearchPageLoadPhase {
  static readonly Idle: string = 'Idle';
  static readonly Loading: string = 'Loading';
  static readonly Finished: string = 'Finished';
  static readonly Failed: string = 'Failed';
}

/**
 * The state machine of a page load, without views: feed it the events of a page and show what it says.
 */
class CYLSearchPageLoadObserver {
  token: number = 0;
  handler: (state: CYLSearchPageLoadState) => void;

  constructor(token: number, handler: (state: CYLSearchPageLoadState) => void) {
    this.token = token;
    this.handler = handler;
  }
}

class CYLSearchPageLoadState {
  private phaseValue: string = CYLSearchPageLoadPhase.Idle;
  private progressValue: number = 0;
  private observers: CYLSearchPageLoadObserver[] = [];
  private nextToken: number = 1;

  /** Where the load stands (a `CYLSearchPageLoadPhase` value). */
  get phase(): string {
    return this.phaseValue;
  }

  /** The load progress, 0 to 1. */
  get progress(): number {
    return this.progressValue;
  }

  /**
   * Calls `handler`, on the thread of the event, after `phase` or `progress` changed, or a second failure replaced the text or address (iOS `addChangeObserver(_:)`). Any
   * number of observers (the search icon of `CYLSearchBarView.bindLoadState`, a `CYLSearchLoadProgressHUD`); keep the
   * token and pass it to `removeChangeObserver`.
   */
  addChangeObserver(handler: (state: CYLSearchPageLoadState) => void): number {
    const token: number = this.nextToken;
    this.nextToken += 1;
    this.observers.push(new CYLSearchPageLoadObserver(token, handler));
    return token;
  }

  /** Stops the calls of the observer that `addChangeObserver` returned `token` for (iOS `removeChangeObserver(_:)`). */
  removeChangeObserver(token: number): void {
    this.observers = this.observers.filter((entry: CYLSearchPageLoadObserver): boolean => entry.token !== token);
  }

  private setPhase(value: string): void {
    const changed: boolean = this.phaseValue !== value;
    this.phaseValue = value;
    if (changed) {
      this.notifyObservers();
    }
  }

  private setProgress(value: number): void {
    const changed: boolean = this.progressValue !== value;
    this.progressValue = value;
    if (changed) {
      this.notifyObservers();
    }
  }

  // A copy: an observer may add or remove observers while it is called.
  private notifyObservers(): void {
    this.observers.slice().forEach((entry: CYLSearchPageLoadObserver): void => entry.handler(this));
  }

  /** The address of the page that loads, is shown or failed; null before the first page and after it was left. */
  url: string | null = null;
  /** The description of the failure while `phase` is `Failed`, else null. */
  failureDescription: string | null = null;
  /** True from a pull to refresh until the page finishes, fails or is left. */
  isRefreshing: boolean = false;
  private startReported: boolean = false;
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
    const keepsFailure: boolean = this.phase === CYLSearchPageLoadPhase.Failed && url !== null &&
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
    if (url !== null) {
      this.url = url;
    }
  }

  progressChanged(progress: number): void {
    if (this.phase === CYLSearchPageLoadPhase.Failed) {
      return;
    }
    const value: number = Number.isNaN(progress) ? 0 : Math.min(1, Math.max(0, progress));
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
    if (url !== null) {
      this.url = url;
    }
  }

  pageFailed(url: string | null, description: string | null): void {
    // A second failure changes no phase, so the observers are told here.
    const replaced: boolean = this.phase === CYLSearchPageLoadPhase.Failed &&
      (this.failureDescription !== description || (url !== null && url !== this.url));
    this.failedBeforeStart = this.startReported && (url === null || url === this.url) ? null : url;
    this.startReported = false;
    this.isRefreshing = false;
    // The text and the address first: an observer called by the phase change reads both (as on iOS).
    this.failureDescription = description;
    if (url !== null) {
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
    if (url !== null) {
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
 * The error page of a page that failed to load, without views (iOS `CYLSearchLoadErrorPage`): follows a
 * `CYLSearchPageLoadState`, says whether the error page shows (`isShowing`), and runs the Retry action: the state leaves the
 * failure at once (`retryStarted()`), then `retryHandler` reloads the page. The container draws the placeholder while `isShowing`.
 */
class CYLSearchLoadErrorPage {
  /** Called after the Retry action started the retry; the app reloads the page here. */
  retryHandler: (() => void) | undefined = undefined;
  private showing: boolean = false;
  private state: CYLSearchPageLoadState | undefined = undefined;
  private token: number = -1;

  /** An error page that follows `state` until `stop()` (iOS `init(state:container:)`, without the container). */
  constructor(state: CYLSearchPageLoadState) {
    this.state = state;
    this.token = state.addChangeObserver((value: CYLSearchPageLoadState): void => {
      this.showing = value.showsFailure;
    });
    this.showing = state.showsFailure;
  }

  /** Whether the error page shows now. */
  get isShowing(): boolean {
    return this.showing;
  }

  /** The description of the failure to show as a hint above the Retry button, else null. */
  get failureDescription(): string | null {
    return this.state !== undefined && this.showing ? this.state.failureDescription : null;
  }

  /** The Retry action: the state leaves the failure, then `retryHandler` runs. Nothing happens while no error page shows. */
  retry(): void {
    if (this.state === undefined || !this.showing) {
      return;
    }
    this.state.retryStarted();
    if (this.retryHandler !== undefined) {
      this.retryHandler();
    }
  }

  /** Stops following the state and hides the error page (iOS `stop()`). */
  stop(): void {
    if (this.state !== undefined) {
      this.state.removeChangeObserver(this.token);
    }
    this.state = undefined;
    this.token = -1;
    this.showing = false;
  }
}
/** The unregister token of one teardown (ArkTS has no untyped object literals). */
class CYLTeardownToken {
}
/**
 * Runs a teardown when a page object (a web view, a page component model) is collected: remove its observers, handlers and
 * refresh handler there. The teardown must not capture the page itself (iOS `CYLSearchPageLifecycle`).
 *
 * Built with hvigor at commit cdb9ee1b, not run on a device: built on `FinalizationRegistry`; whether ArkTS on API 21 has it is for the owner to check. The
 * teardown runs asynchronously after the page was collected, on the thread of the registry, not on the thread the page is
 * freed on as on iOS, and not at all when the app exits first.
 */
class CYLSearchPageLifecycle {
  private static nextIdentifier: number = 1;
  private static pending: Map<number, () => void> = new Map<number, () => void>();
  /** One unregister token per teardown: cancelling one must not drop another teardown of the same page. */
  private static tokens: Map<number, CYLTeardownToken> = new Map<number, CYLTeardownToken>();
  private static registry: FinalizationRegistry<number> | undefined = undefined;

  /** Calls `teardown` once after `page` is collected; returns the identifier for `cancelTeardown` (iOS `onPageDealloc(_:teardown:)`). */
  static onPageDealloc(page: object, teardown: () => void): number {
    const identifier: number = CYLSearchPageLifecycle.nextIdentifier;
    CYLSearchPageLifecycle.nextIdentifier += 1;
    if (typeof FinalizationRegistry === 'undefined') {
      // No registry on this runtime: the teardown can never run by collection, so keep nothing (the closure may capture the page)
      // and let cancelTeardown report false.
      return identifier;
    }
    CYLSearchPageLifecycle.pending.set(identifier, teardown);
    if (CYLSearchPageLifecycle.registry === undefined) {
      CYLSearchPageLifecycle.registry = new FinalizationRegistry<number>((id: number): void => {
        CYLSearchPageLifecycle.runPending(id);
      });
    }
    const token: CYLTeardownToken = new CYLTeardownToken();
    CYLSearchPageLifecycle.tokens.set(identifier, token);
    CYLSearchPageLifecycle.registry.register(page, identifier, token);
    return identifier;
  }

  /** Cancels the teardown that `onPageDealloc` returned `identifier` for; false when it already ran or was cancelled (iOS `cancelTeardown(_:identifier:)`). */
  static cancelTeardown(page: object, identifier: number): boolean {
    const wasPending: boolean = CYLSearchPageLifecycle.pending.delete(identifier);
    const token: CYLTeardownToken | undefined = CYLSearchPageLifecycle.tokens.get(identifier);
    CYLSearchPageLifecycle.tokens.delete(identifier);
    if (wasPending && token !== undefined && CYLSearchPageLifecycle.registry !== undefined) {
      CYLSearchPageLifecycle.registry.unregister(token);
    }
    return wasPending;
  }

  /** The registry's callback: runs the teardown of `identifier` if it is still pending, at most once. */
  static runPending(identifier: number): boolean {
    const teardown: (() => void) | undefined = CYLSearchPageLifecycle.pending.get(identifier);
    if (teardown === undefined) {
      return false;
    }
    CYLSearchPageLifecycle.pending.delete(identifier);
    CYLSearchPageLifecycle.tokens.delete(identifier);
    teardown();
    return true;
  }
}
// MARK: - Pure logic (end)

/**
 * The progress bar of a page load (iOS `CYLSearchLoadProgressHUD`): follows a `CYLSearchPageLoadState` and says whether the
 * bar shows and how far it is. Draw it with `CYLSearchLoadProgressHUDView`, at the top of the page.
 */
@ObservedV2
class CYLSearchLoadProgressHUD {
  /** Whether the progress bar shows: a page loads, not at the end, and no pull to refresh shows its own indicator. */
  @Trace visible: boolean = false;
  /** How far the bar is, 0 to 1. */
  @Trace fraction: number = 0;
  private state: CYLSearchPageLoadState | undefined = undefined;
  private token: number = -1;

  constructor(state?: CYLSearchPageLoadState) {
    if (state !== undefined) {
      this.bind(state);
    }
  }

  /** Follows `state` (iOS `init(state:container:)`); a second call replaces the first. */
  bind(state: CYLSearchPageLoadState): void {
    this.stop();
    this.state = state;
    const apply = (value: CYLSearchPageLoadState): void => {
      this.visible = value.showsProgress;
      this.fraction = value.progress;
    };
    this.token = state.addChangeObserver(apply);
    apply(state);
  }

  /** Stops following the state and hides the bar (iOS `stop()`). */
  stop(): void {
    if (this.state !== undefined) {
      this.state.removeChangeObserver(this.token);
    }
    this.state = undefined;
    this.token = -1;
    this.visible = false;
    this.fraction = 0;
  }
}

/**
 * Draws a `CYLSearchLoadProgressHUD`: a 3 vp bar at the top of its parent.
 */
@ComponentV2
struct CYLSearchLoadProgressHUDView {
  /** The model to draw. */
  @Require @Param hud: CYLSearchLoadProgressHUD;
  /** The bar's color. */
  @Param color: ResourceColor = $r('sys.color.ohos_id_color_emphasize');

  build() {
    if (this.hud.visible) {
      Progress({ value: this.hud.fraction * 100, total: 100, type: ProgressType.Linear })
        .width('100%')
        .height(3)
        .color(this.color)
        .accessibilityLevel('no')
    }
  }
}

export {
  CYLSearchIconEngines, CYLSearchLoadErrorPage, CYLSearchLoadProgressHUD, CYLSearchLoadProgressHUDView, CYLSearchPageLifecycle, CYLSearchPageLoadPhase,
  CYLSearchPageLoadState, CYLSearchURLCompletion
};
