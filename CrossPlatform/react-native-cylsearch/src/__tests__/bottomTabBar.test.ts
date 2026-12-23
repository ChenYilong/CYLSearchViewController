import { beforeEach, describe, expect, it, jest } from '@jest/globals';
import { Platform } from 'react-native';
import { cylBottomSearchBarRoom } from '../bottomTabBar';

describe('the room above the tab bar', () => {
  beforeEach(() => {
    jest.restoreAllMocks();
    jest.replaceProperty(Platform, 'OS', 'android');
  });

  it('takes the room of UIKit tab bar on iOS', () => {
    jest.replaceProperty(Platform, 'OS', 'ios');
    expect(cylBottomSearchBarRoom('liquidGlass', 34)).toEqual({
      restingGap: 21,
      sideInset: 21,
      bottomInset: 83,
    });
    expect(cylBottomSearchBarRoom('flatDesign', 34)).toEqual({
      restingGap: 16,
      sideInset: 12,
      bottomInset: 83,
    });
  });

  it('stands 21 above the Liquid Glass capsule, 16 from the sides', () => {
    expect(cylBottomSearchBarRoom('liquidGlass', 0)).toEqual({
      restingGap: 21,
      sideInset: 16,
      bottomInset: 76,
    });
    expect(cylBottomSearchBarRoom('liquidGlass', 34).bottomInset).toBe(98);
  });

  it('keeps 16 and 12 above a flat bar', () => {
    expect(cylBottomSearchBarRoom('flatDesign', 34)).toEqual({
      restingGap: 16,
      sideInset: 12,
      bottomInset: 98,
    });
  });

  it('keeps clear of the safe area alone without a tab bar', () => {
    expect(cylBottomSearchBarRoom(undefined, 34).bottomInset).toBe(34);
  });
});
