// The package's images and strings (iOS `CYLSearchResources.swift`). The strings are those of the mini program core;
// "cyl_search_expand" and "cyl_search_collapse" (the fold control's labels) are written for this package.

const STRINGS = {
  en: {
    cyl_placeholder_error: 'Something went wrong',
    cyl_placeholder_search: 'No matching results',
    cyl_search_cancel: 'Cancel',
    cyl_search_collapse: 'Show less',
    cyl_search_expand: 'Show more',
    cyl_search_field: 'Search',
    cyl_search_retry: 'Retry',
    cyl_search_stop: 'Stop',
    cyl_search_suggestions: 'Suggestions',
  },
  ja: {
    cyl_placeholder_error: '問題が発生しました',
    cyl_placeholder_search: '一致する結果がありません',
    cyl_search_cancel: 'キャンセル',
    cyl_search_collapse: '閉じる',
    cyl_search_expand: 'もっと見る',
    cyl_search_field: '検索',
    cyl_search_retry: '再試行',
    cyl_search_stop: '中止',
    cyl_search_suggestions: '候補',
  },
  'zh-Hans': {
    cyl_placeholder_error: '出错了',
    cyl_placeholder_search: '没有匹配的结果',
    cyl_search_cancel: '取消',
    cyl_search_collapse: '收起',
    cyl_search_expand: '展开',
    cyl_search_field: '搜索',
    cyl_search_retry: '重试',
    cyl_search_stop: '停止',
    cyl_search_suggestions: '搜索建议',
  },
  'zh-Hant': {
    cyl_placeholder_error: '發生錯誤',
    cyl_placeholder_search: '沒有符合的結果',
    cyl_search_cancel: '取消',
    cyl_search_collapse: '收合',
    cyl_search_expand: '展開',
    cyl_search_field: '搜尋',
    cyl_search_retry: '重試',
    cyl_search_stop: '停止',
    cyl_search_suggestions: '搜尋建議',
  },
};

// The iOS images that have no @2x file.
const UNSCALED = ['CYLSearchEmpty'];

/**
 * The images and localized strings of the package.
 */
export class CYLSearchResources {
  /**
   * The strings by language, then by key.
   */
  static get strings() { return STRINGS; }

  /**
   * The language of the strings for a BCP 47 tag: `en`, `ja`, `zh-Hans` or `zh-Hant`.
   */
  static language(tag) {
    const value = String(tag || '').toLowerCase();
    if (value.startsWith('ja')) return 'ja';
    if (!value.startsWith('zh')) return 'en';
    return /hant|tw|hk|mo/.test(value) ? 'zh-Hant' : 'zh-Hans';
  }

  /**
   * The text of `key` in the language of `tag`.
   */
  static localizedString(key, tag) {
    return STRINGS[CYLSearchResources.language(tag)][key];
  }

  /**
   * The URL of an image of the iOS core bundle, by its iOS name; the @2x file where there is one.
   */
  static imageNamed(name) {
    const file = UNSCALED.includes(name) ? `${name}.png` : `${name}@2x.png`;
    return new URL(`../images/${file}`, import.meta.url).href;
  }
}
