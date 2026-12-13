import { describe, expect, it, jest } from '@jest/globals';

jest.mock('react-native', () => require('../testSupport/rnMocks').reactNative);
jest.mock('react', () => require('../testSupport/rnMocks').react());
jest.mock('../CylsearchBarViewNativeComponent', () =>
  require('../testSupport/rnMocks').nativeComponent('CylsearchBarView')
);
jest.mock('../CylsearchViewNativeComponent', () =>
  require('../testSupport/rnMocks').nativeComponent('CylsearchView')
);
jest.mock('../CylsearchListViewNativeComponent', () =>
  require('../testSupport/rnMocks').nativeComponent('CylsearchListView')
);
jest.mock('../CylsearchTagListViewNativeComponent', () =>
  require('../testSupport/rnMocks').nativeComponent('CylsearchTagListView')
);
jest.mock('../CylsearchPlaceholderViewNativeComponent', () =>
  require('../testSupport/rnMocks').nativeComponent('CylsearchPlaceholderView')
);

import {
  CYLSearchBarView,
  CYLSearchView,
  type SearchBarProps,
  type SearchViewProps,
} from '../index';
import {
  CYL_SEARCH_BAR_OPTION_KEYS,
  CYL_SEARCH_VIEW_SETTING_KEYS,
  cylSearchViewSettingsJSON,
  cylSearchViewSplit,
} from '../CYLSearchProps';

type Element = { type: string; props: Record<string, unknown> };

function barProps(props: SearchBarProps = {}): Record<string, unknown> {
  return (CYLSearchBarView(props) as unknown as Element).props;
}

// The native search page is the first child of the component's wrapping view.
function pageProps(props: SearchViewProps = {}): Record<string, unknown> {
  const wrapper = CYLSearchView(props) as unknown as Element;
  return (wrapper.props.children as Element[])[0]!.props;
}

function pageSettings(props: SearchViewProps = {}): Record<string, unknown> {
  const json = pageProps(props).settingsJSON as string;
  return json === '' ? {} : (JSON.parse(json) as Record<string, unknown>);
}

describe('the URL field of CYLSearchBarView', () => {
  it('is off by default: no preset, no select all, not loading, not an address', () => {
    const props = barProps();
    expect(props.urlFieldInput).toBe(false);
    expect(props.selectsAllOnFocus).toBe(false);
    expect(props.isLoading).toBe(false);
    expect(props.isURLField).toBe(false);
    expect(props.onStopButtonClicked).toBeUndefined();
  });

  it('sends the preset, which turns select all and the address field on', () => {
    const props = barProps({ urlFieldInput: true });
    expect(props.urlFieldInput).toBe(true);
    expect(props.selectsAllOnFocus).toBe(true);
    expect(props.isURLField).toBe(true);
    // The preset does not load anything.
    expect(props.isLoading).toBe(false);
  });

  it('lets an explicit false after the preset win, each value on its own', () => {
    const typed = barProps({ urlFieldInput: true, isURLField: false });
    expect(typed.urlFieldInput).toBe(true);
    expect(typed.isURLField).toBe(false);
    expect(typed.selectsAllOnFocus).toBe(true);
    const caret = barProps({ urlFieldInput: true, selectsAllOnFocus: false });
    expect(caret.selectsAllOnFocus).toBe(false);
    expect(caret.isURLField).toBe(true);
  });

  it('sends select all and the address field without the preset', () => {
    const selects = barProps({ selectsAllOnFocus: true });
    expect(selects.selectsAllOnFocus).toBe(true);
    expect(selects.urlFieldInput).toBe(false);
    expect(selects.isURLField).toBe(false);
    const address = barProps({ isURLField: true });
    expect(address.isURLField).toBe(true);
    expect(address.urlFieldInput).toBe(false);
    expect(address.selectsAllOnFocus).toBe(false);
  });

  it('sends the loading state as a native prop', () => {
    expect(barProps({ isLoading: true }).isLoading).toBe(true);
    expect(barProps({ isLoading: false }).isLoading).toBe(false);
  });

  it('keeps the four values out of the options, which are applied after them', () => {
    const props = barProps({
      urlFieldInput: true,
      selectsAllOnFocus: true,
      isURLField: true,
      isLoading: true,
    });
    expect(props.optionsJSON).toBe('');
    for (const name of [
      'urlFieldInput',
      'selectsAllOnFocus',
      'isURLField',
      'isLoading',
    ]) {
      expect(CYL_SEARCH_BAR_OPTION_KEYS).not.toContain(name);
    }
    // An option of the preset's settings still goes with the options, so it wins over the preset.
    const withOption = barProps({ urlFieldInput: true, keyboardType: 'text' });
    expect(JSON.parse(withOption.optionsJSON as string)).toEqual({
      keyboardType: 'text',
    });
  });

  it('passes the stop callback through, apart from the submit', () => {
    const onStopButtonClicked = jest.fn<() => void>();
    const onSubmit = jest.fn<() => void>();
    const props = barProps({ isLoading: true, onStopButtonClicked, onSubmit });
    expect(props.onStopButtonClicked).toBe(onStopButtonClicked);
    (props.onStopButtonClicked as () => void)();
    expect(onStopButtonClicked).toHaveBeenCalledTimes(1);
    expect(onSubmit).not.toHaveBeenCalled();
  });
});

describe('the address page settings of CYLSearchView', () => {
  const names = [
    'showsHistoryAndSuggestionsLaunchView',
    'suggestionsSectionTitle',
    'showsLaunchViewUntilTextChanges',
    'urlFieldInput',
    'selectsAllOnFocus',
    'isURLField',
  ] as const;

  it('are settings of the page', () => {
    for (const name of names) {
      expect(CYL_SEARCH_VIEW_SETTING_KEYS).toContain(name);
    }
  });

  it('send nothing by default, so the native core keeps its own values', () => {
    expect(pageProps().settingsJSON).toBe('');
    const sent = pageSettings({ dividerColor: '#000000' });
    for (const name of names) {
      expect(sent).not.toHaveProperty(name);
    }
  });

  it('send the launch view with two sections, its title and the held launch view', () => {
    expect(
      pageSettings({
        showsHistoryAndSuggestionsLaunchView: true,
        suggestionsSectionTitle: 'Popular',
        showsLaunchViewUntilTextChanges: true,
      })
    ).toEqual({
      showsHistoryAndSuggestionsLaunchView: true,
      suggestionsSectionTitle: 'Popular',
      showsLaunchViewUntilTextChanges: true,
    });
  });

  it('send an explicit false, which is not the same as leaving a setting out', () => {
    expect(
      pageSettings({
        showsHistoryAndSuggestionsLaunchView: false,
        showsLaunchViewUntilTextChanges: false,
      })
    ).toEqual({
      showsHistoryAndSuggestionsLaunchView: false,
      showsLaunchViewUntilTextChanges: false,
    });
  });

  it('send the URL field preset of the bar alone, the native bar then decides the two values', () => {
    expect(pageSettings({ urlFieldInput: true })).toEqual({
      urlFieldInput: true,
    });
  });

  it('send select all and the address field beside the preset, so false wins over it', () => {
    expect(
      pageSettings({
        urlFieldInput: true,
        selectsAllOnFocus: false,
        isURLField: false,
      })
    ).toEqual({
      urlFieldInput: true,
      selectsAllOnFocus: false,
      isURLField: false,
    });
    expect(pageSettings({ selectsAllOnFocus: true, isURLField: true })).toEqual(
      { selectsAllOnFocus: true, isURLField: true }
    );
  });

  it('are taken out of the native props', () => {
    const { settings, rest } = cylSearchViewSplit({
      urlFieldInput: true,
      suggestionsSectionTitle: 'Popular',
      placeholder: 'Address',
    } as {
      urlFieldInput?: boolean;
      suggestionsSectionTitle?: string;
      placeholder?: string;
    });
    expect(settings).toEqual({
      urlFieldInput: true,
      suggestionsSectionTitle: 'Popular',
    });
    expect(rest).toEqual({ placeholder: 'Address' });
    const props = pageProps({ urlFieldInput: true, placeholder: 'Address' });
    expect(props.placeholder).toBe('Address');
    expect(props).not.toHaveProperty('urlFieldInput');
    expect(
      cylSearchViewSettingsJSON({ isURLField: true }, 'q', ['a'], ['b'])
    ).toBe('{"isURLField":true}');
  });
});
