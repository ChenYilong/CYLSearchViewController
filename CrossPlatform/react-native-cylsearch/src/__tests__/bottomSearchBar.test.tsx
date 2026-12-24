import { describe, expect, it } from '@jest/globals';
import '../testSupport/installRnMocks';
import { CYLSearchBarView, type SearchBarProps } from '../index';
import { cylBottomSearchBarGap } from '../CYLSearchBottomBarHost';

type Element = { type: unknown; props: Record<string, unknown> };

function barProps(props: SearchBarProps = {}): Record<string, unknown> {
  return (CYLSearchBarView(props) as unknown as Element).props;
}

describe('the BottomSearchBar style', () => {
  it('turns off the search button and the navigation embed', () => {
    const props = barProps({ bottomSearchBarStyle: true });
    expect(props.embedsInNavigationBar).toBe(false);
    expect(props.showsSearchButton).toBe(false);
    expect(props.cancelButtonStyle).toBe('icon');
  });

  it('leaves the default bar unchanged', () => {
    const props = barProps();
    expect(props.embedsInNavigationBar).toBe(true);
    expect(props.showsSearchButton).toBeUndefined();
    expect(props.cancelButtonStyle).toBe('text');
  });

  it('makes a 44 point bar of the style', () => {
    const element = CYLSearchBarView.bottomSearchBar({
      placeholder: 'Search',
    }) as unknown as Element;
    expect(element.props.bottomSearchBarStyle).toBe(true);
    expect(barProps(element.props).style).toEqual([{ height: 44 }, undefined]);
  });

  it('rests 16 above the page and 8 above what the keyboard covers', () => {
    expect(cylBottomSearchBarGap(800, null, 0)).toBe(16);
    expect(cylBottomSearchBarGap(800, null, 34)).toBe(50);
    expect(cylBottomSearchBarGap(800, 500, 34)).toBe(308);
    // A window resized for the keyboard: the page already ends at it.
    expect(cylBottomSearchBarGap(500, 500, 34, 16, 800)).toBe(8);
  });

  it('stays at rest over a keyboard lower than the tab bar', () => {
    expect(cylBottomSearchBarGap(800, 776, 80, 21)).toBe(101);
  });

  it('takes the resting gap of a floating tab bar, at rest only', () => {
    expect(cylBottomSearchBarGap(800, null, 80, 21)).toBe(101);
    expect(cylBottomSearchBarGap(800, 500, 80, 21)).toBe(308);
  });
});
