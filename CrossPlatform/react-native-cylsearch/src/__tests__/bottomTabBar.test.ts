import { describe, expect, it } from '@jest/globals';
import { cylBottomSearchBarRoom } from '../bottomTabBar';

describe('the room above the tab bar', () => {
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
