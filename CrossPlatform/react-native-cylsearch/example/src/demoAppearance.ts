// The example's look (docs/instructions/example-demos.md, "Liquid Glass first", iOS CYLDemoAppearance): Liquid Glass
// for the tab bar and every tag list unless the style button chose the flat style, and the backdrop behind every page:
// two colors from the top left to the bottom right with two waves (drawn by CYLDemoBackdrop.tsx). No components
// here: the library's tests import this file.

import { useSyncExternalStore } from 'react';
import { NativeModules, Platform, Settings } from 'react-native';

/** The key the choice is kept under, as on iOS. */
export const CYL_DEMO_FLAT_STYLE_KEY = 'CYLDemoFlatStyle';

// iOS keeps the choice in the user defaults (React Native's Settings); Android through the example's own module
// (CYLDemoAppearanceModule).
function keptFlatStyle(): boolean {
  if (Platform.OS === 'ios')
    return Boolean(Settings.get(CYL_DEMO_FLAT_STYLE_KEY));
  return Boolean(NativeModules.CYLDemoAppearance?.flat);
}

function keepFlatStyle(flat: boolean) {
  if (Platform.OS === 'ios') Settings.set({ [CYL_DEMO_FLAT_STYLE_KEY]: flat });
  else NativeModules.CYLDemoAppearance?.setFlat(flat);
}

let chosen: boolean | undefined;
const listeners = new Set<() => void>();

/** Whether the flat style is chosen. */
export function cylDemoUsesFlatStyle(): boolean {
  chosen ??= keptFlatStyle();
  return chosen;
}

/** The one switch: keeps the choice and redraws what follows it. */
export function cylSetDemoFlatStyle(flat: boolean) {
  chosen = flat;
  keepFlatStyle(flat);
  listeners.forEach((listener) => listener());
}

function subscribe(listener: () => void) {
  listeners.add(listener);
  return () => {
    listeners.delete(listener);
  };
}

export function useCYLDemoFlatStyle(): boolean {
  return useSyncExternalStore(
    subscribe,
    cylDemoUsesFlatStyle,
    cylDemoUsesFlatStyle
  );
}

/** The `backgroundStyle` of the example's tag lists. */
export const cylDemoTagListStyle = (flat: boolean = cylDemoUsesFlatStyle()) =>
  flat ? 'flat' : 'liquidGlass';

/** The `styleType` of CYLTabBarController's tab bar. */
export const cylDemoTabBarStyle = (flat: boolean = cylDemoUsesFlatStyle()) =>
  flat ? 'flatDesign' : 'liquidGlass';

/** The backdrop's colors, top left then bottom right. */
export const cylDemoGradientColors = (dark: boolean): [string, string] =>
  dark ? ['#00033F', '#005B6B'] : ['#A6FFE8', '#B8B8C9'];

/** One wave: a sine one view width long, `baseline` a share of the height, `period` in milliseconds. */
export type CYLDemoWave = {
  baseline: number;
  amplitude: number;
  period: number;
  movesLeft: boolean;
  light: { color: string; opacity: number };
  dark: { color: string; opacity: number };
};

/** The two waves; they move in opposite directions. */
export const CYL_DEMO_WAVES: CYLDemoWave[] = [
  {
    baseline: 0.6,
    amplitude: 22,
    period: 9000,
    movesLeft: true,
    light: { color: '#FFFFFF', opacity: 0.35 },
    dark: { color: '#00FFBC', opacity: 0.1 },
  },
  {
    baseline: 0.72,
    amplitude: 28,
    period: 14000,
    movesLeft: false,
    light: { color: '#00FFBC', opacity: 0.16 },
    dark: { color: '#00FFBC', opacity: 0.07 },
  },
];
