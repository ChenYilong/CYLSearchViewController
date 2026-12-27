// The package's entry: the logic, and in a browser the two elements <cyl-search-bar> and <cyl-search-tags>.

export { CYLSearchBarState } from './core/CYLSearchBarState.js';
export { CYLSearchPageLoadPhase, CYLSearchPageLoadState } from './core/CYLSearchPageLoadState.js';
export { CYLSearchResources } from './core/CYLSearchResources.js';
export { CYLSearchTagFold } from './core/CYLSearchTagFold.js';

if (typeof customElements !== 'undefined') {
  await import('./cyl-search-bar/index.js');
  await import('./cyl-search-tags/index.js');
}
