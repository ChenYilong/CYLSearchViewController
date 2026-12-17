import NativeResources from './NativeCylsearchResources';

/**
 * A store of submitted queries, newest first (`CYLSearchSuggestionCache`). Pass one as `CYLSearchView`'s
 * `suggestionCache` to keep the history of a page in a store of your own. The native page cannot wait for JavaScript, so
 * it lists a copy: after each call it makes, and when it gets the store, `cachedQueries` is read again and sent to it.
 * Android only so far.
 */
export interface CYLSearchSuggestionCache {
  /**
   * The cached queries, newest first.
   */
  cachedQueries(): string[] | Promise<string[]>;
  /**
   * Adds `query` at the front; an equal query already cached moves to the front instead of being repeated.
   */
  addQuery(query: string): void | Promise<void>;
  /**
   * Removes `query`.
   */
  removeQuery(query: string): void | Promise<void>;
  /**
   * Removes every cached query.
   */
  removeAllQueries(): void | Promise<void>;
}

/**
 * Where a built-in store keeps the queries (`CYLSearchSuggestionCachePolicy`).
 */
export type CYLSearchSuggestionCachePolicy =
  'none' | 'database' | 'userDefaults' | 'sandboxFile';

function builtInStore(
  policy: CYLSearchSuggestionCachePolicy,
  name: string
): CYLSearchSuggestionCache {
  const run = async (call: string, query = ''): Promise<string[]> =>
    (await NativeResources?.suggestionCache(policy, name, call, query)) ?? [];
  return {
    cachedQueries: () => run('cachedQueries'),
    addQuery: async (query) => {
      await run('addQuery', query);
    },
    removeQuery: async (query) => {
      await run('removeQuery', query);
    },
    removeAllQueries: async () => {
      await run('removeAllQueries');
    },
  };
}

/**
 * The images, strings and built-in history stores of the native search library (`CYLSearchResources`). Android only so
 * far: elsewhere a string answers its key, an image null and a store stays empty.
 */
export const CYLSearchResources = {
  /**
   * The built-in store that `policy` and `name` choose, for other screens: the history a search page with them lists.
   * Null for the policy "none" (`suggestionCache(policy:name:)`).
   */
  suggestionCache: (
    policy: CYLSearchSuggestionCachePolicy,
    name: string
  ): CYLSearchSuggestionCache | null =>
    policy === 'none' ? null : builtInStore(policy, name),
  /**
   * An image of the native library by its iOS name ("CYLSearchNoResults") as a data URI for `Image`; null when it is
   * missing (`image(named:)`).
   */
  image: async (name: string): Promise<string | null> =>
    (await NativeResources?.image(name)) || null,
  /**
   * The library's text of `key` in `language` (for example "zh-Hans"), or in the app's language without one; the key
   * itself when it is missing (`localizedString(forKey:)` and `localizedString(forKey:language:)`).
   */
  localizedString: async (key: string, language?: string): Promise<string> =>
    (await NativeResources?.localizedString(key, language ?? '')) ?? key,
};

/**
 * The animation engines that can play the animated search icon, by the type names of CYLAnimatedItem
 * (`CYLSearchIconEngines`). An engine is in the app when the app adds its animation library. Android only so far.
 */
export const CYLSearchIconEngines = {
  /**
   * The Lottie engine (a `.json` or `.lottie` file).
   */
  lottie: 'Lottie',
  /**
   * The GIF engine.
   */
  gif: 'GIF',
  /**
   * The Rive engine (`CYLSearchIcon.riv`: artboard `SEARCH`, state machine `SEARCH_Interactivity`, input `active`).
   */
  rive: 'Rive',
  /**
   * The PAG engine.
   */
  pag: 'PAG',
  /**
   * The SVGA engine.
   */
  svga: 'SVGA',
  /**
   * Every engine type, in the order the bar prefers one when the app names none and only one is in the build.
   */
  all: ['Lottie', 'GIF', 'Rive', 'PAG', 'SVGA'],
  /**
   * The engines the app loaded; GIF is decoded by the platform, so it is always in the list. Empty where the native half
   * is missing.
   */
  available: async (): Promise<string[]> =>
    (await NativeResources?.availableSearchIconEngines()) ?? [],
  /**
   * What the bar plays with: `preferred` when it is loaded; else the only engine besides GIF (GIF is built in, not a
   * loaded library, so it plays only when named); else null (none, or several and none named). This is
   * `resolvedSearchIconEngine`: pass the bar's `preferredSearchIconEngine` and `available()`.
   */
  resolve: (
    preferred: string | null | undefined,
    available: readonly string[]
  ): string | null => {
    if (preferred) {
      return (
        available.find((e) => e.toLowerCase() === preferred.toLowerCase()) ??
        null
      );
    }
    const loaded = available.filter((e) => e.toLowerCase() !== 'gif');
    return loaded.length === 1 ? loaded[0]! : null;
  },
};

/**
 * Runs the native page's calls on a store of the app one after the other and gives `push` its list after each one.
 */
export function cylSuggestionCacheSync(
  push: (cache: CYLSearchSuggestionCache, queries: string[]) => void
) {
  let queue: Promise<void> = Promise.resolve();
  return (
    cache: CYLSearchSuggestionCache,
    call?: string,
    query = ''
  ): Promise<void> => {
    queue = queue
      .then(async () => {
        if (call === 'addQuery') await cache.addQuery(query);
        else if (call === 'removeQuery') await cache.removeQuery(query);
        else if (call === 'removeAllQueries') await cache.removeAllQueries();
        push(cache, await cache.cachedQueries());
      })
      .catch((error: unknown) => console.error(error));
    return queue;
  };
}
