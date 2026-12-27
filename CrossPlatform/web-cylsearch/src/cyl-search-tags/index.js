// <cyl-search-tags>: suggestions as capsule tags under a header, folded to 3 rows; the fold control is the last tag and
// shows only a chevron (docs/instructions/example-demos.md, rule 3).

import { CYLSearchBarState } from '../core/CYLSearchBarState.js';
import { CYLSearchGlass } from '../core/CYLSearchGlass.js';
import { CYLSearchResources } from '../core/CYLSearchResources.js';
import { CYLSearchTagFold } from '../core/CYLSearchTagFold.js';

const STYLE = `
:host { display: block; font: 16px/1.3 -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; }
${CYLSearchGlass.css}
h2 { margin: 0 0 8px; font-size: 13px; font-weight: 600; color: var(--cyl-secondary); }
.tags { display: flex; flex-wrap: wrap; gap: 8px; }
button { min-width: 44px; min-height: 44px; max-width: 100%; padding: 6px 16px; border-radius: 22px; color: inherit;
  font: inherit; cursor: pointer; }
[hidden] { display: none; }
.chevron { display: inline-block; width: 8px; height: 8px; border: solid currentColor; border-width: 0 2px 2px 0;
  transform: translateY(-2px) rotate(45deg); }
[aria-expanded="true"] .chevron { transform: translateY(2px) rotate(-135deg); }
`;

/**
 * A list of suggestion tags. Attributes: `background-style` (`liquidGlass`, the default, or `flat`), `heading` (the
 * header's title, "Suggestions" by default), `lang`. Property `tags`: the strings. Event: `tagselect` `{ tag }`.
 */
export class CYLSearchTagsElement extends HTMLElement {
  static observedAttributes = ['background-style', 'heading', 'lang'];

  #tags = [];

  #expanded = false;

  #observer = new ResizeObserver(() => this.#fold());

  constructor() {
    super();
    this.attachShadow({ mode: 'open' }).innerHTML = `<style>${STYLE}</style><h2></h2><div class="tags"></div>`;
  }

  connectedCallback() {
    this.#observer.observe(this);
    this.#render();
  }

  disconnectedCallback() {
    this.#observer.disconnect();
  }

  attributeChangedCallback() {
    this.#render();
  }

  /**
   * The suggestions, in the order shown.
   */
  get tags() { return this.#tags; }

  set tags(values) {
    this.#tags = [...values];
    this.#render();
  }

  #render() {
    this.dataset.style = CYLSearchBarState.backgroundStyle(this.getAttribute('background-style'));
    const root = this.shadowRoot;
    const language = this.getAttribute('lang') || navigator.language;
    root.querySelector('h2').textContent = this.getAttribute('heading')
      || CYLSearchResources.localizedString('cyl_search_suggestions', language);
    const list = root.querySelector('.tags');
    list.replaceChildren(...this.#tags.map((tag) => this.#button(tag, () => this.dispatchEvent(
      new CustomEvent('tagselect', { detail: { tag }, bubbles: true, composed: true })))));
    const control = this.#button('', () => {
      this.#expanded = !this.#expanded;
      this.#fold();
    });
    control.className = 'surface control';
    control.innerHTML = '<span class="chevron" aria-hidden="true"></span>';
    list.append(control);
    this.#fold();
  }

  #button(text, action) {
    const button = document.createElement('button');
    button.type = 'button';
    button.className = 'surface';
    button.textContent = text;
    // The search field keeps its focus, and with it the suggestions, while a tag is pressed.
    button.addEventListener('pointerdown', (event) => event.preventDefault());
    button.addEventListener('click', action);
    return button;
  }

  #fold() {
    const list = this.shadowRoot.querySelector('.tags');
    const buttons = [...list.children];
    const control = buttons.pop();
    buttons.forEach((button) => { button.hidden = false; });
    control.hidden = false;
    if (!list.clientWidth) return;
    // Rounded up: offsetWidth rounds down too, and the fractions could add up to a fourth row.
    const width = (button) => Math.ceil(button.getBoundingClientRect().width);
    const { visibleCount, needsFold } = CYLSearchTagFold.fold(
      buttons.map(width), list.clientWidth, 8, width(control), 3);
    buttons.forEach((button, index) => { button.hidden = !this.#expanded && index >= visibleCount; });
    control.hidden = !needsFold;
    control.setAttribute('aria-expanded', String(this.#expanded));
    control.setAttribute('aria-label', CYLSearchResources.localizedString(
      this.#expanded ? 'cyl_search_collapse' : 'cyl_search_expand', this.getAttribute('lang') || navigator.language));
  }
}

if (!customElements.get('cyl-search-tags')) customElements.define('cyl-search-tags', CYLSearchTagsElement);
