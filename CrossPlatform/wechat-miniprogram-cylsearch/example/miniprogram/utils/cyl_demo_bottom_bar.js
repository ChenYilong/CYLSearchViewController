// The texts and rows of the "Bottom search bar" demo: the iOS demo's texts, imported from the iOS bundles with the other
// texts (utils/cyl_demo_resources.js).
const { cylDemoText } = require('./cyl_demo_text');

/** The demo's texts in the WeChat language; `row` is the text before a row's number. */
function cylBottomDemoTexts() {
  return {
    title: cylDemoText('demo.bottomSearchBar'),
    placeholder: cylDemoText('search.placeholder'),
    row: cylDemoText('sample.result', ''),
    reverse: cylDemoText('demo.bottomSearchBar.reverse'),
  };
}

/** The 30 rows, filtered by the query and reversed on demand. */
function cylBottomDemoRows(prefix, query, reversed) {
  const all = Array.from({ length: 30 }, (_, index) => `${prefix}${index + 1}`);
  const needle = String(query || '').toLowerCase();
  const rows = needle ? all.filter((row) => row.toLowerCase().includes(needle)) : all;
  return reversed ? rows.reverse() : rows;
}

module.exports = { cylBottomDemoTexts, cylBottomDemoRows };
