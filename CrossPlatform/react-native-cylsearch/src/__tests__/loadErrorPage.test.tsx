import { describe, expect, it, jest } from '@jest/globals';

jest.mock('react-native', () => ({
  ...require('../testSupport/rnMocks').reactNative,
  Pressable: 'Pressable',
  Text: 'Text',
}));
// The component is called directly: its hooks run once, without a renderer.
jest.mock('react', () => ({
  ...require('../testSupport/rnMocks').react(),
  useReducer: () => [0, () => {}],
}));
jest.mock('../CylsearchPlaceholderViewNativeComponent', () =>
  require('../testSupport/rnMocks').nativeComponent('CylsearchPlaceholderView')
);

import { CYLSearchLoadErrorPage } from '../CYLSearchLoadProgress';
import {
  CYLSearchPageLoadPhase,
  CYLSearchPageLoadState,
} from '../CYLSearchWebSupport';

type Element = { type: string; props: Record<string, any> };

function find(node: any, type: string): Element | undefined {
  if (Array.isArray(node)) {
    return node.map((child) => find(child, type)).find(Boolean);
  }
  if (node == null || typeof node !== 'object') {
    return undefined;
  }
  return node.type === type ? node : find(node.props.children, type);
}

describe('CYLSearchLoadErrorPage', () => {
  it.each([
    [{}, 'The page could not be loaded.', 'Retry'],
    [{ message: 'Offline', retryTitle: 'Again' }, 'Offline', 'Again'],
  ])('shows its texts %j and retries', (own, message, retryTitle) => {
    const state = new CYLSearchPageLoadState();
    state.pageFailed('https://a.b/', 'offline');
    let retried = 0;
    jest
      .spyOn(Intl, 'DateTimeFormat')
      .mockReturnValue({ resolvedOptions: () => ({ locale: 'en-US' }) } as any);
    const page = CYLSearchLoadErrorPage({
      state,
      onRetry: () => retried++,
      ...own,
    });
    expect(find(page, 'CylsearchPlaceholderView')!.props.text).toBe(message);
    // The native view has no size of its own in the layout: without a height neither image nor message draws.
    expect(find(page, 'CylsearchPlaceholderView')!.props.style).toMatchObject({
      alignSelf: 'stretch',
      height: 200,
    });
    const button = find(page, 'Pressable')!;
    expect(button.props.accessibilityLabel).toBe(retryTitle);
    button.props.onPress();
    expect(retried).toBe(1);
    expect(state.phase).toBe(CYLSearchPageLoadPhase.Loading);
  });
});
