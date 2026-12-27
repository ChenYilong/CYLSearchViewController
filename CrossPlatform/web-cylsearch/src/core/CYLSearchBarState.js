// What the search bar shows, without the DOM (iOS `CYLSearchBarView` in the BottomSearchBar style).

/**
 * The state of a search bar: the text, the focus and the load, and the buttons that follow from them.
 */
export class CYLSearchBarState {
  value = '';

  focused = false;

  loading = false;

  hasNavigationButton = false;

  /**
   * Whether the person is searching: the field has the focus or a query.
   */
  get searching() { return this.focused || this.value !== ''; }

  /**
   * Whether the round button before the field shows: the bar has one and is not searching.
   */
  get showsNavigationButton() { return this.hasNavigationButton && !this.searching; }

  /**
   * Whether the round close button after the field shows: while searching.
   */
  get showsCloseButton() { return this.searching; }

  /**
   * The look for a `background-style` value: `flat`, else `liquidGlass` (the default).
   */
  static backgroundStyle(value) {
    return String(value).toLowerCase() === 'flat' ? 'flat' : 'liquidGlass';
  }

  /**
   * The height of the on-screen keyboard over the layout viewport, in px; 0 while the page is pinch zoomed,
   * whose smaller visual viewport is not a keyboard.
   */
  static keyboardInset(layoutHeight, visualHeight, visualOffsetTop, scale = 1) {
    if (scale > 1.01) return 0;
    return Math.max(0, Math.round(layoutHeight - visualHeight - visualOffsetTop));
  }

  /**
   * Where to hold the page while the keyboard arrives: where it was on focus, within what is left of it (a list may
   * have been hidden for suggestions), measured with the height the window had then.
   */
  static restScrollY(focusScrollY, scrollHeight, focusHeight) {
    return Math.min(focusScrollY, Math.max(0, scrollHeight - focusHeight));
  }
}
