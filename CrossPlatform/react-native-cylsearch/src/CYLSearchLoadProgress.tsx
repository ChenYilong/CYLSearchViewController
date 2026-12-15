import { useEffect, useReducer, type ReactNode } from 'react';
import { StyleSheet, View, type ColorValue } from 'react-native';

import type { CYLSearchPageLoadState } from './CYLSearchWebSupport';
import { CYLSearchPageLoadPhase } from './CYLSearchWebSupport';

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

const styles = StyleSheet.create({
  container: { flex: 1 },
  bar: { position: 'absolute', top: 0, left: 0 },
});
