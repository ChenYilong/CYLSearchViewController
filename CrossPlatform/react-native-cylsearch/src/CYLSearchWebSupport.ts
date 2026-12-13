// Web view support of the Android core ported to the React Native package, as plain TypeScript (no native view): the scheme
// completion of a URL field (`CYLSearchURLCompletion`) and the state machine of a page load (`CYLSearchPageLoadState`). The
// events keep the names of the Android `CYLSearchPageLoadCoordinator`; the container reports them from its web view.

const schemeWithAuthority = /^[A-Za-z][A-Za-z0-9+.-]*:\/\//;
const schemePrefix = /^[A-Za-z][A-Za-z0-9+.-]*:/;
const port = /^\d{1,5}([/?#].*)?$/s;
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

/**
 * Turns what a person typed into a URL field into the address to load, and says whether a text names a scheme.
 */
export const CYLSearchURLCompletion = {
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
  phase: CYLSearchPageLoadPhase = CYLSearchPageLoadPhase.Idle;
  /** The address of the page that loads, is shown or failed; null before the first page and after it was left. */
  url: string | null = null;
  /** The load progress, 0 to 1. */
  progress = 0;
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
      this.progress = 0;
    }
    this.phase = CYLSearchPageLoadPhase.Loading;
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
    if (url != null) {
      this.url = url;
    }
  }

  pageFailed(url: string | null, description: string | null): void {
    this.failedBeforeStart =
      this.startReported && (url == null || url === this.url) ? null : url;
    this.startReported = false;
    this.isRefreshing = false;
    this.phase = CYLSearchPageLoadPhase.Failed;
    this.failureDescription = description;
    if (url != null) {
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
    if (url != null) {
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
