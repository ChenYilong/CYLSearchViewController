import { describe, expect, it, jest } from '@jest/globals';
import {
  CYL_SEARCH_VIEW_SETTING_KEYS,
  cylSearchViewSettingsJSON,
  cylSearchViewSplit,
  cylSearchBarStateRequests,
  type CYLSearchViewState,
} from '../CYLSearchProps';
import { cylSearchViewHandle } from '../index';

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

describe('the search page settings', () => {
  it('sends nothing when no setting is set', () => {
    expect(cylSearchViewSettingsJSON({}, '', ['a'], [])).toBe('');
  });

  it('leaves the refresh trigger mode to the native view', () => {
    expect(
      cylSearchViewSplit({ refreshTriggerMode: 'onEdge' } as never).rest
    ).toEqual({ refreshTriggerMode: 'onEdge' });
  });

  it('sends every plain value under its iOS name', () => {
    const settings = {
      resultsHeaderTextColor: '#000001',
      dividerColor: '#000002',
      suggestionImage: '',
      suggestionImageTintColor: '#000003',
      suggestionBackgroundColor: '#000004',
      suggestionTextColor: '#000005',
      suggestionLineBreakMode: 'truncatingTail' as const,
      suggestionCacheFooterTitle: 'Clear',
      showsEmptySuggestionsPlaceholder: false,
      emptySuggestionsScenario: 'noContent',
      animationDuration: 0.5,
      closesOnSubmit: true,
      backgroundColor: '#000006',
      showsSuggestionsLaunchView: true,
      alwaysShowsSearchResultsController: false,
      showsVoiceButton: true,
      showsHistoryAndSuggestionsLaunchView: true,
      suggestionsSectionTitle: 'Popular',
      showsLaunchViewUntilTextChanges: true,
      urlFieldInput: true,
      selectsAllOnFocus: false,
      isURLField: false,
    };
    expect(JSON.parse(cylSearchViewSettingsJSON(settings, '', [], []))).toEqual(
      settings
    );
  });

  it('answers the filter and the header for the query', () => {
    const sent = JSON.parse(
      cylSearchViewSettingsJSON(
        {
          suggestionFilter: (item, query) =>
            item.startsWith(query) || item === 'old',
          resultsHeaderTitleProvider: (query) => `About ${query}`,
        },
        'b',
        ['apple', 'banana'],
        ['old', 'banana']
      )
    );
    expect(sent).toEqual({
      suggestionFilter: true,
      suggestionMatches: ['old', 'banana'],
      resultsHeaderTitle: 'About b',
      resultsHeaderQuery: 'b',
    });
  });

  it('takes the settings out of the native props', () => {
    const { settings, rest } = cylSearchViewSplit({
      dividerColor: '#000000',
      placeholder: 'p',
    } as { dividerColor?: string; placeholder?: string });
    expect(settings).toEqual({ dividerColor: '#000000' });
    expect(rest).toEqual({ placeholder: 'p' });
    expect(CYL_SEARCH_VIEW_SETTING_KEYS).toHaveLength(26);
  });
});

describe('the search page handle', () => {
  const commands = () => ({
    setActive: jest.fn(),
    closeSearch: jest.fn(),
    showSuggestions: jest.fn(),
    dismissSuggestions: jest.fn(),
    addQuery: jest.fn(),
    removeQuery: jest.fn(),
    clearHistory: jest.fn(),
    showEmptyView: jest.fn(),
    hideEmptyView: jest.fn(),
    requestState: jest.fn(),
  });

  it('sends each command, keeps the button action and reads the state', async () => {
    const sent = commands();
    const requests = cylSearchBarStateRequests<CYLSearchViewState>();
    const emptyViewAction = { current: undefined as (() => void) | undefined };
    const handle = cylSearchViewHandle({ current: 'view' }, sent, {
      requests,
      emptyViewAction,
    });
    handle.setActive(false);
    handle.showSuggestions();
    handle.dismissSuggestions();
    handle.addQuery('a');
    handle.removeQuery('b');
    handle.clearHistory();
    expect(sent.addQuery).toHaveBeenCalledWith('view', 'a');
    expect(sent.removeQuery).toHaveBeenCalledWith('view', 'b');
    expect(sent.clearHistory).toHaveBeenCalledWith('view');
    const buttonAction = () => {};
    handle.showEmptyView({ text: 't', buttonTitle: 'b', buttonAction });
    handle.hideEmptyView();
    expect(sent.setActive).toHaveBeenCalledWith('view', false, true);
    expect(sent.showSuggestions).toHaveBeenCalledWith('view');
    expect(sent.dismissSuggestions).toHaveBeenCalledWith('view');
    expect(sent.showEmptyView).toHaveBeenCalledWith(
      'view',
      '{"text":"t","buttonTitle":"b"}'
    );
    expect(sent.hideEmptyView).toHaveBeenCalledWith('view');
    expect(emptyViewAction.current).toBe(buttonAction);

    const closed = handle.closeSearch(false);
    expect(sent.closeSearch).toHaveBeenCalledWith('view', false, 1);
    requests.answer(1, null);
    await closed;
    const state = handle.getState();
    expect(sent.requestState).toHaveBeenCalledWith('view', 2);
    requests.answer(2, { isActive: true } as CYLSearchViewState);
    expect(await state).toEqual({ isActive: true });
  });

  it('sends nothing and answers null where it is not supported', async () => {
    const sent = commands();
    const handle = cylSearchViewHandle({ current: 'view' }, sent, {
      supported: false,
    });
    handle.setActive(true);
    await handle.closeSearch();
    expect(await handle.getState()).toBeNull();
    expect(sent.setActive).not.toHaveBeenCalled();
    expect(sent.closeSearch).not.toHaveBeenCalled();
  });
});
