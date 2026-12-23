# Search bar placement [`search-bar-placement`]

- A search bar never covers any view, at any time: not a view controller's
  view (`self.view`), not a sibling, a background view or a bar item; for a
  navigation-item search controller, `CYLSearchBarView` and the overlay; in
  every state and at every Dynamic Type size. Views of search screens do not
  extend under the top bar (`edgesForExtendedLayout` without
  `UIRectEdgeTop`); a `CYLSearchBarView` is laid out against the safe area,
  beside the content, never on top of it, and a colored area behind it ends
  where the bar begins. `testSearchBarsCoverNoView` checks every search bar
  with `CYLViewsCoveredByView`; add each new one there.
- One exception, confirmed by the owner on 2026-12-23 (22:50 NZDT, answer "A"): the BottomSearchBar style of iOS
  (docs/bottom-search-bar.md). The accepted points: the bar floats over its list, which it insets, and holds no fixed
  place; it has no search button (the keyboard's Search key submits); it has a light gray fill with a thin border,
  unlike the default style; its example page is plain white, with no gradient.
