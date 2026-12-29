// <cyl-search-bar>: the BottomSearchBar style of the core's search bar for the web (docs/bottom-search-bar.md): it floats
// at the bottom of the page, rides on the on-screen keyboard, and has a round button before the field that gives way to a
// round close button after it while searching. `background-style` is its one look option.

import { CYLSearchBarState } from '../core/CYLSearchBarState.js';
import { CYLSearchResources } from '../core/CYLSearchResources.js';
import { CYLSearchGlass } from '../core/CYLSearchGlass.js';

const STYLE = `
:host { position: fixed; left: 0; right: 0; bottom: 0; z-index: 100; pointer-events: none; color-scheme: light dark;
  font: 16px/1.3 -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; }
${CYLSearchGlass.css}
.fade, .strip { position: absolute; left: 0; right: 0; bottom: 0; }
.strip { pointer-events: auto; }
.bar { position: absolute; left: var(--cyl-side); right: var(--cyl-side); display: flex; gap: 8px; }
.bar > * { pointer-events: auto; }
[hidden] { display: none !important; }
button { display: flex; align-items: center; justify-content: center; padding: 0; color: inherit; font: inherit; cursor: pointer; }
.round { flex: none; width: 44px; height: 44px; border-radius: 22px; }
.round img { width: 22px; height: 22px; }
.field { position: relative; flex: 1; min-width: 0; display: flex; align-items: center; height: 44px; border-radius: 22px;
  padding: 0 14px; box-sizing: border-box; overflow: hidden; }
.magnifier { flex: none; width: 18px; height: 18px; margin-right: 8px; background: var(--cyl-secondary);
  -webkit-mask: var(--cyl-magnifier) center / contain no-repeat; mask: var(--cyl-magnifier) center / contain no-repeat; }
input { flex: 1; min-width: 0; height: 100%; border: 0; padding: 0; background: none; color: inherit; font: inherit; outline: 0; }
input::placeholder { color: var(--cyl-secondary); }
.field:focus-within { outline: 2px solid #007aff; outline-offset: -2px; }
.stop { flex: none; width: 44px; height: 44px; margin-right: -14px; border: 0; background: none; }
.progress { position: absolute; left: 0; bottom: 0; height: 2px; background: #007aff; transition: width 0.2s ease-out; }
`;

/**
 * The web search bar. Attributes: `background-style` (`liquidGlass`, the default, or `flat`), `placeholder`, `lang`,
 * `navigation-image` and `navigation-label` (the round button; none without an image), `bottom-inset`,
 * `bottom-resting-gap` (16), `bottom-side-inset` (12) in px, `bottom-fade-color` (the page's color, or `none`).
 * Events: `textchange` and `submit` `{ text }`, `focuschange` `{ focused }`, `cancel`, `navigationtap`, `stoptap`,
 * `bottominsetchange` `{ inset }` (the padding a list needs below its last row).
 */
export class CYLSearchBarElement extends HTMLElement {
  static observedAttributes = ['background-style', 'placeholder', 'lang', 'navigation-image', 'navigation-label',
    'bottom-inset', 'bottom-resting-gap', 'bottom-side-inset', 'bottom-fade-color'];

  #state = new CYLSearchBarState();

  #loadState;

  #loadToken;

  #inset;

  #nodes;

  // The page's scroll position and height when the field took the focus, and until when to hold that position.
  #restY = 0;

  #restHeight = 0;

  #restUntil = 0;

  // The tallest visual viewport seen with this keyboard, and the wait for a scroll to settle.
  #openHeight = 0;

  #settle;
  #frame = 0;

  constructor() {
    super();
    const root = this.attachShadow({ mode: 'open' });
    root.innerHTML = `<style>${STYLE}</style>
<div class="fade" part="fade"></div>
<div class="strip"></div>
<div class="bar" part="bar">
  <button type="button" class="round surface nav" part="navigation" hidden><img alt=""></button>
  <div class="field surface" part="field">
    <span class="magnifier" aria-hidden="true"></span>
    <input type="text" inputmode="search" enterkeyhint="search" autocomplete="off">
    <button type="button" class="stop" hidden>■</button>
    <span class="progress" role="progressbar" aria-valuemin="0" aria-valuemax="100" hidden></span>
  </div>
  <button type="button" class="round surface close" part="close" hidden>✕</button>
</div>`;
    const find = (selector) => root.querySelector(selector);
    this.#nodes = { fade: find('.fade'), strip: find('.strip'), bar: find('.bar'), nav: find('.nav'), navImage: find('.nav img'),
      input: find('input'), stop: find('.stop'), progress: find('.progress'), close: find('.close') };
    this.#listen();
  }

  connectedCallback() {
    this.style.setProperty('--cyl-magnifier', `url("${CYLSearchResources.imageNamed('CYLSearchMagnifier')}")`);
    window.visualViewport?.addEventListener('resize', this.#viewportChanged);
    window.visualViewport?.addEventListener('scroll', this.#viewportChanged);
    window.addEventListener('resize', this.#place);
    window.addEventListener('scroll', this.#viewportChanged, { passive: true });
    this.#render();
  }

  disconnectedCallback() {
    window.visualViewport?.removeEventListener('resize', this.#viewportChanged);
    window.visualViewport?.removeEventListener('scroll', this.#viewportChanged);
    window.removeEventListener('resize', this.#place);
    window.removeEventListener('scroll', this.#viewportChanged);
    clearTimeout(this.#settle);
    cancelAnimationFrame(this.#frame);
    this.#frame = 0;
  }

  attributeChangedCallback() {
    this.#render();
  }

  /**
   * The text of the field.
   */
  get value() { return this.#state.value; }

  set value(text) {
    this.#state.value = String(text ?? '');
    this.#nodes.input.value = this.#state.value;
    this.#render();
  }

  /**
   * The padding a list needs below its last row, in px; `bottominsetchange` tells its changes (HarmonyOS name).
   */
  get bottomContentInset() { return this.#inset || 0; }

  /**
   * The look: `liquidGlass` or `flat` (the `background-style` attribute).
   */
  get backgroundStyle() { return CYLSearchBarState.backgroundStyle(this.getAttribute('background-style')); }

  set backgroundStyle(style) { this.setAttribute('background-style', style); }

  /**
   * Binds a `CYLSearchPageLoadState`: the field shows its progress and a stop button while it loads. Undefined unbinds.
   */
  bindLoadState(loadState) {
    if (this.#loadState) this.#loadState.removeChangeObserver(this.#loadToken);
    this.#loadState = loadState;
    if (loadState) this.#loadToken = loadState.addChangeObserver(() => this.#render());
    this.#render();
  }

  /**
   * Gives the field the focus.
   */
  focus() { this.#nodes.input.focus(); }

  #emit(name, detail) {
    this.dispatchEvent(new CustomEvent(name, { detail, bubbles: true, composed: true }));
  }

  #listen() {
    const { nav, input, stop, close, bar } = this.#nodes;
    input.addEventListener('input', () => {
      this.#state.value = input.value;
      this.#render();
      this.#emit('textchange', { text: input.value });
    });
    input.addEventListener('focus', () => this.#focusChanged(true));
    input.addEventListener('blur', () => this.#focusChanged(false));
    input.addEventListener('keydown', (event) => {
      // Enter that ends an input method composition (Chinese, Japanese) is not a submit.
      if (event.isComposing || event.keyCode === 229) return;
      if (event.key === 'Escape') this.#cancel();
      if (event.key === 'Enter' && input.value.trim()) {
        input.blur();
        this.#emit('submit', { text: input.value.trim() });
      }
    });
    // A press on a button of the bar keeps the field's focus, so the bar does not move under the finger.
    bar.addEventListener('pointerdown', (event) => {
      if (event.target !== input) event.preventDefault();
    });
    nav.addEventListener('click', () => this.#emit('navigationtap'));
    stop.addEventListener('click', () => this.#emit('stoptap'));
    close.addEventListener('click', () => this.#cancel());
  }

  #focusChanged(focused) {
    this.#state.focused = focused;
    this.#restY = window.scrollY;
    this.#restHeight = window.innerHeight;
    this.#openHeight = 0;
    // The keyboard takes under 1.5 s to arrive; a new touch is the person scrolling, which ends the hold.
    this.#restUntil = focused ? performance.now() + 1500 : 0;
    if (focused) window.addEventListener('touchstart', this.#releaseScroll, { once: true, passive: true });
    this.#render();
    this.#emit('focuschange', { focused });
  }

  #cancel() {
    const changed = this.#state.value !== '';
    this.value = '';
    this.#nodes.input.blur();
    if (changed) this.#emit('textchange', { text: '' });
    this.#emit('cancel');
  }

  #render() {
    const { nav, navImage, input, stop, progress, close } = this.#nodes;
    const state = this.#state;
    const text = (key) => CYLSearchResources.localizedString(key, this.getAttribute('lang') || navigator.language);
    const image = this.getAttribute('navigation-image');
    state.hasNavigationButton = !!image;
    state.loading = !!this.#loadState?.isLoading;
    if (image && navImage.getAttribute('src') !== image) navImage.src = image;
    this.dataset.style = this.backgroundStyle;
    nav.hidden = !state.showsNavigationButton;
    nav.setAttribute('aria-label', this.getAttribute('navigation-label') || '');
    close.hidden = !state.showsCloseButton;
    close.setAttribute('aria-label', text('cyl_search_cancel'));
    input.placeholder = this.getAttribute('placeholder') || text('cyl_search_field');
    input.setAttribute('aria-label', text('cyl_search_field'));
    stop.hidden = !state.loading;
    stop.setAttribute('aria-label', text('cyl_search_stop'));
    progress.hidden = !this.#loadState?.showsProgress;
    const percent = Math.round((this.#loadState?.progress || 0) * 100);
    progress.style.width = `${percent}%`;
    progress.setAttribute('aria-valuenow', percent);
    this.#place();
  }

  #releaseScroll = () => { this.#restUntil = 0; };

  // iOS Safari scrolls the page to show a focused field, by the whole keyboard height on a first focus; content then
  // leaves the screen and the keyboard is no longer measurable. The bar moves over the keyboard itself, so scroll back.
  #viewportChanged = () => {
    if (performance.now() < this.#restUntil) {
      const y = CYLSearchBarState.restScrollY(this.#restY, document.documentElement.scrollHeight, this.#restHeight);
      if (window.scrollY !== y) window.scrollTo(window.scrollX, y);
    }
    // Placing reads the layout: once per frame is enough.
    this.#frame ||= requestAnimationFrame(() => {
      this.#frame = 0;
      this.#place();
    });
    clearTimeout(this.#settle);
    this.#settle = setTimeout(this.#undoOverscroll, 200);
  };

  #undoOverscroll = () => {
    const view = window.visualViewport;
    if (!view || !this.#state.focused) return;
    const y = CYLSearchBarState.overscrollBack(window.scrollY, document.documentElement.scrollHeight, window.innerHeight,
      view.height, this.#openHeight);
    if (y !== undefined) window.scrollTo(window.scrollX, y);
  };

  #place = () => {
    if (!this.isConnected) return;
    const { fade, strip, bar } = this.#nodes;
    const px = (name, fallback) => {
      const value = parseFloat(this.getAttribute(name));
      return Number.isNaN(value) ? fallback : value;
    };
    const view = window.visualViewport;
    const keyboard = view ? CYLSearchBarState.keyboardInset(this.getBoundingClientRect().bottom, view.height, view.offsetTop, view.scale,
      window.scrollY) : 0;
    const inset = this.hasAttribute('bottom-inset') ? `${px('bottom-inset', 0)}px` : 'env(safe-area-inset-bottom, 0px)';
    // 8 px over the keyboard; at rest the gap over what covers the bottom.
    const shown = CYLSearchBarState.keyboardShown(keyboard, this.#state.focused, this.#restHeight,
      view?.height ?? window.innerHeight, view?.scale);
    if (shown && view) this.#openHeight = Math.max(this.#openHeight, view.height);
    bar.style.bottom = shown ? `${keyboard + 8}px` : `calc(${inset} + ${px('bottom-resting-gap', 16)}px)`;
    this.style.setProperty('--cyl-side', `${px('bottom-side-inset', 12)}px`);
    const fromBottom = Math.round(parseFloat(getComputedStyle(bar).bottom)) || 0;
    const color = this.getAttribute('bottom-fade-color') || 'Canvas';
    fade.hidden = color === 'none';
    strip.hidden = fade.hidden;
    strip.style.height = `${fromBottom + 44}px`;
    fade.style.height = `${fromBottom + 44 + 36}px`;
    fade.style.background = `linear-gradient(to bottom, transparent, ${color} 36px)`;
    const listInset = fromBottom + 44 + 36;
    if (listInset !== this.#inset) {
      this.#inset = listInset;
      this.#emit('bottominsetchange', { inset: listInset });
    }
  };
}

if (!customElements.get('cyl-search-bar')) customElements.define('cyl-search-bar', CYLSearchBarElement);
