import { PixelRatio } from 'react-native';

// The BottomSearchBar's height: 44, or more so that the field's 17 text is not cut at a large system font size.
export function cylBottomSearchBarHeight(
  fontScale: number = PixelRatio?.getFontScale() ?? 1
): number {
  return Math.max(44, Math.ceil(17 * fontScale * 1.2) + 12);
}
