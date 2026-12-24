/**
 * Importing this module first registers the jest mocks that tests of `CYLSearchBarView` and `CYLSearchView` share:
 * `react-native`, React hooks, and every codegen native component as a plain string.
 */
import { jest } from '@jest/globals';

jest.mock('react-native', () => require('./rnMocks').reactNative);
jest.mock('react', () => require('./rnMocks').react());

const nativeComponents: Record<string, string> = {
  CylsearchBarViewNativeComponent: 'CylsearchBarView',
  CylsearchViewNativeComponent: 'CylsearchView',
  CylsearchListViewNativeComponent: 'CylsearchListView',
  CylsearchTagListViewNativeComponent: 'CylsearchTagListView',
  CylsearchPlaceholderViewNativeComponent: 'CylsearchPlaceholderView',
  CylsearchKeyboardRiderViewNativeComponent: 'CylsearchKeyboardRiderView',
};

for (const [file, name] of Object.entries(nativeComponents)) {
  jest.doMock(`../${file}`, () => require('./rnMocks').nativeComponent(name));
}
