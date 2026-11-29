import { describe, expect, it, jest } from '@jest/globals';
import type * as Resources from '../CYLSearchResources';

function load(module: object | null): typeof Resources {
  let loaded: typeof Resources | undefined;
  jest.isolateModules(() => {
    jest.doMock('react-native', () => ({
      TurboModuleRegistry: { get: () => module },
    }));
    loaded = require('../CYLSearchResources') as typeof Resources;
  });
  return loaded!;
}

describe('CYLSearchResources', () => {
  it('goes through the native module', async () => {
    const calls: string[][] = [];
    const { CYLSearchResources } = load({
      localizedString: async (key: string, language: string) =>
        `${key}|${language}`,
      image: async (name: string) => (name === 'there' ? 'data:x' : ''),
      suggestionCache: async (...args: string[]) => {
        calls.push(args);
        return ['apple'];
      },
    });
    expect(await CYLSearchResources.localizedString('k')).toBe('k|');
    expect(await CYLSearchResources.localizedString('k', 'en')).toBe('k|en');
    expect(await CYLSearchResources.image('there')).toBe('data:x');
    expect(await CYLSearchResources.image('missing')).toBeNull();
    const store = CYLSearchResources.suggestionCache('userDefaults', 'screen')!;
    expect(await store.cachedQueries()).toEqual(['apple']);
    await store.addQuery('pear');
    await store.removeQuery('pear');
    await store.removeAllQueries();
    expect(calls).toEqual([
      ['userDefaults', 'screen', 'cachedQueries', ''],
      ['userDefaults', 'screen', 'addQuery', 'pear'],
      ['userDefaults', 'screen', 'removeQuery', 'pear'],
      ['userDefaults', 'screen', 'removeAllQueries', ''],
    ]);
    expect(CYLSearchResources.suggestionCache('none', 'screen')).toBeNull();
  });

  it('answers empty values without a native module', async () => {
    const { CYLSearchResources } = load(null);
    expect(await CYLSearchResources.localizedString('search.cancel')).toBe(
      'search.cancel'
    );
    expect(await CYLSearchResources.image('CYLSearchNoResults')).toBeNull();
    const store = CYLSearchResources.suggestionCache('database', 'screen')!;
    await store.addQuery('apple');
    expect(await store.cachedQueries()).toEqual([]);
  });

  it('runs the calls on a store of the app in order and pushes its list', async () => {
    const { cylSuggestionCacheSync } = load(null);
    let queries = ['old'];
    const store = {
      cachedQueries: () => [...queries],
      addQuery: async (query: string) => {
        await Promise.resolve();
        queries = [query, ...queries.filter((q) => q !== query)];
      },
      removeQuery: (query: string) => {
        queries = queries.filter((q) => q !== query);
      },
      removeAllQueries: () => {
        queries = [];
      },
    };
    const pushed: string[][] = [];
    const sync = cylSuggestionCacheSync((_cache, list) => pushed.push(list));
    sync(store);
    sync(store, 'addQuery', 'new');
    sync(store, 'removeQuery', 'old');
    await sync(store, 'removeAllQueries');
    expect(pushed).toEqual([['old'], ['new', 'old'], ['new'], []]);
  });
});
