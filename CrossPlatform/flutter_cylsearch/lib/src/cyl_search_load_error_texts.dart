// The localization file of the load error page: the default texts of `CYLSearchLoadErrorPage`, by language.
const Map<String, ({String message, String retry})> cylSearchLoadErrorTexts = {
  'en': (message: 'The page could not be loaded.', retry: 'Retry'),
  'ja': (message: 'ページを読み込めませんでした。', retry: '再試行'),
  'zh-Hans': (message: '页面无法加载。', retry: '重试'),
  'zh-Hant': (message: '無法載入頁面。', retry: '重試'),
};

/// The texts for a device language: Traditional Chinese for Hant, TW, HK and MO, English for an unknown language.
({String message, String retry}) cylSearchLoadErrorTextsFor(String language, String? script, String? country) {
  var key = language;
  if (language == 'zh') {
    final traditional = script == 'Hant' || (script == null && const ['TW', 'HK', 'MO'].contains(country));
    key = traditional ? 'zh-Hant' : 'zh-Hans';
  }
  return cylSearchLoadErrorTexts[key] ?? cylSearchLoadErrorTexts['en']!;
}
