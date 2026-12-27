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
   * whose smaller visual viewport is not a keyboard. Once panned, iOS Safari reports an offset equal to the page's
   * scroll although fixed elements are not moved by it, so such an offset does not count.
   */
  static keyboardInset(layoutHeight, visualHeight, visualOffsetTop, scale = 1, scrollY = 0) {
    if (scale > 1.01) return 0;
    const offsetTop = Math.abs(visualOffsetTop - scrollY) <= 1 ? 0 : visualOffsetTop;
    return Math.max(0, Math.round(layoutHeight - visualHeight - offsetTop));
  }

  /**
   * Whether the keyboard is up. iOS Safari, once panned, shrinks the layout viewport with the visual one, so the inset
   * reads 0: the focused field's window having lost over 100 px of its height on focus tells it then.
   */
  static keyboardShown(inset, focused, focusHeight, visualHeight, scale = 1) {
    return inset > 0 || (focused && scale <= 1.01 && focusHeight - visualHeight > 100);
  }

  /**
   * Where to scroll back to after iOS Safari let a swipe run past the page's end with the keyboard up: its layout
   * viewport then equals a visual one lower than the keyboard leaves. Undefined when there is nothing to undo.
   */
  static overscrollBack(scrollY, scrollHeight, layoutHeight, visualHeight, openHeight) {
    const overscrolled = openHeight - visualHeight > 1 && layoutHeight <= visualHeight + 1
      && scrollY + layoutHeight >= scrollHeight - 1;
    return overscrolled ? Math.max(0, scrollHeight - openHeight) : undefined;
  }

  /**
   * Where to hold the page while the keyboard arrives: where it was on focus, within what is left of it (a list may
   * have been hidden for suggestions), measured with the height the window had then.
   */
  static restScrollY(focusScrollY, scrollHeight, focusHeight) {
    return Math.min(focusScrollY, Math.max(0, scrollHeight - focusHeight));
  }
}
