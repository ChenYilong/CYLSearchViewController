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
  CYLSearchBarCancelButtonStyles,
  CYLSearchBarView,
  CYLSearchView,
  type SearchBarProps,
  type SearchViewProps,
} from '../index';

type Element = { type: string; props: Record<string, unknown> };

function barProps(props: SearchBarProps = {}): Record<string, unknown> {
  return (CYLSearchBarView(props) as unknown as Element).props;
}

function findNative(node: unknown, type: string): Element | undefined {
  if (!node || typeof node !== 'object') return undefined;
  const el = node as { type?: unknown; props?: { children?: unknown } };
  if (el.type === type) return el as Element;
  const kids = el.props?.children;
  for (const kid of Array.isArray(kids) ? kids : [kids]) {
    const found = findNative(kid, type);
    if (found) return found;
  }
  return undefined;
}

function viewProps(props: SearchViewProps = {}): Record<string, unknown> {
  const found = findNative(CYLSearchView(props), 'CylsearchView');
  if (!found) throw new Error('no native CylsearchView');
  return found.props;
}

describe('cancelButtonStyle of CYLSearchBarView', () => {
  it('is text by default and exports both values', () => {
    expect(barProps().cancelButtonStyle).toBe('text');
    expect(CYLSearchBarCancelButtonStyles).toEqual({
      text: 'text',
      icon: 'icon',
    });
  });

  it('sends each value to the native bar', () => {
    expect(
      barProps({ cancelButtonStyle: CYLSearchBarCancelButtonStyles.icon })
        .cancelButtonStyle
    ).toBe('icon');
    expect(
      barProps({ cancelButtonStyle: CYLSearchBarCancelButtonStyles.text })
        .cancelButtonStyle
    ).toBe('text');
  });
});

describe('searchEngineURLTemplate of CYLSearchBarView', () => {
  it('defaults to the core template', () => {
    expect(barProps().searchEngineURLTemplate).toBe(
      'https://www.google.com/search?q={query}'
    );
  });

  it('sends a template of yours', () => {
    expect(
      barProps({ searchEngineURLTemplate: 'https://duckduckgo.com/?q={query}' })
        .searchEngineURLTemplate
    ).toBe('https://duckduckgo.com/?q={query}');
  });
});

describe('showsCopiedTextTag of CYLSearchView', () => {
  it('is false by default', () => {
    expect(viewProps().showsCopiedTextTag).toBe(false);
  });

  it('reaches the native view when on', () => {
    expect(viewProps({ showsCopiedTextTag: true }).showsCopiedTextTag).toBe(
      true
    );
  });
});
