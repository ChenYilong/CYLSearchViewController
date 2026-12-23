import { afterEach, describe, expect, it, jest } from '@jest/globals';
import {
  cylSearchBarAnswerSubmit,
  cylSearchButtonLookJSON,
} from '../CYLSearchProps';

jest.mock('../CylsearchBarViewNativeComponent', () => 'CylsearchBarView');
jest.mock('../CylsearchViewNativeComponent', () => 'CylsearchView');
jest.mock('../CylsearchListViewNativeComponent', () => ({
  __esModule: true,
  default: 'CylsearchListView',
  Commands: { setActive: jest.fn(), clearHistory: jest.fn() },
}));
jest.mock(
  '../CylsearchTagListViewNativeComponent',
  () => 'CylsearchTagListView'
);

import {
  cylAccessoriesJSON,
  cylAccessoryJSON,
  cylBarForwards,
  cylFontJSON,
  cylListForwards,
  cylAppearanceJSON,
  cylInsetsArray,
  cylResultsForQuery,
  cylSplitMatch,
  cylTagSubtitles,
  CYL_TAG_TITLE_SINGLE_LINE,
  CYL_TAG_TITLE_UNLIMITED,
  cylSearchBarItemsJSON,
  cylSearchBarSelectedItem,
  cylSearchViewShowsResults,
  cylSearchViewSuggestionStyle,
  type CYLSearchBarItem,
} from '../CYLSearchProps';
import * as CYLSearch from '../index';

describe('CYLSearchBarView items', () => {
  it('sends the items without their handlers', () => {
    const items: CYLSearchBarItem[] = [
      {
        style: 'icon',
        image: 'camera',
        title: 'Search by image',
        onPress: () => {},
      },
      { style: 'divider' },
      { style: 'text', title: 'Search', isSelectable: true, badgeValue: '' },
    ];
    expect(JSON.parse(cylSearchBarItemsJSON(items))).toEqual([
      { style: 'icon', image: 'camera', title: 'Search by image' },
      { style: 'divider' },
      { style: 'text', title: 'Search', isSelectable: true, badgeValue: '' },
    ]);
  });

  it('sends the animation options of an item', () => {
    const items: CYLSearchBarItem[] = [
      {
        style: 'icon',
        animationURL: 'camera.json#loop',
        animationLoops: true,
        animationSpeed: 2,
        onPress: () => {},
      },
    ];
    expect(JSON.parse(cylSearchBarItemsJSON(items))).toEqual([
      {
        style: 'icon',
        animationURL: 'camera.json#loop',
        animationLoops: true,
        animationSpeed: 2,
      },
    ]);
  });

  it('calls the tapped item with its selected state', () => {
    const onPress = jest.fn();
    const items: CYLSearchBarItem[] = [
      { style: 'divider' },
      { style: 'icon', image: 'mic', onPress },
    ];
    expect(cylSearchBarSelectedItem(items, 1, true)).toBe(items[1]);
    expect(onPress).toHaveBeenCalledWith(true);
    expect(cylSearchBarSelectedItem(items, 5, false)).toBeUndefined();
  });
});

describe('CYLSearchView results', () => {
  it('lists results only when they are given, unless showsResults says otherwise', () => {
    expect(cylSearchViewShowsResults(undefined, undefined)).toBe(false);
    expect(cylSearchViewShowsResults(undefined, [])).toBe(true);
    expect(cylSearchViewShowsResults(false, ['Swift'])).toBe(false);
    expect(cylSearchViewShowsResults(true, undefined)).toBe(true);
  });
});

describe('CYLSearchView suggestion style', () => {
  it('shows tags unless the app asks for the list', () => {
    expect(cylSearchViewSuggestionStyle(undefined)).toBe('tags');
    expect(cylSearchViewSuggestionStyle('tags')).toBe('tags');
    expect(cylSearchViewSuggestionStyle('list')).toBe('list');
  });
});

describe('QMUI search bar options', () => {
  it('sends margins as [top, left, bottom, right], none as an empty list', () => {
    expect(cylInsetsArray({ left: 32, right: 32 })).toEqual([0, 32, 0, 32]);
    expect(cylInsetsArray({ left: -16 })).toEqual([0, -16, 0, 0]);
    expect(cylInsetsArray(undefined)).toEqual([]);
  });

  it('sends an accessory as a 30 point square unless it says otherwise', () => {
    expect(
      JSON.parse(
        cylAccessoryJSON({
          kind: 'square',
          color: '#FF3B30',
          label: 'Accessory',
        })
      )
    ).toEqual({
      kind: 'square',
      size: 30,
      color: '#FF3B30',
      label: 'Accessory',
    });
    expect(
      JSON.parse(cylAccessoryJSON({ kind: 'square', size: 40 })).size
    ).toBe(40);
    expect(cylAccessoryJSON(undefined)).toBe('');
  });

  it('sends the appearance values that are set', () => {
    expect(
      JSON.parse(
        cylAppearanceJSON({ tintColor: '#0068F8', fieldCornerRadius: -1 })
      )
    ).toEqual({ tintColor: '#0068F8', fieldCornerRadius: -1 });
    expect(cylAppearanceJSON(undefined)).toBe('');
  });
});

describe('merged names', () => {
  it('lets the iOS names win over the first QMUI port names', () => {
    expect(
      cylListForwards({
        noResultsText: 'None',
        emptyViewText: 'Old',
        dimmingColor: '#000000',
        launchSuggestions: ['a'],
        historyPolicy: 'userDefaults',
        historyName: 'old',
        suggestionCacheName: 'new',
      })
    ).toEqual({
      noResultsText: 'None',
      scrimColor: '#000000',
      suggestions: ['a'],
      suggestionCachePolicy: 'userDefaults',
      suggestionCacheName: 'new',
    });
  });

  it('answers the presentation events under both spellings, the core names first', () => {
    const willShow = jest.fn();
    const willPresent = jest.fn();
    const didClose = jest.fn();
    const forwards = cylListForwards({
      onWillShow: willShow,
      onWillPresent: willPresent,
      onDidClose: didClose,
    });
    expect(forwards.onWillPresent).toBe(willPresent);
    expect(forwards.onDidDismiss).toBe(didClose);
    expect(forwards.onDidPresent).toBeUndefined();
    expect(cylListForwards({ onWillShow: willShow }).onWillPresent).toBe(
      willShow
    );
  });

  it('forwards the first port accessory names to the iOS ones', () => {
    const forwards = cylBarForwards({
      leadingAccessory: { kind: 'square' },
      trailingAccessory: { kind: 'square', size: 20 },
      showsLeadingAccessory: true,
      showsTrailingAccessory: false,
      appearance: { tintColor: '#0068F8' },
    });
    expect(JSON.parse(forwards.leadingViewJSON).size).toBe(30);
    expect(JSON.parse(forwards.trailingAccessoryViewsJSON)).toEqual([
      { kind: 'square', size: 20 },
    ]);
    expect(forwards.showsLeadingView).toBe(true);
    expect(forwards.showsTrailingAccessoryViews).toBe(false);
    expect(JSON.parse(forwards.appearanceStyleJSON)).toEqual({
      tintColor: '#0068F8',
    });
    expect(forwards.cancelButtonFontJSON).toBe('');
  });

  it('sends the cancel button font and the views after the text', () => {
    expect(JSON.parse(cylFontJSON({ size: 17, weight: 'semibold' }))).toEqual({
      size: 17,
      weight: 'semibold',
    });
    expect(cylFontJSON(undefined)).toBe('');
    expect(cylAccessoriesJSON([])).toBe('');
    expect(cylAccessoriesJSON(undefined)).toBe('');
    expect(
      JSON.parse(
        cylAccessoriesJSON([{ kind: 'square' }, { kind: 'square', size: 10 }])
      )
    ).toEqual([
      { kind: 'square', size: 30 },
      { kind: 'square', size: 10 },
    ]);
  });
});

describe('search results of the list', () => {
  it('splits a result around the first match, case and diacritic insensitive', () => {
    expect(cylSplitMatch('Healthy', 'Health')).toEqual({
      before: '',
      match: 'Health',
      after: 'y',
    });
    expect(cylSplitMatch('Helps', 'hel')).toEqual({
      before: '',
      match: 'Hel',
      after: 'ps',
    });
    expect(cylSplitMatch('Liver', 'h')).toEqual({
      before: 'Liver',
      match: '',
      after: '',
    });
    expect(cylSplitMatch('Liver', '')).toEqual({
      before: 'Liver',
      match: '',
      after: '',
    });
  });

  it('keeps the text as written when an accent is typed or not', () => {
    expect(cylSplitMatch('Café au lait', 'cafe')).toEqual({
      before: '',
      match: 'Café',
      after: ' au lait',
    });
    expect(cylSplitMatch('Cafe au lait', 'CAFÉ')).toEqual({
      before: '',
      match: 'Cafe',
      after: ' au lait',
    });
    expect(cylSplitMatch('Crème brûlée', 'brule')).toEqual({
      before: 'Crème ',
      match: 'brûlé',
      after: 'e',
    });
  });

  it('shows only the results that belong to the text', () => {
    expect(cylResultsForQuery('He', 'He', ['Helps'])).toEqual(['Helps']);
    expect(cylResultsForQuery('Hea', 'He', ['Helps'])).toEqual([]);
  });
});

describe('exports', () => {
  it('has one component per core class plus the list, the tag list and the placeholder', () => {
    const components = Object.keys(CYLSearch).filter((name) =>
      /^CYL[A-Z][a-z]+(?:[A-Z][a-z]+)*View$/.test(name)
    );
    expect(components.sort()).toEqual([
      'CYLPlaceholderView',
      'CYLSearchBarView',
      'CYLSearchListView',
      'CYLSearchView',
      'CYLTagListView',
    ]);
  });
});

describe('tag list subtitles and title wrapping', () => {
  it('pads and trims the subtitles to one entry per tag', () => {
    expect(cylTagSubtitles(3, ['a', undefined])).toEqual(['a', '', '']);
    expect(cylTagSubtitles(1, ['a', 'b'])).toEqual(['a']);
    expect(cylTagSubtitles(2)).toEqual(['', '']);
    expect(cylTagSubtitles(-1, ['a'])).toEqual([]);
  });

  it('names the title line limits', () => {
    expect(CYL_TAG_TITLE_SINGLE_LINE).toBe(1);
    expect(CYL_TAG_TITLE_UNLIMITED).toBe(0);
  });
});

describe('default search button props', () => {
  it('the search bar takes showsSearchButton, searchButtonStyle, searchButtonTitle and searchButtonHandler', () => {
    const texts: string[] = [];
    const props: CYLSearch.SearchBarProps = {
      showsSearchButton: false,
      searchButtonStyle: 'icon',
      searchButtonTitle: 'Go',
      searchButtonImage: 'go_icon',
      searchButtonHandler: (text) => texts.push(text),
    };
    expect(props.searchButtonImage).toBe('go_icon');
    props.searchButtonHandler?.('shoes');
    expect(texts).toEqual(['shoes']);
    expect(props.searchButtonStyle).toBe('icon');
  });
});

describe('optional settings of the search bar', () => {
  it('sends nothing while none is set, so the native core keeps its own values', () => {
    const { optionsJSON, rest } = CYLSearch.cylSearchBarOptions({
      placeholder: 'Song',
      keyboardType: undefined,
    });
    expect(optionsJSON).toBe('');
    expect(rest).toEqual({ placeholder: 'Song' });
  });

  it('sends every setting under its iOS name and takes it out of the other props', () => {
    const settings = {
      isEditable: false,
      cursorColor: '#336699',
      fieldBorderColor: '#336699',
      fieldHeight: 2,
      contentInsets: { top: 1, left: 2, bottom: 3, right: 4 },
      fieldBorderWidth: 2,
      searchIconTintColor: '#336699',
      itemTintColor: '#336699',
      fieldBackgroundImage: 'assets/fieldBackgroundImage.png',
      cancelButtonEndsEditing: true,
      clearsTextOnCancel: true,
      clearsTextOnEndEditing: true,
      navigationIcon: 'arrow',
      navigationImage: 'assets/navigationImage.png',
      navigationAccessibilityLabel: 'assets/navigationAccessibilityLabel.png',
      navigationBackgroundColor: '#336699',
      navigationShadowOpacity: 2,
      showsVoiceButton: true,
      voiceImage: 'assets/voiceImage.png',
      showsSubmitButton: true,
      submitImage: 'assets/submitImage.png',
      clearImage: 'assets/clearImage.png',
      keyboardType: 'decimal',
      returnKeyType: 'go',
      autocapitalizationType: 'characters',
      autocorrectionType: 'no',
      isSecureTextEntry: true,
      maximumTextLength: 4,
      isIconified: true,
      iconifiedByDefault: true,
      expansionAnimation: 'circularReveal',
      iconPosition: 'center',
      animationDuration: 0.25,
      searchIndicatorColor: '#336699',
      unselectedSearchAlpha: 2,
      searchFieldWidth: 2,
      newSearchImage: 'assets/newSearchImage.png',
      removeSearchImage: 'assets/removeSearchImage.png',
      dismissesKeyboardOnOutsideTouch: true,
      showsCancelButtonWhenEditing: true,
      alwaysEnablesCancelButton: false,
      scopeButtonTitles: ['All', 'Songs'],
      leadingViewMargins: { top: 5, left: 6 },
      trailingAccessoryViewsMargins: { right: 7 },
    };
    const { optionsJSON, rest } = CYLSearch.cylSearchBarOptions({
      placeholder: 'Song',
      ...settings,
    });
    expect(JSON.parse(optionsJSON)).toEqual({
      ...settings,
      contentInsets: [1, 2, 3, 4],
      leadingViewMargins: [5, 6, 0, 0],
      trailingAccessoryViewsMargins: [0, 0, 0, 7],
    });
    expect(Object.keys(JSON.parse(optionsJSON)).sort()).toEqual(
      [...CYLSearch.CYL_SEARCH_BAR_OPTION_KEYS].sort()
    );
    expect(rest).toEqual({ placeholder: 'Song' });
  });
});

describe('a setting that is a native prop', () => {
  it('minimumTextLength stays on the native view, where both bridges read it', () => {
    const { optionsJSON, rest } = CYLSearch.cylSearchBarOptions({
      minimumTextLength: 4,
    });
    expect(rest).toEqual({ minimumTextLength: 4 });
    expect(optionsJSON ?? '').not.toContain('minimumTextLength');
  });
});

describe('the Android-only commands of a search bar', () => {
  it('sends each command with its values', () => {
    const native = { tag: 'bar' };
    const sent = {
      setActive: jest.fn(),
      restartItemAnimation: jest.fn(),
      goBack: jest.fn(),
      setText: jest.fn(),
      submit: jest.fn(),
      performFirstLevelTap: jest.fn(),
      hideBackButton: jest.fn(),
      hideKeyboard: jest.fn(),
      setIconified: jest.fn(),
      beginNewSearch: jest.fn(),
      completeSearch: jest.fn(),
      selectSearch: jest.fn(),
      requestState: jest.fn(),
    };
    const handle = CYLSearch.cylSearchBarHandle(() => native, sent);
    handle.setText('a');
    handle.submit();
    handle.performFirstLevelTap();
    handle.hideBackButton(false);
    handle.hideKeyboard();
    handle.setIconified(true);
    handle.beginNewSearch();
    handle.completeSearch();
    handle.selectSearch(2);
    expect(sent.setText).toHaveBeenCalledWith(native, 'a', false);
    expect(sent.submit).toHaveBeenCalledWith(native);
    expect(sent.performFirstLevelTap).toHaveBeenCalledWith(native);
    expect(sent.hideBackButton).toHaveBeenCalledWith(native, false);
    expect(sent.hideKeyboard).toHaveBeenCalledWith(native);
    expect(sent.setIconified).toHaveBeenCalledWith(native, true, true);
    expect(sent.beginNewSearch).toHaveBeenCalledWith(native);
    expect(sent.completeSearch).toHaveBeenCalledWith(native);
    expect(sent.selectSearch).toHaveBeenCalledWith(native, 2);
  });

  it('sends only setText where the native bar lacks the others, and answers no state', async () => {
    const sent = {
      setActive: jest.fn(),
      restartItemAnimation: jest.fn(),
      goBack: jest.fn(),
      setText: jest.fn(),
      submit: jest.fn(),
      performFirstLevelTap: jest.fn(),
      hideBackButton: jest.fn(),
      hideKeyboard: jest.fn(),
      setIconified: jest.fn(),
      beginNewSearch: jest.fn(),
      completeSearch: jest.fn(),
      selectSearch: jest.fn(),
      requestState: jest.fn(),
    };
    const handle = CYLSearch.cylSearchBarHandle(() => ({}), sent, {
      supported: false,
    });
    handle.hideKeyboard();
    handle.submit();
    await expect(handle.getState()).resolves.toBeNull();
    handle.setText('a');
    expect(sent.setText).toHaveBeenCalledWith(expect.anything(), 'a', false);
    expect(sent.hideKeyboard).not.toHaveBeenCalled();
    expect(sent.submit).not.toHaveBeenCalled();
    expect(sent.requestState).not.toHaveBeenCalled();
  });

  it('matches each state answer to its question and closes the open ones', async () => {
    const requests = CYLSearch.cylSearchBarStateRequests();
    const ids: number[] = [];
    const first = requests.ask((id) => ids.push(id));
    const second = requests.ask((id) => ids.push(id));
    const state = {
      selectedIndex: 1,
      selectedSearchIndex: -1,
      isEditingNewSearch: false,
      isBackButtonShown: true,
      backButtonProgress: 1,
      isEmbeddedInNavigationBar: false,
    };
    requests.answer(ids[1]!, state);
    requests.close();
    await expect(second).resolves.toEqual(state);
    await expect(first).resolves.toBeNull();
  });
});

describe('the default appearance and the search button', () => {
  afterEach(() => CYLSearch.setCylDefaultSearchBarAppearance({}));

  it('puts the own style over the default only for a bar that uses it', () => {
    CYLSearch.setCylDefaultSearchBarAppearance({
      cancelTitle: 'Close',
      tintColor: '#112233',
    });
    const defaults = CYLSearch.cylDefaultSearchBarAppearance();
    CYLSearch.setCylDefaultSearchBarAppearance({ cancelTitle: 'Later' });
    const own = { tintColor: '#445566' };
    expect(CYLSearch.cylSearchBarAppearance(true, defaults, own)).toEqual({
      cancelTitle: 'Close',
      tintColor: '#445566',
    });
    expect(CYLSearch.cylSearchBarAppearance(false, defaults, own)).toBe(own);
  });

  it('sends the search button look as the core item map reads it', () => {
    expect(cylSearchButtonLookJSON(undefined)).toBe('');
    expect(
      JSON.parse(
        cylSearchButtonLookJSON({
          badgeValue: '2',
          contentInsets: { top: 1, left: 2, bottom: 3, right: 4 },
        })
      )
    ).toEqual({ style: 'icon', badgeValue: '2', contentInsets: [2, 1, 4, 3] });
  });

  it('approves a held submit unless the host says no', async () => {
    const approve = jest.fn();
    await cylSearchBarAnswerSubmit(undefined, 'a', approve);
    await cylSearchBarAnswerSubmit(async () => true, 'b', approve);
    await cylSearchBarAnswerSubmit(() => false, 'c', approve);
    await cylSearchBarAnswerSubmit(async () => false, 'd', approve);
    expect(approve.mock.calls).toEqual([['a'], ['b']]);
  });

  it('sends the new appearance values under their names', () => {
    const appearanceStyle = {
      font: { size: 15, weight: 'semibold' as const },
      fieldBorderColor: '#010203',
      barBackgroundColor: '#040506',
      barBorderColor: '#070809',
      hidesBarBackground: false,
      searchIconImage: 's.png',
      clearIconImage: 'c.png',
      textFieldBackgroundImage: 't.png',
      barBackgroundImage: 'b.png',
    };
    const sent = CYLSearch.cylBarForwards({ appearanceStyle });
    expect(JSON.parse(sent.appearanceStyleJSON)).toEqual(appearanceStyle);
  });

  it('sends the item text attributes and animated image as they are', () => {
    const item = {
      style: 'icon' as const,
      animatedImage: { images: ['camera', 'mic'], duration: 0.4 },
      titleTextAttributes: { normal: { color: '#010203', weight: 700 } },
      badgeTextAttributes: { selected: { fontSize: 9 } },
    };
    expect(JSON.parse(cylSearchBarItemsJSON([item]))[0]).toEqual(item);
  });

  it('tells whether the items hold a style', () => {
    const items = [{ style: 'divider' as const }];
    expect(CYLSearch.cylSearchBarHasItem(items, 'divider')).toBe(true);
    expect(CYLSearch.cylSearchBarHasItem(items, 'text')).toBe(false);
  });
});

describe('the look of a search bar item', () => {
  it('sends insets, sizes and offsets in the order the core reads, and leaves out what is not set', () => {
    const json = cylSearchBarItemsJSON([
      {
        style: 'icon',
        image: 'camera',
        tintColor: '#336699',
        imageSize: { width: 24, height: 18 },
        contentInsets: { top: 1, left: 2, bottom: 3, right: 4 },
        badgePositionAdjustment: { x: 1, y: -1 },
      },
    ]);
    expect(JSON.parse(json)).toEqual([
      {
        style: 'icon',
        image: 'camera',
        tintColor: '#336699',
        imageSize: [24, 18],
        contentInsets: [2, 1, 4, 3],
        badgePositionAdjustment: [1, -1],
      },
    ]);
  });
});

describe('CYLSearchBarHandle', () => {
  const commands = () => ({
    setActive: jest.fn(),
    restartItemAnimation: jest.fn(),
    goBack: jest.fn(),
    setText: jest.fn(),
    submit: jest.fn(),
    performFirstLevelTap: jest.fn(),
    hideBackButton: jest.fn(),
    hideKeyboard: jest.fn(),
    setIconified: jest.fn(),
    beginNewSearch: jest.fn(),
    completeSearch: jest.fn(),
    selectSearch: jest.fn(),
    requestState: jest.fn(),
  });

  it('goBack sends the goBack command to the native bar (hardware back plays the arrow animation)', () => {
    const native = { tag: 'bar' };
    const sent = commands();
    CYLSearch.cylSearchBarHandle(() => native, sent).goBack();
    expect(sent.goBack).toHaveBeenCalledWith(native);
  });

  it('sends nothing before the native bar exists', () => {
    const sent = commands();
    const handle = CYLSearch.cylSearchBarHandle(() => null, sent);
    handle.goBack();
    handle.setActive(true);
    handle.restartItemAnimation(0);
    expect(sent.goBack).not.toHaveBeenCalled();
    expect(sent.setActive).not.toHaveBeenCalled();
    expect(sent.restartItemAnimation).not.toHaveBeenCalled();
  });

  it('keeps setActive and restartItemAnimation', () => {
    const native = { tag: 'bar' };
    const sent = commands();
    const handle = CYLSearch.cylSearchBarHandle(() => native, sent);
    handle.setActive(true);
    handle.restartItemAnimation(2);
    expect(sent.setActive).toHaveBeenCalledWith(native, true);
    expect(sent.restartItemAnimation).toHaveBeenCalledWith(native, 2);
  });
});

describe('BottomSearchBar', () => {
  it('installAtBottom puts the bar, the list and the options on one page', () => {
    const bar = CYLSearch.CYLSearchBarView.bottomSearchBar({});
    const list = { type: 'List', key: null, props: {} } as never;
    const page = CYLSearch.CYLSearchBarView.installAtBottom(bar, list, {
      restingGap: 21,
    }) as unknown as { props: Record<string, unknown> };
    expect(page.props).toEqual({ bar, scrollView: list, restingGap: 21 });
  });
});
