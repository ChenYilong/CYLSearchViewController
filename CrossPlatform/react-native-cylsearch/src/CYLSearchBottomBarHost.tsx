// The page of an installed BottomSearchBar (docs/bottom-search-bar.md): the list, the fade behind the bar and the bar.
// The design follows Orca's BottomSearchBar (MIT), written anew.
import {
  cloneElement,
  useCallback,
  useEffect,
  useRef,
  useState,
  type ReactElement,
} from 'react';
import {
  Keyboard,
  LayoutAnimation,
  Platform,
  StyleSheet,
  useColorScheme,
  useWindowDimensions,
  View,
  type HostInstance,
  type StyleProp,
  type ViewStyle,
} from 'react-native';

import { cylBottomSearchBarHeight } from './barHeight';
const RESTING_GAP = 16;
// The side margin the native view draws itself.
const NATIVE_SIDE_INSET = 12;
const KEYBOARD_GAP = 8;
const FADE_HEIGHT = 36;
const FADE_STEPS = 12;

/** The options of `CYLSearchBarView.installAtBottom`. */
export type CYLSearchBottomBarOptions = {
  /** What covers the bottom of the page at rest (the home indicator on a page without a tab bar), in points. */
  bottomInset?: number;
  /** The gap above `bottomInset` at rest; 16 by default (iOS `bottomBarRestingGap(in:)`). */
  restingGap?: number;
  /** The distance from the page's sides; 12 by default (iOS `bottomBarSideInset(in:)`). */
  sideInset?: number;
  /** The color fading in behind the bar; white or black by the color scheme when left out, null draws none. */
  bottomFadeColor?: string | null;
  /** The style of the page. */
  style?: StyleProp<ViewStyle>;
};

/** The list props the host adds to. */
export type CYLSearchBottomBarList = {
  contentContainerStyle?: StyleProp<ViewStyle>;
};

/**
 * How far the bar stands above the bottom of its page, from the page's bottom and the keyboard's top (window points);
 * `restPageBottom` is the page's bottom without the keyboard. A keyboard lower than the resting place leaves the bar there.
 */
export function cylBottomSearchBarGap(
  pageBottom: number,
  keyboardTop: number | null,
  bottomInset: number,
  restingGap: number = RESTING_GAP,
  restPageBottom: number = pageBottom
): number {
  const rest = bottomInset + restingGap;
  if (keyboardTop === null) return rest;
  // A page resized for the keyboard has already moved up by that much.
  return Math.max(
    rest - Math.max(0, restPageBottom - pageBottom),
    Math.max(0, pageBottom - keyboardTop) + KEYBOARD_GAP
  );
}

export function CYLSearchBottomBarHost({
  bar,
  scrollView,
  bottomInset = 0,
  restingGap,
  sideInset = NATIVE_SIDE_INSET,
  bottomFadeColor,
  style,
}: CYLSearchBottomBarOptions & {
  bar: ReactElement;
  scrollView: ReactElement<CYLSearchBottomBarList>;
}) {
  const scheme = useColorScheme();
  // As the bar computes its own height: again when the system font size changes.
  const barHeight = cylBottomSearchBarHeight(useWindowDimensions().fontScale);
  const page = useRef<HostInstance>(null);
  const [keyboardTop, setKeyboardTop] = useState<number | null>(null);
  const [pageBottom, setPageBottom] = useState(0);
  // Measured again when the window resizes for the keyboard: the overlap is then 0.
  // The lowest bottom seen at this width is the page's bottom without the keyboard.
  const restPage = useRef({ width: 0, bottom: 0 });
  const measure = useCallback(() => {
    page.current?.measureInWindow((_x, y, width, height) => {
      const bottom = y + height;
      restPage.current = {
        width,
        bottom:
          width === restPage.current.width
            ? Math.max(restPage.current.bottom, bottom)
            : bottom,
      };
      setPageBottom(bottom);
    });
  }, []);
  useEffect(() => {
    // Android reports the keyboard only once it is up: the bar, the fade and the list's end ease to their new place.
    // iOS reports it before it moves, with its duration: they move with it.
    const ios = Platform.OS === 'ios';
    const ease = (duration?: number) =>
      LayoutAnimation.configureNext(
        LayoutAnimation.create(
          ios && duration ? duration : 250,
          ios ? 'keyboard' : 'easeOut',
          'opacity'
        )
      );
    const shown = Keyboard.addListener(
      ios ? 'keyboardWillShow' : 'keyboardDidShow',
      (event) => {
        measure();
        ease(event.duration);
        setKeyboardTop(event.endCoordinates.screenY);
      }
    );
    const hidden = Keyboard.addListener(
      ios ? 'keyboardWillHide' : 'keyboardDidHide',
      (event) => {
        ease(event?.duration);
        setKeyboardTop(null);
      }
    );
    return () => {
      shown.remove();
      hidden.remove();
    };
  }, [measure]);

  const gap = cylBottomSearchBarGap(
    pageBottom,
    keyboardTop,
    bottomInset,
    restingGap,
    restPage.current.bottom
  );
  const side = Math.max(0, sideInset - NATIVE_SIDE_INSET);
  const covered = gap + barHeight;
  // The fade ends where the tab bar begins (iOS): nothing is painted under it.
  const rested =
    gap === cylBottomSearchBarGap(pageBottom, null, bottomInset, restingGap);
  const lift = rested ? bottomInset : 0;
  const pageColor = scheme === 'dark' ? '#000000' : '#FFFFFF';
  const color = bottomFadeColor === undefined ? pageColor : bottomFadeColor;
  const given = StyleSheet.flatten(scrollView.props.contentContainerStyle);
  const padding =
    given?.paddingBottom ?? given?.paddingVertical ?? given?.padding;
  const own = typeof padding === 'number' ? padding : 0;
  return (
    <View
      ref={page}
      style={[styles.page, style]}
      onLayout={measure}
      collapsable={false}
    >
      {cloneElement(scrollView, {
        contentContainerStyle: [
          scrollView.props.contentContainerStyle,
          // The last row ends above the fade, not under it (iOS).
          { paddingBottom: own + covered + (color === null ? 0 : FADE_HEIGHT) },
        ],
      })}
      {color === null ? null : (
        <View pointerEvents="box-none" style={[styles.fade, { bottom: lift }]}>
          {Array.from({ length: FADE_STEPS }, (_, step) => (
            <View
              key={step}
              pointerEvents="none"
              style={{
                height: FADE_HEIGHT / FADE_STEPS,
                backgroundColor: color,
                opacity: (step + 1) / (FADE_STEPS + 1),
              }}
            />
          ))}
          {/* The opaque strip takes its own taps, so none reaches a row hidden under it (iOS). */}
          <View style={{ height: covered - lift, backgroundColor: color }} />
        </View>
      )}
      <View
        style={[
          styles.bar,
          { bottom: gap, left: side, right: side, height: barHeight },
        ]}
      >
        {bar}
      </View>
    </View>
  );
}

// Plain objects: `StyleSheet.create` at import would load React Native's StyleSheet for every importer of the package.
const styles = {
  page: { flex: 1 },
  fade: { position: 'absolute', left: 0, right: 0 },
  bar: { position: 'absolute', left: 0, right: 0 },
} as const;
