// The localization file of the load error page: the default texts of `CYLSearchLoadErrorPage`, by language.
const texts = {
  'en': { message: 'The page could not be loaded.', retry: 'Retry' },
  'ja': { message: 'ページを読み込めませんでした。', retry: '再試行' },
  'zh-Hans': { message: '页面无法加载。', retry: '重试' },
  'zh-Hant': { message: '無法載入頁面。', retry: '重試' },
};

/** The texts for a language tag ("zh-TW", "ja-JP"): Traditional Chinese for Hant, TW, HK and MO, English for an unknown language. */
export function cylSearchLoadErrorTexts(tag: string) {
  const [language, ...rest] = tag.replaceAll('_', '-').split('-');
  if (language === 'zh') {
    const traditional =
      rest.includes('Hant') ||
      (!rest.includes('Hans') &&
        rest.some((part) => ['TW', 'HK', 'MO'].includes(part)));
    return traditional ? texts['zh-Hant'] : texts['zh-Hans'];
  }
  return language === 'ja' ? texts.ja : texts.en;
}

/**
 * The device's language tag; "en" where the runtime has no `Intl`. On iOS the languages the app declares decide which
 * language is used.
 */
export function cylSearchDeviceLanguage(): string {
  try {
    return Intl.DateTimeFormat().resolvedOptions().locale;
  } catch {
    return 'en';
  }
}
