import { describe, expect, it } from '@jest/globals';
import { cylSearchLoadErrorTexts } from '../CYLSearchLoadErrorTexts';

describe('load error page texts', () => {
  it('follows the language tag', () => {
    const retry = (tag: string) => cylSearchLoadErrorTexts(tag).retry;
    expect(['en-US', 'ja-JP', 'zh-CN', 'zh-Hans-TW'].map(retry)).toEqual([
      'Retry',
      '再試行',
      '重试',
      '重试',
    ]);
    expect(['zh-TW', 'zh-HK', 'zh-Hant', 'fr-FR'].map(retry)).toEqual([
      '重試',
      '重試',
      '重試',
      'Retry',
    ]);
  });
});
