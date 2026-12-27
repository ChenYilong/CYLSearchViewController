// The demo: a list behind the bar, suggestion tags while the field has the focus, filtered rows while typing, and a
// simulated page load on submit (submit "error" to see it fail). One switch changes every component between liquid glass
// and flat; the choice is kept, as iOS keeps CYLDemoFlatStyle.

import '../src/cyl-search-bar/index.js';
import '../src/cyl-search-tags/index.js';
import { CYLSearchPageLoadState } from '../src/core/CYLSearchPageLoadState.js';
import { CYLSearchResources } from '../src/core/CYLSearchResources.js';

const TEXTS = {
  en: { title: 'Search', flat: 'Flat', style: 'Style', reverse: 'Reverse order' },
  ja: { title: '検索', flat: 'フラット', style: 'スタイル', reverse: '順序を逆にする' },
  'zh-Hans': { title: '搜索', flat: '扁平', style: '样式', reverse: '倒序' },
  'zh-Hant': { title: '搜尋', flat: '扁平', style: '樣式', reverse: '倒序' },
};
const NAMES = ['Swift', 'Kotlin', 'Dart', 'ArkTS', 'JavaScript', 'TypeScript', 'Objective-C', 'Rust', 'Go', 'Python',
  'Ruby', 'Java', 'C++', 'C#', 'Haskell', 'Elixir', 'Scala', 'Clojure', 'Lua', 'Zig', 'Julia', 'Erlang', 'OCaml', 'PHP'];

const language = CYLSearchResources.language(navigator.language);
const text = TEXTS[language];
const find = (selector) => document.querySelector(selector);
const bar = find('cyl-search-bar');
const tags = find('#tags');
const list = find('#list');
const placeholder = find('#placeholder');
const retry = find('#retry');
const load = new CYLSearchPageLoadState();
let rows = [...NAMES];
let query = '';
let timer;

document.documentElement.lang = language;
find('h1').textContent = text.title;
find('[data-style="flat"]').textContent = text.flat;
find('.switch').setAttribute('aria-label', text.style);
retry.textContent = CYLSearchResources.localizedString('cyl_search_retry', language);
for (const element of [bar, tags]) element.setAttribute('lang', language);
bar.setAttribute('navigation-label', text.reverse);
bar.bindLoadState(load);
tags.tags = NAMES;

function setStyle(style) {
  for (const element of [bar, tags]) element.setAttribute('background-style', style);
  for (const button of document.querySelectorAll('.switch button')) {
    button.setAttribute('aria-pressed', String(button.dataset.style === style));
  }
}

function render() {
  const focused = bar.shadowRoot.activeElement !== null;
  const suggesting = focused && bar.value === '';
  const failed = load.showsFailure;
  const needle = (query || bar.value).toLowerCase();
  const matches = rows.filter((name) => name.toLowerCase().includes(needle));
  tags.hidden = !suggesting;
  list.hidden = suggesting || failed || load.isLoading;
  placeholder.hidden = suggesting || !(failed || (!load.isLoading && matches.length === 0));
  retry.hidden = !failed;
  const key = failed ? 'cyl_placeholder_error' : 'cyl_placeholder_search';
  placeholder.querySelector('p').textContent = CYLSearchResources.localizedString(key, language);
  placeholder.style.setProperty('--art',
    `url("${CYLSearchResources.imageNamed(failed ? 'CYLSearchError' : 'CYLSearchNoResults')}")`);
  list.replaceChildren(...matches.map((name) => {
    const row = document.createElement('li');
    const dot = document.createElement('b');
    dot.style.setProperty('--color', `hsl(${(NAMES.indexOf(name) * 47) % 360} 75% 55%)`);
    row.append(dot, name);
    return row;
  }));
}

function search(value) {
  clearTimeout(timer);
  query = value;
  bar.value = value;
  load.pageLeft();
  load.pageStarted(value);
  let progress = 0;
  const step = () => {
    progress += 0.25;
    if (value.toLowerCase() === 'error' && progress >= 0.5) load.pageFailed(value, value);
    else if (progress >= 1) load.pageFinished(value);
    else {
      load.progressChanged(progress);
      timer = setTimeout(step, 250);
    }
    render();
  };
  timer = setTimeout(step, 250);
  render();
}

function leave() {
  clearTimeout(timer);
  load.pageLeft();
  render();
}

bar.addEventListener('textchange', () => {
  query = '';
  leave();
});
bar.addEventListener('focuschange', render);
bar.addEventListener('submit', (event) => search(event.detail.text));
bar.addEventListener('stoptap', leave);
bar.addEventListener('navigationtap', () => {
  rows.reverse();
  render();
});
bar.addEventListener('bottominsetchange', (event) => {
  find('main').style.paddingBottom = `${event.detail.inset}px`;
});
tags.addEventListener('tagselect', (event) => {
  bar.value = event.detail.tag;
  render();
});
retry.addEventListener('click', () => search(query));
for (const button of document.querySelectorAll('.switch button')) {
  button.addEventListener('click', () => {
    localStorage.setItem('CYLDemoFlatStyle', String(button.dataset.style === 'flat'));
    setStyle(button.dataset.style);
  });
}

const asked = new URLSearchParams(location.search).get('style');
setStyle(asked || (localStorage.getItem('CYLDemoFlatStyle') === 'true' ? 'flat' : 'liquidGlass'));
// The bar told its first inset before the listener above was added.
find('main').style.paddingBottom = `${bar.bottomContentInset}px`;
render();
