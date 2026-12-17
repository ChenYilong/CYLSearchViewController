import { describe, expect, it, jest } from '@jest/globals';
import { cylSearchBarStateRequests } from '../CYLSearchProps';
import { cylSearchListEmptyView } from '../index';

jest.mock('react-native', () => ({
  Platform: { OS: 'android' },
  StyleSheet: { create: <T,>(styles: T): T => styles },
  codegenNativeComponent: (name: string) => name,
  codegenNativeCommands: () => ({}),
  TurboModuleRegistry: { get: () => null },
}));
jest.mock('../CylsearchViewNativeComponent', () => ({
  __esModule: true,
  default: 'CylsearchView',
  Commands: {},
}));
jest.mock('../CylsearchBarViewNativeComponent', () => ({
  __esModule: true,
  default: 'CylsearchBarView',
  Commands: {},
}));
jest.mock('../CylsearchListViewNativeComponent', () => ({
  __esModule: true,
  default: 'CylsearchListView',
  Commands: {},
}));
jest.mock('../CylsearchTagListViewNativeComponent', () => ({
  __esModule: true,
  default: 'CylsearchTagListView',
  Commands: {},
}));
jest.mock('../CylsearchPlaceholderViewNativeComponent', () => ({
  __esModule: true,
  default: 'CylsearchPlaceholderView',
}));

describe('the empty view of the search list', () => {
  const commands = () => ({
    showEmptyView: jest.fn(),
    hideEmptyView: jest.fn(),
    requestState: jest.fn(),
  });

  it('sends the values, keeps the button action and asks whether it shows', async () => {
    const sent = commands();
    const requests = cylSearchBarStateRequests<boolean>();
    const emptyViewAction = { current: undefined as (() => void) | undefined };
    const list = cylSearchListEmptyView({ current: 'list' }, sent, {
      requests,
      emptyViewAction,
    });
    const buttonAction = () => {};
    list.showEmptyView({ scenario: 'noContent', buttonAction });
    list.hideEmptyView();
    expect(sent.showEmptyView).toHaveBeenCalledWith(
      'list',
      '{"scenario":"noContent"}'
    );
    expect(sent.hideEmptyView).toHaveBeenCalledWith('list');
    expect(emptyViewAction.current).toBe(buttonAction);
    const shows = list.isEmptyViewShowing();
    expect(sent.requestState).toHaveBeenCalledWith('list', 1);
    requests.answer(1, true);
    expect(await shows).toBe(true);
  });

  it('sends nothing where it is not supported', async () => {
    const sent = commands();
    const list = cylSearchListEmptyView({ current: 'list' }, sent, {
      supported: false,
    });
    list.showEmptyView({ text: 't' });
    list.hideEmptyView();
    expect(await list.isEmptyViewShowing()).toBe(false);
    expect(sent.showEmptyView).not.toHaveBeenCalled();
    expect(sent.requestState).not.toHaveBeenCalled();
  });
});
