// The example's look (docs/instructions/example-demos.md rules 11-14).
import { describe, expect, it, jest } from '@jest/globals';

import {
  CYL_DEMO_WAVES,
  cylDemoGradientColors,
  cylDemoTabBarStyle,
  cylDemoTagListStyle,
  cylDemoUsesFlatStyle,
  cylSetDemoFlatStyle,
} from '../../example/src/demoAppearance';

// Android: the choice is kept by the example's own native module.
const mockSetFlat = jest.fn();
jest.mock('react-native', () => ({
  Platform: { OS: 'android' },
  NativeModules: {
    CYLDemoAppearance: {
      flat: false,
      setFlat: (flat: boolean) => mockSetFlat(flat),
    },
  },
}));

describe('the look of the example', () => {
  it('one switch makes the tab bar and the tag lists flat and back, Liquid Glass first', () => {
    expect(cylDemoUsesFlatStyle()).toBe(false);
    expect([cylDemoTagListStyle(), cylDemoTabBarStyle()]).toEqual([
      'liquidGlass',
      'liquidGlass',
    ]);
    cylSetDemoFlatStyle(true);
    expect(mockSetFlat).toHaveBeenLastCalledWith(true);
    expect([cylDemoTagListStyle(), cylDemoTabBarStyle()]).toEqual([
      'flat',
      'flatDesign',
    ]);
    cylSetDemoFlatStyle(false);
    expect([cylDemoTagListStyle(), cylDemoTabBarStyle()]).toEqual([
      'liquidGlass',
      'liquidGlass',
    ]);
  });

  it('has the colors of the light and the dark backdrop and two waves in opposite directions', () => {
    expect(cylDemoGradientColors(false)).toEqual(['#A6FFE8', '#B8B8C9']);
    expect(cylDemoGradientColors(true)).toEqual(['#00033F', '#005B6B']);
    expect(
      CYL_DEMO_WAVES.map((wave) => [
        wave.baseline,
        wave.amplitude,
        wave.period,
        wave.movesLeft,
      ])
    ).toEqual([
      [0.6, 22, 9000, true],
      [0.72, 28, 14000, false],
    ]);
    expect(
      CYL_DEMO_WAVES.map((wave) => [wave.light.opacity, wave.dark.opacity])
    ).toEqual([
      [0.35, 0.1],
      [0.16, 0.07],
    ]);
  });
});
