// Renders CYLSearchBottomBarHost: React's hooks are replaced by a small store, so the host can be called again after
// the keyboard changes, as a renderer would.
import { describe, expect, it, jest, beforeEach } from '@jest/globals';

type Listener = (event: { endCoordinates: { screenY: number } }) => void;

const mockHooks = {
  slots: [] as unknown[],
  cursor: 0,
  cleanups: [] as (() => void)[],
  mounted: false,
};
const mockListeners = new Map<string, Listener>();
const mockPlatform = { OS: 'android' };
const mockWindow = { fontScale: 1 };
const mockAnimations: unknown[][] = [];

jest.mock('react', () => ({
  ...jest.requireActual<object>('react'),
  useCallback: (callback: unknown) => callback,
  useRef: (value: unknown) => {
    const index = mockHooks.cursor++;
    mockHooks.slots[index] ??= { current: value };
    return mockHooks.slots[index];
  },
  useState: (initial: unknown) => {
    const index = mockHooks.cursor++;
    if (!(index in mockHooks.slots)) mockHooks.slots[index] = initial;
    return [
      mockHooks.slots[index],
      (next: unknown) => {
        mockHooks.slots[index] = next;
      },
    ];
  },
  useEffect: (effect: () => () => void) => {
    if (!mockHooks.mounted) mockHooks.cleanups.push(effect());
  },
}));

jest.mock('react-native', () => ({
  View: 'View',
  codegenNativeComponent: (name: string) => name,
  get Platform() {
    return mockPlatform;
  },
  LayoutAnimation: {
    create: (...args: unknown[]) => {
      mockAnimations.push(args);
      return {};
    },
    configureNext: () => {},
  },
  useColorScheme: () => 'light',
  useWindowDimensions: () => mockWindow,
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

type Element = {
  type: unknown;
  key: unknown;
  props: {
    children?: unknown;
    style?: any;
    keyboardInset?: number;
    raised?: number;
    contentContainerStyle?: any;
    pointerEvents?: string;
    ref?: { current: unknown };
  };
};

type Props = Parameters<typeof CYLSearchBottomBarHost>[0];

function render(options: Partial<Props> = {}) {
  mockHooks.cursor = 0;
  const host = CYLSearchBottomBarHost({
    bar: { type: 'Bar', key: null, props: {} } as never,
    scrollView: {
      type: 'List',
      key: null,
      props: { contentContainerStyle: { paddingBottom: 10 } },
      $$typeof: Symbol.for('react.transitional.element'),
    } as never,
    ...options,
  }) as unknown as Element;
  mockHooks.mounted = true;
  // iOS wraps the fade and the bar in the keyboard rider; elsewhere they are the page's own children.
  const [list, second] = host.props.children as [Element, Element];
  const rider = mockPlatform.OS === 'ios' ? second : null;
  const overlay = rider ? (rider.props.children as Element) : second;
  const [fade, bar] = overlay.props.children as [Element | null, Element];
  const paddingBottom = list.props.contentContainerStyle[1].paddingBottom;
  const { height, ...place } = bar.props.style[1];
  return { host, rider, paddingBottom, fade, bar: place, height };
}

beforeEach(() => {
  mockHooks.slots = [];
  mockHooks.cleanups = [];
  mockHooks.mounted = false;
  mockListeners.clear();
  mockAnimations.length = 0;
  mockPlatform.OS = 'android';
  mockWindow.fontScale = 1;
});

describe('the BottomSearchBar host', () => {
  it('rests above the inset and adds what it covers to the list padding', () => {
    const page = render({ bottomInset: 80, restingGap: 21, sideInset: 16 });
    expect(page.bar).toEqual({ bottom: 101, left: 4, right: 4 });
    // The list's own 10, the bar and its gap, and the fade.
    expect(page.paddingBottom).toBe(10 + 101 + 44 + 36);
    expect(page.fade!.props.style[1]).toEqual({ bottom: 80 });
  });

  it('follows the system font size', () => {
    expect(render().paddingBottom).toBe(10 + 16 + 44 + 36);
    mockWindow.fontScale = 2;
    const page = render();
    expect(page.paddingBottom).toBe(10 + 16 + 53 + 36);
    expect(page.height).toBe(53);
  });

  it('lets touches through the fade and takes them on the opaque strip', () => {
    const fade = render().fade!;
    expect(fade.props.pointerEvents).toBe('box-none');
    const [steps, strip] = fade.props.children as [Element[], Element];
    expect(steps.every((step) => step.props.pointerEvents === 'none')).toBe(
      true
    );
    expect(strip.props.pointerEvents).toBeUndefined();
    expect(strip.props.style.height).toBe(16 + 44);
  });

  it('keeps the bottom padding a list gives with a shorthand', () => {
    const list = {
      type: 'List',
      key: null,
      props: { contentContainerStyle: { padding: 16 } },
      $$typeof: Symbol.for('react.transitional.element'),
    } as never;
    expect(render({ scrollView: list }).paddingBottom).toBe(16 + 16 + 44 + 36);
  });

  it('draws no fade for a null color', () => {
    const page = render({ bottomFadeColor: null });
    expect(page.fade).toBeNull();
    expect(page.paddingBottom).toBe(10 + 16 + 44);
  });

  it('rides above the keyboard and comes back', () => {
    const first = render({ bottomInset: 34 });
    first.host.props.ref!.current = {
      measureInWindow: (
        done: (x: number, y: number, w: number, h: number) => void
      ) => done(0, 0, 400, 800),
    };
    mockListeners.get('keyboardDidShow')!({ endCoordinates: { screenY: 500 } });
    const up = render({ bottomInset: 34 });
    expect(up.bar.bottom).toBe(308);
    expect(up.fade!.props.style[1]).toEqual({ bottom: 0 });
    mockListeners.get('keyboardDidHide')!({ endCoordinates: { screenY: 0 } });
    expect(render({ bottomInset: 34 }).bar.bottom).toBe(50);
  });

  const iosPage = () => {
    mockPlatform.OS = 'ios';
    let bottom = 800;
    const first = render({ bottomInset: 34 });
    first.host.props.ref!.current = {
      measureInWindow: (
        done: (x: number, y: number, w: number, h: number) => void
      ) => done(0, 0, 400, bottom),
    };
    return {
      resize: (next: number) => {
        bottom = next;
      },
    };
  };
  const show = () =>
    mockListeners.get('keyboardWillShow')!({
      endCoordinates: { screenY: 500 },
    });

  it('leaves the move on iOS to the keyboard rider', () => {
    iosPage();
    expect([...mockListeners.keys()]).toEqual([
      'keyboardWillShow',
      'keyboardWillHide',
    ]);
    show();
    const up = render({ bottomInset: 34 });
    expect(up.bar.bottom).toBe(50);
    expect(up.rider!.props.keyboardInset).toBe(42);
    expect(up.rider!.props.raised).toBe(0);
    expect(up.fade!.props.style[1]).toEqual({ bottom: -258 });
    const [, strip] = up.fade!.props.children as [Element[], Element];
    expect(strip.props.style.height).toBe(352);
    expect(up.paddingBottom).toBe(10 + 308 + 44 + 36);
    mockListeners.get('keyboardWillHide')!({
      endCoordinates: { screenY: 800 },
    });
    expect(render({ bottomInset: 34 }).paddingBottom).toBe(10 + 50 + 44 + 36);
    expect(mockAnimations).toEqual([]);
  });

  it('tells the rider how far the page itself moved on iOS', () => {
    const page = iosPage();
    show();
    page.resize(500);
    show();
    const up = render({ bottomInset: 34 });
    expect(up.rider!.props.raised).toBe(300);
    expect(up.paddingBottom).toBe(10 + 8 + 44 + 36);
  });

  it('removes its keyboard listeners when it goes', () => {
    render();
    expect([...mockListeners.keys()]).toEqual([
      'keyboardDidShow',
      'keyboardDidHide',
    ]);
    mockHooks.cleanups.forEach((cleanup) => cleanup());
    expect(mockListeners.size).toBe(0);
  });
});
