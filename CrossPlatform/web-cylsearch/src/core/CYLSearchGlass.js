// The two looks of the components, one stylesheet fragment for every surface. The base rules of liquid glass are its
// fallback, a nearly opaque fill; the translucent, blurred fill applies only where `backdrop-filter` is supported.
// The flat fill and hairline are those of the mini program core's BottomSearchBar.

const CSS = `
:host { --cyl-fill: #f5f5f5; --cyl-line: rgba(10, 10, 10, 0.11); --cyl-text: #000; --cyl-secondary: rgba(60, 60, 67, 0.6);
  color: var(--cyl-text); }
.surface { background: var(--cyl-fill); border: 1px solid var(--cyl-line); box-sizing: border-box; }
:host([data-style="liquidGlass"]) .surface { background: rgba(255, 255, 255, 0.92);
  box-shadow: 0 8px 24px rgba(0, 0, 0, 0.12); }
@supports ((backdrop-filter: blur(1px)) or (-webkit-backdrop-filter: blur(1px))) {
  :host([data-style="liquidGlass"]) .surface { background: rgba(255, 255, 255, 0.38); border-color: rgba(255, 255, 255, 0.7);
    -webkit-backdrop-filter: blur(16px) saturate(180%); backdrop-filter: blur(16px) saturate(180%);
    box-shadow: 0 8px 24px rgba(0, 0, 0, 0.12), inset 0 1px 1px rgba(255, 255, 255, 0.8), inset 0 -1px 1px rgba(255, 255, 255, 0.35); }
}
@media (prefers-color-scheme: dark) {
  :host { --cyl-fill: #262626; --cyl-line: rgba(250, 250, 250, 0.09); --cyl-text: #fff; --cyl-secondary: rgba(235, 235, 245, 0.6); }
  :host([data-style="liquidGlass"]) .surface { background: rgba(38, 38, 38, 0.92); box-shadow: 0 8px 24px rgba(0, 0, 0, 0.4); }
  @supports ((backdrop-filter: blur(1px)) or (-webkit-backdrop-filter: blur(1px))) {
    :host([data-style="liquidGlass"]) .surface { background: rgba(38, 38, 38, 0.42); border-color: rgba(250, 250, 250, 0.18);
      box-shadow: 0 8px 24px rgba(0, 0, 0, 0.4), inset 0 1px 1px rgba(255, 255, 255, 0.18); }
  }
}
@media (prefers-reduced-transparency: reduce) {
  :host([data-style="liquidGlass"]) .surface { background: var(--cyl-fill); -webkit-backdrop-filter: none; backdrop-filter: none; }
}
`;

/**
 * The stylesheet of the two looks, `liquidGlass` and `flat`, chosen by `data-style` on a component's host.
 */
export class CYLSearchGlass {
  /**
   * The CSS text a component puts in its shadow tree; its surfaces have the class `surface`.
   */
  static get css() { return CSS; }
}
