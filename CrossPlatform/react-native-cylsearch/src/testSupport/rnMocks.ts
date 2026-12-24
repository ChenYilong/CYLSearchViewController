/**
 * Shared jest mock factories for tests that render `CYLSearchBarView` (a function component called directly):
 * `react-native` without a renderer, React hooks that run once, and the codegen native components as plain strings.
 */
import { jest } from '@jest/globals';

export const reactNative = {
  Platform: { OS: 'android' },
  useColorScheme: () => 'light',
  useWindowDimensions: () => ({ fontScale: 1 }),
  View: 'View',
  StyleSheet: { create: <T>(styles: T): T => styles },
  codegenNativeComponent: (name: string) => name,
  codegenNativeCommands: () => ({}),
  TurboModuleRegistry: { get: () => null },
};

export function react(): Record<string, unknown> {
  const actual = jest.requireActual<typeof import('react')>('react');
  return {
    ...actual,
    useRef: (value: unknown) => ({ current: value }),
    useState: (init: unknown) => [
      typeof init === 'function' ? (init as () => unknown)() : init,
      () => {},
    ],
    useEffect: () => {},
    useImperativeHandle: () => {},
  };
}

export const nativeComponent = (name: string) => ({
  __esModule: true,
  default: name,
  Commands: {},
});
