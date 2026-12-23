// The texts and rows of the "Bottom search bar" demo: the iOS demo's texts, which are not in the iOS bundles the other
// texts are imported from (utils/cyl_demo_resources.js is generated).
const { cylDemoLanguage } = require('./cyl_demo_text');

const TEXTS = {
  en: { title: 'Bottom search bar', placeholder: 'Filter results', row: 'Sample result ', reverse: 'Reverse order' },
  ja: { title: '下部の検索バー', placeholder: '結果を絞り込む', row: 'サンプル結果 ', reverse: '順序を逆にする' },
  'zh-Hans': { title: '底部搜索栏', placeholder: '筛选结果', row: '示例结果 ', reverse: '倒序' },
  'zh-Hant': { title: '底部搜尋列', placeholder: '篩選結果', row: '範例結果 ', reverse: '反向排序' },
};

/** The demo's texts in the WeChat language. */
function cylBottomDemoTexts() {
  const info = typeof wx !== 'undefined' && wx.getAppBaseInfo ? wx.getAppBaseInfo() : {};
  return TEXTS[cylDemoLanguage(info.language)];
}

/** The 30 rows, filtered by the query and reversed on demand. */
function cylBottomDemoRows(prefix, query, reversed) {
  const all = Array.from({ length: 30 }, (_, index) => `${prefix}${index + 1}`);
  const needle = String(query || '').toLowerCase();
  const rows = needle ? all.filter((row) => row.toLowerCase().includes(needle)) : all;
  return reversed ? rows.reverse() : rows;
}

module.exports = { cylBottomDemoTexts, cylBottomDemoRows };
