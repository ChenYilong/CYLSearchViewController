// Web view support of the Android core on HarmonyOS, without views: the scheme completion of a URL field
// (`CYLSearchURLCompletion`) and the state machine of a page load (`CYLSearchPageLoadState`, `CYLSearchPageLoadPhase`). The
// events keep the names of the Android `CYLSearchPageLoadCoordinator`; a container reports them from its `Web` component and
// shows what the state says. The coordinator itself (HUD, error page, refresh) is not ported: see docs/web-view-support.md.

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

/**
 * Turns what a person typed into a URL field into the address to load, and says whether a text names a scheme.
 */
class CYLSearchURLCompletion {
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
class CYLSearchPageLoadState {
  /** Where the load stands (a `CYLSearchPageLoadPhase` value). */
  phase: string = CYLSearchPageLoadPhase.Idle;
  /** The address of the page that loads, is shown or failed; null before the first page and after it was left. */
  url: string | null = null;
  /** The load progress, 0 to 1. */
  progress: number = 0;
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
      this.progress = 0;
    }
    this.phase = CYLSearchPageLoadPhase.Loading;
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
      this.phase = CYLSearchPageLoadPhase.Loading;
      this.startReported = false;
    }
    if (this.phase === CYLSearchPageLoadPhase.Loading) {
      this.progress = value;
    }
  }

  pageFinished(url: string | null): void {
    this.failedBeforeStart = null;
    this.startReported = false;
    this.isRefreshing = false;
    if (this.phase === CYLSearchPageLoadPhase.Failed) {
      return;
    }
    this.phase = CYLSearchPageLoadPhase.Finished;
    this.progress = 1;
    if (url !== null) {
      this.url = url;
    }
  }

  pageFailed(url: string | null, description: string | null): void {
    this.failedBeforeStart = this.startReported && (url === null || url === this.url) ? null : url;
    this.startReported = false;
    this.isRefreshing = false;
    this.phase = CYLSearchPageLoadPhase.Failed;
    this.failureDescription = description;
    if (url !== null) {
      this.url = url;
    }
  }

  pageLeft(): void {
    this.phase = CYLSearchPageLoadPhase.Idle;
    this.url = null;
    this.progress = 0;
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
    this.phase = CYLSearchPageLoadPhase.Loading;
    this.progress = 0;
    this.failureDescription = null;
    this.failedBeforeStart = null;
    this.startReported = false;
  }
}
// MARK: - Pure logic (end)

export { CYLSearchPageLoadPhase, CYLSearchPageLoadState, CYLSearchURLCompletion };
