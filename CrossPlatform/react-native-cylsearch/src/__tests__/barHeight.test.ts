import { expect, it, jest } from '@jest/globals';
import { cylBottomSearchBarHeight } from '../barHeight';

jest.mock('react-native', () => ({}));

it('keeps 44 until the scaled text needs more', () => {
  expect([1, 1.3, 2].map((scale) => cylBottomSearchBarHeight(scale))).toEqual([
    44, 44, 53,
  ]);
  expect(cylBottomSearchBarHeight()).toBe(44);
});
