import { describe, expect, it } from '@jest/globals';
import '../testSupport/installRnMocks';
import { CYLSearchBarView, type SearchBarProps } from '../index';

type Element = { type: string; props: Record<string, unknown> };

function barProps(props: SearchBarProps = {}): Record<string, unknown> {
  return (CYLSearchBarView(props) as unknown as Element).props;
}

describe('embedsInNavigationBar of CYLSearchBarView', () => {
  it('is true by default, as on iOS', () => {
    expect(barProps().embedsInNavigationBar).toBe(true);
  });

  it('is false when the page asks to keep the bar where it is', () => {
    expect(
      barProps({ embedsInNavigationBar: false }).embedsInNavigationBar
    ).toBe(false);
  });

  it('is never true for the editing bar or the multi search field', () => {
    expect(barProps({ editingBar: true }).embedsInNavigationBar).toBe(false);
    expect(barProps({ mode: 'multiple' }).embedsInNavigationBar).toBe(false);
  });
});
