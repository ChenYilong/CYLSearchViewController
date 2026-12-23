// The scheme completion of the URL field and the state machine of a page load (web view support), ported from the Android
// tests CYLSearchURLCompletionTest and CYLSearchPageLoadStateTest: the same cases, case by case.
/* eslint-disable no-script-url -- the Android case list includes a javascript: address that must stay a scheme */
import { describe, expect, it } from '@jest/globals';
import {
  CYLSearchPageLifecycle,
  CYLSearchPageLoadPhase,
  CYLSearchPageLoadState,
  CYLSearchURLCompletion,
} from '../CYLSearchWebSupport';

const { completedURL, hasScheme } = CYLSearchURLCompletion;
const page = 'https://example.com/';
const assert = {
  equal: (actual: unknown, expected: unknown, _message?: string) =>
    expect(actual).toBe(expected),
};

describe('CYLSearchURLCompletion and CYLSearchPageLoadState', () => {
  it('aTextWithoutASchemeGetsHttps', () => {
    assert.equal(completedURL('example.com'), 'https://example.com');
    assert.equal(
      completedURL('example.com/a?b=c#d'),
      'https://example.com/a?b=c#d'
    );
    assert.equal(
      completedURL('example.com:8443/x'),
      'https://example.com:8443/x'
    );
    assert.equal(completedURL('user@example.com'), 'https://user@example.com');
    assert.equal(
      completedURL('localhost.example.com'),
      'https://localhost.example.com'
    );
    assert.equal(completedURL('1.2.3.example'), 'https://1.2.3.example');
    assert.equal(completedURL('999.1.1.1'), 'https://999.1.1.1');
  });

  it('localhostAndIPLiteralsGetHttp', () => {
    assert.equal(completedURL('localhost'), 'http://localhost');
    assert.equal(completedURL('localhost:8080'), 'http://localhost:8080');
    assert.equal(
      completedURL('localhost:8766/tall.html'),
      'http://localhost:8766/tall.html'
    );
    assert.equal(completedURL('LOCALHOST/x'), 'http://LOCALHOST/x');
    assert.equal(
      completedURL('app.localhost:3000'),
      'http://app.localhost:3000'
    );
    assert.equal(completedURL('127.0.0.1'), 'http://127.0.0.1');
    assert.equal(
      completedURL('127.0.0.1:8000/index.html'),
      'http://127.0.0.1:8000/index.html'
    );
    assert.equal(completedURL('10.0.2.2:8766'), 'http://10.0.2.2:8766');
    assert.equal(
      completedURL('192.168.1.20/admin'),
      'http://192.168.1.20/admin'
    );
    assert.equal(completedURL('[::1]:8080/x'), 'http://[::1]:8080/x');
    assert.equal(completedURL('[fe80::1]'), 'http://[fe80::1]');
    assert.equal(
      completedURL('user@localhost:9000'),
      'http://user@localhost:9000'
    );
  });

  it('aTextWithASchemeStays', () => {
    for (const text of [
      'https://example.com',
      'http://example.com',
      'HTTP://EXAMPLE.COM',
      'file:///sdcard/a.html',
      'ftp://host/x',
      'about:blank',
      'mailto:someone@example.com',
      'data:text/html,<b>x</b>',
      'javascript:void(0)',
      'tel:+123',
      'http://localhost:8080',
    ]) {
      assert.equal(completedURL(text), text);
      assert.equal(hasScheme(text), true, text);
    }
  });

  it('aHostWithAPortIsNotAScheme', () => {
    assert.equal(hasScheme('localhost:8080'), false);
    assert.equal(hasScheme('example.com:80/path'), false);
    assert.equal(hasScheme('example.com:65535?x=1'), false);
    assert.equal(hasScheme('example.com'), false);
    assert.equal(hasScheme('//example.com'), false);
    assert.equal(hasScheme('name:123456'), true, 'six digits are no port');
  });

  it('whitespaceIsTrimmedAndAnEmptyTextStaysEmpty', () => {
    assert.equal(completedURL('  example.com \n'), 'https://example.com');
    assert.equal(completedURL(' https://example.com '), 'https://example.com');
    assert.equal(completedURL(''), '');
    assert.equal(completedURL('   '), '');
  });

  it('aProtocolRelativeTextGetsOnlyTheScheme', () => {
    assert.equal(completedURL('//example.com/x'), 'https://example.com/x');
    assert.equal(completedURL('//localhost:8080'), 'http://localhost:8080');
  });

  it('aNewStateIsIdle', () => {
    const state = new CYLSearchPageLoadState();
    assert.equal(state.phase, CYLSearchPageLoadPhase.Idle);
    assert.equal(state.url, null);
    assert.equal(state.progress, 0);
    assert.equal(state.isLoading, false);
    assert.equal(state.showsProgress, false);
    assert.equal(state.showsFailure, false);
    assert.equal(state.isRefreshing, false);
  });

  it('aLoadStartsProgressesAndFinishes', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    assert.equal(state.phase, CYLSearchPageLoadPhase.Loading);
    assert.equal(state.url, page);
    assert.equal(state.isLoading, true);
    assert.equal(
      state.showsProgress,
      true,
      'the bar shows from the start, at 0'
    );
    state.progressChanged(0.4);
    assert.equal(state.progress, 0.4);
    state.progressChanged(1);
    assert.equal(
      state.isLoading,
      true,
      'still loading until the end is reported'
    );
    assert.equal(state.showsProgress, false, 'a full bar ends');
    state.pageFinished(page);
    assert.equal(state.phase, CYLSearchPageLoadPhase.Finished);
    assert.equal(state.progress, 1);
    assert.equal(state.isLoading, false);
    assert.equal(state.showsProgress, false);
  });

  it('progressIsClamped', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    state.progressChanged(-3);
    assert.equal(state.progress, 0);
    state.progressChanged(7);
    assert.equal(state.progress, 1);
    state.progressChanged(NaN);
    assert.equal(state.progress, 0);
  });

  it('progressBeforeTheStartBeginsTheLoadAndIsKept', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFinished(page);
    state.progressChanged(0.1);
    assert.equal(
      state.isLoading,
      true,
      'a slow response: progress arrives before the page starts'
    );
    assert.equal(state.url, page, 'the old address until the new page starts');
    state.pageStarted('https://example.com/slow');
    assert.equal(state.progress, 0.1);
    assert.equal(state.url, 'https://example.com/slow');
  });

  it('aFullProgressAfterTheEndStartsNothing', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFinished(page);
    state.progressChanged(1);
    assert.equal(state.phase, CYLSearchPageLoadPhase.Finished);
  });

  it('aSecondLoadStartsAtZero', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    state.progressChanged(0.8);
    state.pageFinished(page);
    state.pageStarted('https://example.com/next');
    assert.equal(state.progress, 0);
    assert.equal(state.showsProgress, true);
  });

  it('theFailureDescriptionAndAddressAreSetBeforeAnObserverSeesTheFailedPhase', () => {
    const state = new CYLSearchPageLoadState();
    let seen: string | null = null;
    let seenURL: string | null = null;
    state.addChangeObserver((s) => {
      if (s.phase === CYLSearchPageLoadPhase.Failed) {
        seen = s.failureDescription;
        seenURL = s.url;
      }
    });
    state.pageFailed(page, 'net::ERR_CONNECTION_REFUSED');
    assert.equal(seen, 'net::ERR_CONNECTION_REFUSED');
    assert.equal(seenURL, page);
  });

  it('aFailureAfterTheStartShowsTheErrorPageAndTheEndKeepsIt', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    state.progressChanged(0.3);
    state.pageFailed(page, 'net::ERR_CONNECTION_REFUSED');
    assert.equal(state.phase, CYLSearchPageLoadPhase.Failed);
    assert.equal(state.failureDescription, 'net::ERR_CONNECTION_REFUSED');
    assert.equal(state.showsFailure, true);
    assert.equal(state.isLoading, false);
    assert.equal(state.showsProgress, false);
    state.progressChanged(0.9);
    assert.equal(
      state.showsProgress,
      false,
      "progress of the web view's own error page shows nothing"
    );
    state.pageFinished(page);
    assert.equal(
      state.showsFailure,
      true,
      'a web view reports the end of a failed load too'
    );
  });

  it('aReloadAfterAFailureRemovesTheErrorPage', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFailed(page, 'refused');
    state.pageFinished(page);
    state.pageStarted(page);
    assert.equal(state.phase, CYLSearchPageLoadPhase.Loading);
    assert.equal(state.failureDescription, null);
    assert.equal(state.showsFailure, false);
  });

  it('aReloadWithoutAReportedEndRemovesTheErrorPageToo', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFailed(page, 'refused');
    state.pageStarted(page);
    assert.equal(state.phase, CYLSearchPageLoadPhase.Loading);
  });

  it('aFailureBeforeItsStartSurvivesThatStart', () => {
    const state = new CYLSearchPageLoadState();
    state.pageFailed(page, 'HTTP 404');
    state.pageStarted(page);
    assert.equal(
      state.showsFailure,
      true,
      'an HTTP error arrives before the page starts'
    );
    assert.equal(state.failureDescription, 'HTTP 404');
    state.pageFinished(page);
    assert.equal(state.showsFailure, true);
    state.pageStarted(page);
    assert.equal(state.showsFailure, false, 'the next start is a new load');
  });

  it('aFailureBeforeItsStartSurvivesAlsoAfterEarlyProgress', () => {
    const state = new CYLSearchPageLoadState();
    state.progressChanged(0.1);
    state.pageFailed(page, 'HTTP 500');
    state.pageStarted(page);
    assert.equal(state.showsFailure, true);
  });

  it('aFailureOfAnotherAddressThanTheOneThatLoadsSurvivesItsStart', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFailed('https://example.com/missing', 'HTTP 404');
    state.pageStarted('https://example.com/missing');
    assert.equal(
      state.showsFailure,
      true,
      'the first load never reported its end'
    );
  });

  it('aStartOfAnotherAddressRemovesAFailureReportedBeforeIt', () => {
    const state = new CYLSearchPageLoadState();
    state.pageFailed(page, 'HTTP 404');
    state.pageStarted('https://example.com/other');
    assert.equal(state.phase, CYLSearchPageLoadPhase.Loading);
    assert.equal(state.url, 'https://example.com/other');
  });

  it('theFailedAddressIsTheAddress', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFinished(page);
    state.pageFailed('https://nowhere.example/', 'refused');
    assert.equal(state.url, 'https://nowhere.example/');
    state.pageFailed(null, 'again');
    assert.equal(
      state.url,
      'https://nowhere.example/',
      'a failure without an address keeps it'
    );
  });

  it('retryLeavesTheFailureAtOnce', () => {
    const state = new CYLSearchPageLoadState();
    state.pageFailed(page, 'HTTP 404');
    state.retryStarted();
    assert.equal(state.phase, CYLSearchPageLoadPhase.Loading);
    assert.equal(state.url, page);
    assert.equal(state.showsProgress, true);
    state.pageFailed(page, 'HTTP 404');
    state.pageStarted(page);
    assert.equal(state.showsFailure, true, 'the retry failed the same way');
  });

  it('aPullToRefreshHidesTheProgressUntilTheLoadEnds', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFinished(page);
    state.refreshStarted();
    assert.equal(state.isRefreshing, true);
    state.pageStarted(page);
    state.progressChanged(0.5);
    assert.equal(state.isLoading, true);
    assert.equal(state.showsProgress, false, 'the pull has its own indicator');
    state.pageFinished(page);
    assert.equal(state.isRefreshing, false);
  });

  it('aFailureEndsThePullToRefresh', () => {
    const state = new CYLSearchPageLoadState();
    state.refreshStarted();
    state.pageStarted(page);
    state.pageFailed(page, 'refused');
    assert.equal(state.isRefreshing, false);
    assert.equal(state.showsFailure, true);
  });

  it('leavingThePageResetsEverything', () => {
    const state = new CYLSearchPageLoadState();
    state.refreshStarted();
    state.pageStarted(page);
    state.progressChanged(0.5);
    state.pageLeft();
    assert.equal(state.phase, CYLSearchPageLoadPhase.Idle);
    assert.equal(state.url, null);
    assert.equal(state.progress, 0);
    assert.equal(state.isRefreshing, false);
    state.pageFailed(page, 'x');
    state.pageLeft();
    assert.equal(state.showsFailure, false);
    assert.equal(state.failureDescription, null);
  });

  it('anAddressChangeKeepsThePhase', () => {
    const state = new CYLSearchPageLoadState();
    state.pageStarted(page);
    state.pageFinished(page);
    state.addressChanged('https://example.com/#section');
    assert.equal(state.url, 'https://example.com/#section');
    assert.equal(state.phase, CYLSearchPageLoadPhase.Finished);
    state.addressChanged(null);
    assert.equal(state.url, 'https://example.com/#section');
  });
});

describe('CYLSearchPageLifecycle (the deterministic part; Hermes support of the registry is open)', () => {
  it('runsATeardownAtMostOnce', () => {
    let calls = 0;
    const id = CYLSearchPageLifecycle.onPageDealloc({}, () => {
      calls += 1;
    });
    expect(CYLSearchPageLifecycle['runPending'](id)).toBe(true);
    expect(CYLSearchPageLifecycle['runPending'](id)).toBe(false);
    expect(calls).toBe(1);
  });
  it('aCancelledTeardownNeverRuns', () => {
    const target = {};
    const id = CYLSearchPageLifecycle.onPageDealloc(target, () => {
      throw new Error('must not run');
    });
    expect(CYLSearchPageLifecycle.cancelTeardown(target, id)).toBe(true);
    expect(CYLSearchPageLifecycle.cancelTeardown(target, id)).toBe(false);
    expect(CYLSearchPageLifecycle['runPending'](id)).toBe(false);
  });
  it('cancellingOneTeardownOfAPageKeepsTheOtherRegistered', () => {
    const target = {};
    const first = CYLSearchPageLifecycle.onPageDealloc(target, () => undefined);
    const second = CYLSearchPageLifecycle.onPageDealloc(
      target,
      () => undefined
    );
    // The registry exists now; watch which registrations are dropped (one unregister token per teardown).
    const registry = (
      CYLSearchPageLifecycle as unknown as {
        registry: FinalizationRegistry<number>;
      }
    ).registry;
    const unregistered: unknown[] = [];
    const original = registry.unregister.bind(registry);
    registry.unregister = (token: object) => {
      unregistered.push(token);
      return original(token);
    };
    try {
      expect(CYLSearchPageLifecycle.cancelTeardown(target, first)).toBe(true);
      expect(unregistered).toHaveLength(1);
      expect(unregistered[0]).not.toBe(target);
      expect(CYLSearchPageLifecycle.cancelTeardown(target, second)).toBe(true);
      expect(unregistered).toHaveLength(2);
      expect(unregistered[1]).not.toBe(unregistered[0]);
    } finally {
      registry.unregister = original;
    }
  });
});

describe('a second failure', () => {
  it('tells the observers of the new text once', () => {
    const state = new CYLSearchPageLoadState();
    state.pageFailed('https://a.b/', 'first');
    const seen: (string | null)[] = [];
    state.addChangeObserver((s) => seen.push(s.failureDescription));
    state.pageFailed('https://a.b/', 'second');
    state.pageFailed('https://a.b/', 'second');
    expect(seen).toEqual(['second']);
  });
});
