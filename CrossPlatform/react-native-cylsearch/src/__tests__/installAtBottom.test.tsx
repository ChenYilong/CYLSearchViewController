// The page `installAtBottom` returns, under a real renderer: re-renders and effect clean-up are React's own; `react-native`
// is a mock (its views as names, a keyboard the test drives).
import { describe, expect, it, jest } from '@jest/globals';
import { act, createElement } from 'react';
import { create, type ReactTestRenderer } from 'react-test-renderer';

type Listener = (event: { endCoordinates: { screenY: number } }) => void;

const mockListeners = new Map<string, Listener>();

jest.mock('react-native', () => ({
  View: 'View',
  codegenNativeComponent: (name: string) => name,
  Platform: { OS: 'android' },
  LayoutAnimation: { create: () => ({}), configureNext: () => {} },
  useColorScheme: () => 'light',
  useWindowDimensions: () => ({ fontScale: 1 }),
  StyleSheet: {
    flatten: (style: unknown) =>
      Array.isArray(style) ? Object.assign({}, ...style) : style,
  },
  Keyboard: {
    addListener: (name: string, listener: Listener) => {
      mockListeners.set(name, listener);
      return { remove: () => mockListeners.delete(name) };
    },
  },
}));

import { CYLSearchBottomBarHost } from '../CYLSearchBottomBarHost';

describe('the BottomSearchBar page under a renderer', () => {
  it('follows the keyboard and stops listening when it leaves', () => {
    let tree!: ReactTestRenderer;
    act(() => {
      tree = create(
        <CYLSearchBottomBarHost
          bar={createElement('Bar')}
          scrollView={createElement('List') as never}
          bottomInset={80}
          restingGap={21}
        />,
        {
          // The page the host measures: 800 high from the window's top.
          createNodeMock: () => ({
            measureInWindow: (
              done: (x: number, y: number, w: number, h: number) => void
            ) => done(0, 0, 400, 800),
          }),
        }
      );
    });
    // The bar's own view is the last one the page draws.
    const bottom = () =>
      [tree.root.findAll((node) => (node.type as unknown) === 'View')]
        .flat()
        .at(-1)!.props.style[1].bottom;
    expect(bottom()).toBe(101);
    act(() => {
      mockListeners.get('keyboardDidShow')!({
        endCoordinates: { screenY: 500 },
      });
    });
    expect(bottom()).toBe(308);
    act(() => {
      mockListeners.get('keyboardDidHide')!({
        endCoordinates: { screenY: 0 },
      });
    });
    expect(bottom()).toBe(101);
    act(() => tree.unmount());
    expect(mockListeners.size).toBe(0);
  });
});
