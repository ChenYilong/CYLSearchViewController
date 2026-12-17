import { TurboModuleRegistry, type TurboModule } from 'react-native';

export interface Spec extends TurboModule {
  /**
   * The library's text of `key` in `language`, or in the app's language with "".
   */
  localizedString(key: string, language: string): Promise<string>;
  /**
   * An image of the library as a PNG data URI, or "" when it is missing.
   */
  image(name: string): Promise<string>;
  /**
   * The animation engines the app loaded (`CYLSearchIconEngines.available`).
   */
  availableSearchIconEngines(): Promise<Array<string>>;
  /**
   * Runs `call` ("cachedQueries", "addQuery", "removeQuery" or "removeAllQueries") on a built-in store and answers
   * its queries.
   */
  suggestionCache(
    policy: string,
    name: string,
    call: string,
    query: string
  ): Promise<Array<string>>;
}

// `get`, not `getEnforcing`: there is no iOS module so far, and importing the package must not throw there.
export default TurboModuleRegistry.get<Spec>('CylsearchResources');
