// UNVERIFIED (static): the cases of the Android CYLSearchPageLoadCoordinatorTest and the iOS
// CYLSearchPageLoadCoordinatorTests, on the props the coordinator hands out.
import { describe, expect, it, jest } from '@jest/globals';
import { CYLSearchPageLoadCoordinator } from '../CYLSearchPageLoadCoordinator';

const page = 'https://example.com/';

describe('CYLSearchPageLoadCoordinator', () => {
  it('drives the field and the progress together', () => {
    const coordinator = new CYLSearchPageLoadCoordinator();
    coordinator.pageStarted(page);
    expect(coordinator.searchBarView.text).toBe(page);
    expect(coordinator.searchBarView.isLoading).toBe(true);
    expect(coordinator.progressHUD.state.showsProgress).toBe(true);
    coordinator.pageFinished(page);
    expect(coordinator.searchBarView.isLoading).toBe(false);
  });

  it('keeps what the person types', () => {
    const coordinator = new CYLSearchPageLoadCoordinator();
    coordinator.pageStarted(page);
    coordinator.pageFinished(page);
    coordinator.searchBarView.onActiveChange({ nativeEvent: { active: true } });
    coordinator.addressChanged('https://example.com/redirected');
    expect(coordinator.searchBarView.text).toBe(page);
  });

  it('calls the retry handler once on both paths', () => {
    const coordinator = new CYLSearchPageLoadCoordinator();
    const retry = jest.fn();
    coordinator.retryHandler = retry;
    coordinator.pageFailed(page, 'offline');
    // What the error page component does: retryStarted(), then onRetry.
    coordinator.errorPage.state.retryStarted();
    coordinator.errorPage.onRetry();
    expect(retry).toHaveBeenCalledTimes(1);
    coordinator.pageFailed(page, 'offline');
    coordinator.retry();
    expect(retry).toHaveBeenCalledTimes(2);
    expect(coordinator.state.isLoading).toBe(true);
  });

  it('clears on leaving the page and keeps the text', () => {
    const coordinator = new CYLSearchPageLoadCoordinator();
    coordinator.pageStarted(page);
    coordinator.pageFailed(page, 'refused');
    coordinator.pageLeft();
    expect(coordinator.state.showsFailure).toBe(false);
    expect(coordinator.searchBarView.text).toBe(page);
  });

  it('enables back and forward from the history', () => {
    const coordinator = new CYLSearchPageLoadCoordinator();
    coordinator.historyChanged(true, false);
    expect(coordinator.searchBarView.canGoBack).toBe(true);
    expect(coordinator.searchBarView.canGoForward).toBe(false);
  });

  it('refreshes on a pull and ends with the load', () => {
    const changes = jest.fn();
    const coordinator = new CYLSearchPageLoadCoordinator({ onChange: changes });
    expect(coordinator.refreshControl).toBeUndefined();
    const pull = jest.fn();
    coordinator.refreshHandler = pull;
    coordinator.beginRefreshing();
    expect(pull).toHaveBeenCalledTimes(1);
    expect(coordinator.refreshControl?.refreshing).toBe(true);
    coordinator.pageStarted(page);
    expect(coordinator.state.showsProgress).toBe(false);
    coordinator.pageFinished(page);
    expect(coordinator.refreshControl?.refreshing).toBe(false);
    expect(changes).toHaveBeenCalled();
  });

  it('has the failure text ready when the phase changes', () => {
    const coordinator = new CYLSearchPageLoadCoordinator();
    let seen: string | null = null;
    coordinator.state.addChangeObserver((state) => {
      seen = state.failureDescription;
    });
    coordinator.pageFailed(page, 'offline');
    expect(seen).toBe('offline');
  });
});
