import { useEffect, useReducer, type ReactNode } from 'react';
import {
  Pressable,
  StyleSheet,
  Text,
  View,
  useColorScheme,
  type ColorValue,
} from 'react-native';

import CylsearchPlaceholderViewNative from './CylsearchPlaceholderViewNativeComponent';

import type { CYLSearchPageLoadState } from './CYLSearchWebSupport';
import { CYLSearchPageLoadPhase } from './CYLSearchWebSupport';
import {
  cylSearchDeviceLanguage,
  cylSearchLoadErrorTexts,
} from './CYLSearchLoadErrorTexts';

/**
 * Follows `state` for the search icon of a bar (`bindLoadState(_:)`): the progress of the page while it loads, 0 in every
 * other phase, and whether the field shows its stop button. Spread the result on the bar:
 * `<CYLSearchBarView {...useCYLSearchLoadState(state)} />`.
 */
export function useCYLSearchLoadState(state: CYLSearchPageLoadState | null): {
  searchIconLoadProgress: number;
  isLoading: boolean;
} {
  const [, bumpVersion] = useReducer((version: number) => version + 1, 0);
  useEffect(() => {
    if (state == null) {
      return undefined;
    }
    const token = state.addChangeObserver(() => bumpVersion());
    return () => state.removeChangeObserver(token);
  }, [state]);
  return {
    searchIconLoadProgress:
      state?.phase === CYLSearchPageLoadPhase.Loading ? state.progress : 0,
    isLoading: state?.isLoading ?? false,
  };
}

/**
 * Shows the load of a page as a thin bar along the top edge of its children (the view that wraps the web page): it fills
 * with the state's progress while a page loads and ends when the page finishes, fails or is left
 * (`CYLSearchLoadProgressHUD`). It follows `state` as one observer, next to the search icon of `useCYLSearchLoadState`,
 * until it unmounts. `topBarHeight` and `color` restyle the bar.
 */
export function CYLSearchLoadProgressHUD({
  state,
  children,
  topBarHeight = 3,
  color = '#000000',
}: Readonly<{
  state: CYLSearchPageLoadState;
  children?: ReactNode;
  topBarHeight?: number;
  color?: ColorValue;
}>) {
  const [, bumpVersion] = useReducer((version: number) => version + 1, 0);
  useEffect(() => {
    const token = state.addChangeObserver(() => bumpVersion());
    return () => state.removeChangeObserver(token);
  }, [state]);
  return (
    <View style={styles.container}>
      {children}
      {state.showsProgress ? (
        <View
          pointerEvents="none"
          style={[
            styles.bar,
            {
              height: topBarHeight,
              width: `${Math.round(Math.min(1, Math.max(0, state.progress)) * 100)}%`,
              backgroundColor: color,
            },
          ]}
        />
      ) : null}
    </View>
  );
}

/**
 * Compiled and unit tested, not run on a device: the error page of a page that failed to load (`CYLSearchLoadErrorPage`). While
 * `state.showsFailure` it covers its children (the view that wraps the web page) with a message, the state's
 * `failureDescription` as a hint and a Retry button. The button calls `state.retryStarted()` (the page leaves at once) and
 * then `onRetry`, where the app reloads (iOS `retryHandler`, `loadRetryHandler`). `placeholderStyle` is the native placeholder
 * image (iOS `scenario`). Without `message` and `retryTitle` the page shows its own texts in the device's language: English,
 * Japanese, Simplified or Traditional Chinese; on iOS the languages the app declares decide which one is used. It follows
 * `state` until it unmounts.
 */
export function CYLSearchLoadErrorPage({
  state,
  children,
  onRetry,
  message: ownMessage,
  retryTitle: ownRetryTitle,
  placeholderStyle = 'empty',
}: Readonly<{
  state: CYLSearchPageLoadState;
  children?: ReactNode;
  onRetry?: () => void;
  message?: string;
  retryTitle?: string;
  placeholderStyle?: string;
}>) {
  const scheme = useColorScheme();
  const texts = cylSearchLoadErrorTexts(cylSearchDeviceLanguage());
  const message = ownMessage ?? texts.message;
  const retryTitle = ownRetryTitle ?? texts.retry;
  const [, bumpVersion] = useReducer((version: number) => version + 1, 0);
  useEffect(() => {
    const token = state.addChangeObserver(() => bumpVersion());
    return () => state.removeChangeObserver(token);
  }, [state]);
  return (
    <View style={styles.container}>
      {children}
      {state.showsFailure ? (
        <View
          style={[
            styles.errorPage,
            scheme === 'dark' ? styles.errorPageDark : styles.errorPageLight,
          ]}
          testID="CYLSearchLoadErrorPage"
        >
          <CylsearchPlaceholderViewNative
            style={styles.placeholder}
            colorScheme={scheme === 'dark' ? 'dark' : 'light'}
            placeholderStyle={placeholderStyle}
            text={message}
          />
          {state.failureDescription ? (
            <Text
              style={[
                styles.hint,
                scheme === 'dark' ? styles.hintDark : styles.hintLight,
              ]}
            >
              {state.failureDescription}
            </Text>
          ) : null}
          <Pressable
            accessibilityRole="button"
            accessibilityLabel={retryTitle}
            onPress={() => {
              state.retryStarted();
              onRetry?.();
            }}
            style={styles.retry}
          >
            <Text style={styles.retryTitle}>{retryTitle}</Text>
          </Pressable>
        </View>
      ) : null}
    </View>
  );
}

const styles = StyleSheet.create({
  errorPage: {
    position: 'absolute',
    top: 0,
    left: 0,
    right: 0,
    bottom: 0,
    alignItems: 'center',
    justifyContent: 'center',
  },
  errorPageLight: { backgroundColor: '#FFFFFF' },
  errorPageDark: { backgroundColor: '#000000' },
  placeholder: { alignSelf: 'stretch', height: 200 },
  hint: { marginTop: 8, marginHorizontal: 24, textAlign: 'center' },
  hintLight: { color: '#000000' },
  hintDark: { color: '#FFFFFF' },
  retry: {
    marginTop: 16,
    paddingHorizontal: 24,
    paddingVertical: 10,
    borderRadius: 8,
    borderWidth: 1,
    borderColor: '#007AFF',
  },
  retryTitle: { color: '#007AFF' },
  container: { flex: 1 },
  bar: { position: 'absolute', top: 0, left: 0 },
});
