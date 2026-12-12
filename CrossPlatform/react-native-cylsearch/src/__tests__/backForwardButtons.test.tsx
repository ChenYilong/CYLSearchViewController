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
  CYLSearchBarBackForwardButtonStyles,
  CYLSearchBarView,
  type SearchBarProps,
} from '../index';

type Element = { type: string; props: Record<string, unknown> };

function barProps(props: SearchBarProps = {}): Record<string, unknown> {
  return (CYLSearchBarView(props) as unknown as Element).props;
}

describe('the back and forward buttons of CYLSearchBarView', () => {
  it('are hidden, enabled and flat by default', () => {
    const props = barProps();
    expect(props.showsBackForwardButtons).toBe(false);
    expect(props.canGoBack).toBe(true);
    expect(props.canGoForward).toBe(true);
    expect(props.backForwardButtonStyle).toBe('flat');
  });

  it('exports the two looks', () => {
    expect(CYLSearchBarBackForwardButtonStyles).toEqual({
      flat: 'flat',
      liquidGlass: 'liquidGlass',
    });
  });

  it('send the shown flag and both enabled states to the native bar', () => {
    const props = barProps({
      showsBackForwardButtons: true,
      canGoBack: false,
      canGoForward: false,
    });
    expect(props.showsBackForwardButtons).toBe(true);
    expect(props.canGoBack).toBe(false);
    expect(props.canGoForward).toBe(false);
    // One side enabled, the other not.
    const half = barProps({ showsBackForwardButtons: true, canGoBack: false });
    expect(half.canGoBack).toBe(false);
    expect(half.canGoForward).toBe(true);
  });

  it('switch between the Flat and the LiquidGlass look', () => {
    expect(
      barProps({
        backForwardButtonStyle: CYLSearchBarBackForwardButtonStyles.liquidGlass,
      }).backForwardButtonStyle
    ).toBe('liquidGlass');
    expect(
      barProps({
        backForwardButtonStyle: CYLSearchBarBackForwardButtonStyles.flat,
      }).backForwardButtonStyle
    ).toBe('flat');
  });

  it('pass the two click callbacks through, each on its own', () => {
    const onBackButtonClicked = jest.fn<() => void>();
    const onForwardButtonClicked = jest.fn<() => void>();
    const props = barProps({ onBackButtonClicked, onForwardButtonClicked });
    expect(props.onBackButtonClicked).toBe(onBackButtonClicked);
    expect(props.onForwardButtonClicked).toBe(onForwardButtonClicked);
    (props.onBackButtonClicked as () => void)();
    expect(onBackButtonClicked).toHaveBeenCalledTimes(1);
    expect(onForwardButtonClicked).not.toHaveBeenCalled();
    (props.onForwardButtonClicked as () => void)();
    expect(onForwardButtonClicked).toHaveBeenCalledTimes(1);
  });
});
