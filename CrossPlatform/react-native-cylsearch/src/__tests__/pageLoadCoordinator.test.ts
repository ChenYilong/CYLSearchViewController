// The pure logic of CYLSearchPageLoadCoordinator (the port of the iOS and Android coordinator).
import { describe, expect, it } from '@jest/globals';
import {
  CYLSearchPageLoadCoordinator,
  CYLSearchPageLoadPhase,
  type CYLSearchPageLoadBar,
} from '../CYLSearchWebSupport';

const newBar = (): CYLSearchPageLoadBar => ({
  text: '',
  isLoading: false,
  canGoBack: true,
  canGoForward: true,
  isActive: false,
});

describe('CYLSearchPageLoadCoordinator', () => {
  it('shows the address and the loading state in the field', () => {
    const bar = newBar();
    const coordinator = new CYLSearchPageLoadCoordinator(bar);
    coordinator.pageStarted('https://a.com/');
    expect(bar.text).toBe('https://a.com/');
    expect(bar.isLoading).toBe(true);
    coordinator.pageFinished('https://a.com/');
    expect(bar.isLoading).toBe(false);
  });

  it('keeps the text while the person edits and shows an address once', () => {
    const bar = newBar();
    const coordinator = new CYLSearchPageLoadCoordinator(bar);
    bar.isActive = true;
    coordinator.pageStarted('https://a.com/');
    expect(bar.text).toBe('');
    bar.isActive = false;
    coordinator.addressChanged('https://a.com/');
    expect(bar.text).toBe('https://a.com/');
    bar.text = 'typed';
    coordinator.progressChanged(0.5);
    expect(bar.text).toBe('typed');
  });

  it('sets the history buttons and ignores them without a field', () => {
    const bar = newBar();
    const coordinator = new CYLSearchPageLoadCoordinator(bar);
    coordinator.historyChanged(false, true);
    expect([bar.canGoBack, bar.canGoForward]).toEqual([false, true]);
    coordinator.searchBarView = null;
    expect(() => coordinator.historyChanged(true, true)).not.toThrow();
  });

  it('fails, retries and calls the retry handler', () => {
    let retried = 0;
    const coordinator = new CYLSearchPageLoadCoordinator(newBar());
    coordinator.retryHandler = () => retried++;
    coordinator.pageFailed('https://a.com/', 'offline');
    expect(coordinator.state.showsFailure).toBe(true);
    coordinator.retry();
    expect(coordinator.state.phase).toBe(CYLSearchPageLoadPhase.Loading);
    expect(retried).toBe(1);
  });

  it('refreshes only with a handler and ends the pull with the page', () => {
    const coordinator = new CYLSearchPageLoadCoordinator();
    coordinator.beginRefreshing();
    expect(coordinator.state.isRefreshing).toBe(false);
    let pulled = 0;
    coordinator.refreshHandler = () => pulled++;
    coordinator.beginRefreshing();
    expect(pulled).toBe(1);
    expect(coordinator.state.isRefreshing).toBe(true);
    coordinator.pageFinished(null);
    expect(coordinator.state.isRefreshing).toBe(false);
  });

  it('leaves the page and keeps the text', () => {
    const bar = newBar();
    const coordinator = new CYLSearchPageLoadCoordinator(bar);
    coordinator.pageStarted('https://a.com/');
    coordinator.pageLeft();
    expect(bar.isLoading).toBe(false);
    expect(bar.text).toBe('https://a.com/');
    expect(coordinator.state.phase).toBe(CYLSearchPageLoadPhase.Idle);
  });

  it('reports every event and runs one refresh at a time', () => {
    let changes = 0;
    let pulled = 0;
    const coordinator = new CYLSearchPageLoadCoordinator(
      newBar(),
      () => changes++
    );
    const before = changes;
    coordinator.addressChanged('https://a.com/');
    coordinator.historyChanged(false, false);
    expect(changes).toBe(before + 2);
    coordinator.refreshHandler = () => pulled++;
    coordinator.beginRefreshing();
    coordinator.beginRefreshing();
    expect(pulled).toBe(1);
  });
});
