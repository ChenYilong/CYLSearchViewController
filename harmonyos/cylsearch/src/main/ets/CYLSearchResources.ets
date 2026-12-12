import { preferences, relationalStore } from '@kit.ArkData';
import { fileIo } from '@kit.CoreFileKit';
import { common } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';

// MARK: - Pure logic (begin): no ArkUI, no kit; harmonyos/scripts/host-logic-test.mjs runs it with Node.

/**
 * The cached queries after adding `query`: trimmed, moved to the front, at most `maximumCount` kept and at least one
 * (Android `CYLSearchSuggestionStore.addQuery`); unchanged for a blank query.
 */
function cylQueriesAdding(queries: string[], query: string, maximumCount: number): string[] {
  const text = query.trim();
  if (text.length === 0) {
    return queries.slice();
  }
  const result = queries.filter((value: string) => value !== text);
  result.unshift(text);
  return result.slice(0, Math.max(1, maximumCount));
}

/**
 * The media name of a library image: an iOS name ("CYLSearchMagnifier", "NoResults") in snake case with the
 * `cyl_search_` prefix ("cyl_search_magnifier"), as harmonyos/scripts/import-ios-resources.py names the copies; a
 * media name ("cyl_search_magnifier") as it is; "" for a blank name.
 */
function cylSearchMediaName(name: string): string {
  const trimmed = name.trim();
  if (trimmed.startsWith('cyl_')) {
    return trimmed;
  }
  const plain = trimmed.startsWith('CYLSearch') ? trimmed.substring('CYLSearch'.length) : trimmed;
  let snake = '';
  for (let i = 0; i < plain.length; i++) {
    const character = plain.charAt(i);
    if (i > 0 && character >= 'A' && character <= 'Z') {
      snake += '_';
    }
    snake += character.toLowerCase();
  }
  return snake.length === 0 ? '' : 'cyl_search_' + snake;
}

// MARK: - Pure logic (end)

const CYL_SUGGESTION_DATABASE: string = 'cyl_search_suggestions.db';
const CYL_SUGGESTION_TABLE: string = 'queries';
let cylSuggestionDatabasePromise: Promise<relationalStore.RdbStore> | undefined = undefined;
let cylSuggestionLastTime: number = 0;

/**
 * The shared suggestion database, opened once (Android `Helper`: the table `queries` with `cache`, `query` and `time`,
 * one row per cache and query).
 */
function cylSuggestionDatabase(context: common.Context): Promise<relationalStore.RdbStore> {
  if (cylSuggestionDatabasePromise === undefined) {
    const config: relationalStore.StoreConfig = {
      name: CYL_SUGGESTION_DATABASE,
      securityLevel: relationalStore.SecurityLevel.S1
    };
    let opening: Promise<relationalStore.RdbStore>;
    try {
      opening = relationalStore.getRdbStore(context.getApplicationContext(), config);
    } catch (error) {
      return Promise.reject(error);
    }
    cylSuggestionDatabasePromise = opening.then(async (store: relationalStore.RdbStore) => {
      await store.executeSql(`CREATE TABLE IF NOT EXISTS ${CYL_SUGGESTION_TABLE} (cache TEXT NOT NULL, ` +
        'query TEXT NOT NULL, time REAL NOT NULL, PRIMARY KEY (cache, query))');
      return store;
    });
    cylSuggestionDatabasePromise.catch(() => {
      // Opened again next time.
      cylSuggestionDatabasePromise = undefined;
    });
  }
  return cylSuggestionDatabasePromise;
}

/**
 * Milliseconds since 1970, strictly increasing, so queries added in the same millisecond keep their order (Android
 * `nextTime`).
 */
function cylSuggestionNextTime(): number {
  cylSuggestionLastTime = Math.max(Date.now(), cylSuggestionLastTime + 1);
  return cylSuggestionLastTime;
}

/**
 * Where the suggestion cache keeps the submitted queries (iOS `CYLSearchSuggestionCachePolicy`).
 */
export enum CYLSearchSuggestionCachePolicy {
  /**
   * No cache.
   */
  none = 0,
  /**
   * A database (the default): the SQLite table `queries` of `cyl_search_suggestions.db` (`relationalStore`), one row
   * per cache and query, as on Android.
   */
  database = 1,
  /**
   * The app's shared preferences (iOS user defaults).
   */
  userDefaults = 2,
  /**
   * A JSON file in the app's files directory.
   */
  sandboxFile = 3
}

/**
 * A suggestion cache (iOS `CYLSearchSuggestionCache`): implement it to keep the queries elsewhere.
 */
export interface CYLSearchSuggestionCache {
  /**
   * The cached queries, newest first.
   */
  cachedQueries(): string[];
  /**
   * Adds a query, or moves it to the front.
   */
  addQuery(query: string): void;
  /**
   * Removes a query.
   */
  removeQuery(query: string): void;
  /**
   * Removes every query.
   */
  removeAllQueries(): void;
}

/**
 * A listener of the history signal (iOS `CYLSearchSuggestionStore.didChangeNotification`). `cache` is read when the
 * signal arrives, so a view follows the cache it has by then.
 */
class CYLSearchHistoryListener {
  readonly cache: () => CYLSearchSuggestionCache | undefined;
  readonly changed: () => void;
  readonly isAlive: () => boolean;

  constructor(cache: () => CYLSearchSuggestionCache | undefined, changed: () => void, isAlive: () => boolean) {
    this.cache = cache;
    this.changed = changed;
    this.isAlive = isAlive;
  }
}

const cylSearchHistoryListeners: CYLSearchHistoryListener[] = [];

/**
 * Whether two caches are one history: the same object, or two built-in stores of one policy and name (a new store is
 * made for each `suggestionCache` call, as iOS `cache(policy:name:)` does).
 */
function cylSearchSameHistory(first: CYLSearchSuggestionCache, second: CYLSearchSuggestionCache): boolean {
  if (first === second) {
    return true;
  }
  if (first instanceof CYLSearchSuggestionStore && second instanceof CYLSearchSuggestionStore) {
    return first.policy === second.policy && first.name === second.name;
  }
  return false;
}

/**
 * Tells every listener whose cache is this history that it changed.
 */
function cylSearchAnnounceHistory(cache: CYLSearchSuggestionCache): void {
  cylSearchHistoryListeners.slice().forEach((listener: CYLSearchHistoryListener) => {
    if (!listener.isAlive()) {
      // The view that listened is gone: forget the listener.
      cylSearchHistoryListeners.splice(cylSearchHistoryListeners.indexOf(listener), 1);
      return;
    }
    const own = listener.cache();
    if (own !== undefined && cylSearchSameHistory(own, cache)) {
      listener.changed();
    }
  });
}

/**
 * The built-in caches (was the public `CYLSearchSuggestionStore`): one per policy and name, newest first, at most
 * `maximumCount` queries. Private: `CYLSearchView.suggestionCachePolicy` / `suggestionCacheName` create it through
 * `CYLSearchResources.suggestionCache`.
 */
class CYLSearchSuggestionStore implements CYLSearchSuggestionCache {
  /**
   * Where the queries are kept.
   */
  readonly policy: CYLSearchSuggestionCachePolicy;
  /**
   * The cache's name: two views with the same policy and name share their queries.
   */
  readonly name: string;
  /**
   * The most queries kept. 20 by default.
   */
  maximumCount: number = 20;
  /**
   * Called when the database policy has read the stored queries, which happens after the cache is made; the
   * search view shows them then. Other policies read at once and never call it.
   */
  onLoad: (() => void) | undefined = undefined;
  private context: common.Context;
  private memory: string[] = [];
  private loaded: boolean = false;
  private pending: Promise<void> = Promise.resolve();
  private queued: number = 0;

  /**
   * A cache for a policy and a name (iOS `-initWithPolicy:name:`); the context gives the app's storage.
   */
  constructor(context: common.Context, policy: CYLSearchSuggestionCachePolicy, name: string) {
    this.context = context;
    this.policy = policy;
    // An empty name is the default cache, as on Android.
    this.name = name.length > 0 ? name : 'CYLSearchView';
    if (policy === CYLSearchSuggestionCachePolicy.database) {
      this.enqueue(async (store: relationalStore.RdbStore) => {
        // The table is read after the last queued change (see `enqueue`), so changes asked for before this first
        // read are kept.
        await this.importPreferences(store);
        this.loaded = true;
      });
    }
  }

  /**
   * Whether the stored queries have been read. Always true except for the database policy before its first read.
   */
  get isLoaded(): boolean {
    return this.policy !== CYLSearchSuggestionCachePolicy.database || this.loaded;
  }

  /**
   * Resolves once every change made so far is stored (the database policy writes in order, in the background).
   */
  whenStored(): Promise<void> {
    return this.pending;
  }

  // Database operations run one after another, in the order they were asked for.
  private enqueue(operation: (store: relationalStore.RdbStore) => Promise<void>): void {
    this.queued++;
    this.pending = this.pending
      .then(() => cylSuggestionDatabase(this.context))
      .then(async (store: relationalStore.RdbStore) => {
        await operation(store);
        // After the last queued change, the memory mirrors the table again and the search view is told.
        if (this.queued === 1) {
          const before = JSON.stringify(this.memory);
          await this.reload(store);
          if (this.loaded && JSON.stringify(this.memory) !== before) {
            this.onLoad?.();
          }
        }
      })
      .catch(() => {
        // The queries stay in memory for this run.
      })
      .finally(() => {
        this.queued--;
      });
  }

  private async reload(store: relationalStore.RdbStore): Promise<void> {
    const queries: string[] = [];
    let result: relationalStore.ResultSet | undefined = undefined;
    try {
      result = await store.querySql(`SELECT query FROM ${CYL_SUGGESTION_TABLE} WHERE cache = ? ORDER BY time DESC`,
        [this.name]);
      while (result.goToNextRow()) {
        queries.push(result.getString(0));
      }
      result.close();
    } catch (error) {
      // The memory keeps what this run knows.
      try {
        result?.close();
      } catch (closeError) {
        // Already closed.
      }
      return;
    }
    this.memory = queries;
  }

  // Queries kept by the earlier preferences-based database policy move into the table once.
  private async importPreferences(store: relationalStore.RdbStore): Promise<void> {
    try {
      const old = preferences.getPreferencesSync(this.context, { name: `CYLSearchSuggestions_${this.name}` });
      const queries = CYLSearchSuggestionStore.parse(old.getSync(this.name, '[]') as string);
      if (queries.length === 0) {
        return;
      }
      for (let index = queries.length - 1; index >= 0; index--) {
        await store.executeSql(`INSERT OR IGNORE INTO ${CYL_SUGGESTION_TABLE} (cache, query, time) VALUES (?, ?, ?)`,
          [this.name, queries[index], cylSuggestionNextTime()]);
      }
      old.deleteSync(this.name);
      await old.flush();
    } catch (error) {
      // Nothing to import.
    }
  }

  /**
   * A cache for a policy, or undefined for `none` (iOS `+cacheWithPolicy:name:`).
   */
  static cache(context: common.Context, policy: CYLSearchSuggestionCachePolicy,
    name: string): CYLSearchSuggestionStore | undefined {
    return policy === CYLSearchSuggestionCachePolicy.none ? undefined :
      new CYLSearchSuggestionStore(context, policy, name);
  }

  cachedQueries(): string[] {
    return this.read();
  }

  addQuery(query: string): void {
    const text = query.trim();
    if (text.length === 0) {
      return;
    }
    // At least one query is kept (Android `maxOf(1, maximumCount)`).
    const limit = Math.max(1, this.maximumCount);
    this.write(cylQueriesAdding(this.read(), text, limit));
    cylSearchAnnounceHistory(this);
    if (this.policy === CYLSearchSuggestionCachePolicy.database) {
      const time = cylSuggestionNextTime();
      this.enqueue(async (store: relationalStore.RdbStore) => {
        await store.executeSql(`INSERT OR REPLACE INTO ${CYL_SUGGESTION_TABLE} (cache, query, time) VALUES (?, ?, ?)`,
          [this.name, text, time]);
        await store.executeSql(`DELETE FROM ${CYL_SUGGESTION_TABLE} WHERE cache = ? AND query NOT IN (SELECT query ` +
          `FROM ${CYL_SUGGESTION_TABLE} WHERE cache = ? ORDER BY time DESC LIMIT ${limit})`, [this.name, this.name]);
      });
    }
  }

  removeQuery(query: string): void {
    this.write(this.read().filter((value: string) => value !== query));
    cylSearchAnnounceHistory(this);
    if (this.policy === CYLSearchSuggestionCachePolicy.database) {
      this.enqueue(async (store: relationalStore.RdbStore) => {
        await store.executeSql(`DELETE FROM ${CYL_SUGGESTION_TABLE} WHERE cache = ? AND query = ?`, [this.name, query]);
      });
    }
  }

  removeAllQueries(): void {
    this.write([]);
    cylSearchAnnounceHistory(this);
    if (this.policy === CYLSearchSuggestionCachePolicy.database) {
      this.enqueue(async (store: relationalStore.RdbStore) => {
        await store.executeSql(`DELETE FROM ${CYL_SUGGESTION_TABLE} WHERE cache = ?`, [this.name]);
      });
    }
  }

  private store(): preferences.Preferences | undefined {
    try {
      return preferences.getPreferencesSync(this.context, { name: 'CYLSearchSuggestionDefaults' });
    } catch (error) {
      return undefined;
    }
  }

  private filePath(): string {
    // The name is made safe for a file name, as on Android.
    const safe = this.name.replace(new RegExp('[^A-Za-z0-9]', 'g'), '_');
    return `${this.context.filesDir}/CYLSearchSuggestions_${safe}.json`;
  }

  private read(): string[] {
    try {
      if (this.policy === CYLSearchSuggestionCachePolicy.sandboxFile) {
        if (!fileIo.accessSync(this.filePath())) {
          return [];
        }
        return CYLSearchSuggestionStore.parse(fileIo.readTextSync(this.filePath()));
      }
      if (this.policy === CYLSearchSuggestionCachePolicy.none) {
        return [];
      }
      if (this.policy === CYLSearchSuggestionCachePolicy.database) {
        // The table is read in the background; the queries are mirrored in memory.
        return this.memory.slice();
      }
      return CYLSearchSuggestionStore.parse((this.store()?.getSync(this.name, '[]') ?? '[]') as string);
    } catch (error) {
      return this.memory;
    }
  }

  private write(queries: string[]): void {
    this.memory = queries;
    try {
      const text = JSON.stringify(queries);
      if (this.policy === CYLSearchSuggestionCachePolicy.sandboxFile) {
        const file = fileIo.openSync(this.filePath(),
          fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.CREATE | fileIo.OpenMode.TRUNC);
        fileIo.writeSync(file.fd, text);
        fileIo.closeSync(file);
      } else if (this.policy === CYLSearchSuggestionCachePolicy.userDefaults) {
        const store = this.store();
        store?.putSync(this.name, text);
        store?.flush();
      }
    } catch (error) {
      // The queries stay in memory for this run.
    }
  }

  private static parse(text: string): string[] {
    const values = JSON.parse(text) as Object[];
    const queries: string[] = [];
    if (Array.isArray(values)) {
      values.forEach((value: Object) => {
        if (typeof value === 'string') {
          queries.push(value as string);
        }
      });
    }
    return queries;
  }
}

/**
 * A `CYLSearchSuggestionCache` for a store that cannot answer at once, such as one written in Dart or JavaScript (iOS
 * `CYLSearchMirroredSuggestionCache`): it keeps a copy of the queries, which the list reads, and reports every change to
 * `onChange` (the call name `addQuery`, `removeQuery` or `removeAllQueries`, and the query). The store then sends its own
 * list back with `replace`. Give it to a view with `CYLSearchView.useMirroredSuggestionCache`.
 */
export class CYLSearchMirroredSuggestionCache implements CYLSearchSuggestionCache {
  private queries: string[] = [];
  private readonly onChange: (call: string, query: string | undefined) => void;

  /**
   * Makes an empty copy that reports each change to `onChange` (iOS `init(onChange:)`).
   */
  constructor(onChange: (call: string, query: string | undefined) => void) {
    this.onChange = onChange;
  }

  /**
   * The copy of the queries, newest first (iOS `cachedQueries()`).
   */
  cachedQueries(): string[] {
    return this.queries.slice();
  }

  /**
   * Adds the trimmed `query` at the front, without repeating it, and reports `addQuery`; empty text is ignored (iOS
   * `addQuery(_:)`).
   */
  addQuery(query: string): void {
    const trimmed = query.trim();
    if (trimmed.length === 0) {
      return;
    }
    this.queries = cylQueriesAdding(this.queries, trimmed, Number.MAX_SAFE_INTEGER);
    this.onChange('addQuery', trimmed);
  }

  /**
   * Removes `query` from the copy and reports `removeQuery` (iOS `removeQuery(_:)`).
   */
  removeQuery(query: string): void {
    this.queries = this.queries.filter((value: string) => value !== query);
    this.onChange('removeQuery', query);
  }

  /**
   * Empties the copy and reports `removeAllQueries` (iOS `removeAllQueries()`).
   */
  removeAllQueries(): void {
    this.queries = [];
    this.onChange('removeAllQueries', undefined);
  }

  /**
   * Takes the list of the store behind this one, newest first, and tells the screens that show it to list it again,
   * also when it equals the copy (a change made through this cache reaches them only this way; iOS `replace(_:)`).
   */
  replace(queries: string[]): void {
    this.queries = queries.slice();
    cylSearchAnnounceHistory(this);
  }
}

/**
 * The library's image files (resources/base/media, copied from the iOS bundle by harmonyos/scripts/import-ios-resources.py)
 * by media name. `$r` takes a literal only, so every file has its own line; host-logic-test.mjs checks the list against the
 * folder.
 */
const CYL_SEARCH_MEDIA: Record<string, Resource> = {
  'cyl_search_battery_alert': $r('app.media.cyl_search_battery_alert'),
  'cyl_search_blocked': $r('app.media.cyl_search_blocked'),
  'cyl_search_bluetooth_disabled': $r('app.media.cyl_search_bluetooth_disabled'),
  'cyl_search_broken_image': $r('app.media.cyl_search_broken_image'),
  'cyl_search_camera_viewfinder': $r('app.media.cyl_search_camera_viewfinder'),
  'cyl_search_cloud_off': $r('app.media.cyl_search_cloud_off'),
  'cyl_search_download_off': $r('app.media.cyl_search_download_off'),
  'cyl_search_empty': $r('app.media.cyl_search_empty'),
  'cyl_search_empty_cart': $r('app.media.cyl_search_empty_cart'),
  'cyl_search_error': $r('app.media.cyl_search_error'),
  'cyl_search_error_outline': $r('app.media.cyl_search_error_outline'),
  'cyl_search_event_busy': $r('app.media.cyl_search_event_busy'),
  'cyl_search_favorite': $r('app.media.cyl_search_favorite'),
  'cyl_search_folder_off': $r('app.media.cyl_search_folder_off'),
  'cyl_search_folder_open': $r('app.media.cyl_search_folder_open'),
  'cyl_search_group_off': $r('app.media.cyl_search_group_off'),
  'cyl_search_help': $r('app.media.cyl_search_help'),
  'cyl_search_hourglass': $r('app.media.cyl_search_hourglass'),
  'cyl_search_image_unavailable': $r('app.media.cyl_search_image_unavailable'),
  'cyl_search_inbox': $r('app.media.cyl_search_inbox'),
  'cyl_search_location_off': $r('app.media.cyl_search_location_off'),
  'cyl_search_locked': $r('app.media.cyl_search_locked'),
  'cyl_search_magnifier': $r('app.media.cyl_search_magnifier'),
  'cyl_search_music_off': $r('app.media.cyl_search_music_off'),
  'cyl_search_network_locked': $r('app.media.cyl_search_network_locked'),
  'cyl_search_no_internet': $r('app.media.cyl_search_no_internet'),
  'cyl_search_no_results': $r('app.media.cyl_search_no_results'),
  'cyl_search_person_off': $r('app.media.cyl_search_person_off'),
  'cyl_search_phone_disabled': $r('app.media.cyl_search_phone_disabled'),
  'cyl_search_photo_library': $r('app.media.cyl_search_photo_library'),
  'cyl_search_public_off': $r('app.media.cyl_search_public_off'),
  'cyl_search_report_problem': $r('app.media.cyl_search_report_problem'),
  'cyl_search_search_off': $r('app.media.cyl_search_search_off'),
  'cyl_search_signal_wifi_off': $r('app.media.cyl_search_signal_wifi_off'),
  'cyl_search_sync_disabled': $r('app.media.cyl_search_sync_disabled'),
  'cyl_search_sync_problem': $r('app.media.cyl_search_sync_problem'),
  'cyl_search_unknown_device': $r('app.media.cyl_search_unknown_device'),
  'cyl_search_upload_off': $r('app.media.cyl_search_upload_off'),
  'cyl_search_video_off': $r('app.media.cyl_search_video_off'),
  'cyl_search_visibility_off': $r('app.media.cyl_search_visibility_off'),
  'cyl_search_warning': $r('app.media.cyl_search_warning'),
  'cyl_search_wifi_off': $r('app.media.cyl_search_wifi_off'),
  'cyl_search_wrong_location': $r('app.media.cyl_search_wrong_location')
};

/**
 * Images and localized strings of the library's resources (iOS `CYLSearchResources`, the resource bundle of the pod).
 */
export class CYLSearchResources {
  /**
   * The name of the module that holds the resources (iOS `resourceBundle`).
   */
  static readonly resourceBundle: string = 'cylsearch';

  /**
   * The name of the signal that a built-in history store changed, whoever changed it (iOS
   * `historyDidChangeNotification`); `observeHistory` is the listener API that delivers it.
   */
  static readonly historyDidChangeNotification: string = 'CYLSearchSuggestionStoreDidChange';

  /**
   * An image of this library by its iOS name ("CYLSearchNoResults", "CYLSearchMagnifier": a media file, for `Image`), or a
   * built-in symbol by its short name (`camera`, `mic`, `search`, `back`, `clear`, `submit`, `trash`, `refresh`: a system
   * symbol, for `SymbolGlyph`); undefined (logged) when there is none (iOS `+imageNamed:`, Android `imageNamed`).
   */
  static imageNamed(name: string): Resource | undefined {
    const media: Resource | undefined = name.startsWith('CYLSearch') ? CYL_SEARCH_MEDIA[cylSearchMediaName(name)] : undefined;
    if (media !== undefined) {
      return media;
    }
    const symbol = CYLSearchResources.symbolNamed(name);
    if (symbol === undefined) {
      hilog.warn(0x0000, 'CYLSearchViewController', 'resource image %{public}s not found.', name);
    }
    return symbol;
  }

  /** The system symbol of a short built-in name, or undefined. */
  private static symbolNamed(name: string): Resource | undefined {
    if (name === 'camera') {
      return $r('sys.symbol.camera');
    }
    if (name === 'mic') {
      return $r('sys.symbol.mic');
    }
    if (name === 'search') {
      return $r('sys.symbol.magnifyingglass');
    }
    if (name === 'back') {
      return $r('sys.symbol.chevron_backward');
    }
    if (name === 'clear') {
      return $r('sys.symbol.xmark_circle_fill');
    }
    if (name === 'submit') {
      return $r('sys.symbol.arrow_right');
    }
    if (name === 'trash') {
      return $r('sys.symbol.trash');
    }
    if (name === 'refresh') {
      return $r('sys.symbol.arrow_clockwise');
    }
    return undefined;
  }

  /**
   * The library image `name` as PNG bytes, for a host that sends plain values (iOS `imagePNGData(named:)`, the Flutter and
   * React Native packages): the iOS name ("CYLSearchMagnifier") or the media name ("cyl_search_magnifier") of an image of
   * the library's resources, which ship as PNG files, so their bytes are returned as they are; undefined when it is
   * missing or empty.
   */
  static imagePNGData(context: common.Context, name: string): Uint8Array | undefined {
    const media = cylSearchMediaName(name);
    if (media.length === 0) {
      return undefined;
    }
    try {
      const data = context.resourceManager.getMediaByNameSync(media);
      return data.length > 0 ? data : undefined;
    } catch (error) {
      return undefined;
    }
  }

  /**
   * The text of `key` ("search.cancel") in the language the app shows, or in `language` ("zh-Hans") when given; the
   * key itself when it is missing (iOS `+localizedStringForKey:` and `+localizedStringForKey:language:`).
   */
  static localizedString(context: common.Context, key: string, language?: string): string {
    const name = 'cyl_' + key.replace(new RegExp('\\.', 'g'), '_');
    try {
      if (language === undefined || language.length === 0) {
        return context.resourceManager.getStringByNameSync(name);
      }
      const configuration = context.resourceManager.getOverrideConfiguration();
      configuration.locale = language;
      return context.resourceManager.getOverrideResourceManager(configuration).getStringByNameSync(name);
    } catch (error) {
      return key;
    }
  }

  /**
   * Calls `changed` whenever the history that `cache()` returns changes (iOS `historyDidChangeNotification`, one signal
   * for every view of one policy and name); the returned function stops listening, and a listener whose `isAlive` says
   * false is dropped by the next signal.
   */
  static observeHistory(cache: () => CYLSearchSuggestionCache | undefined, changed: () => void,
    isAlive: () => boolean = () => true): () => void {
    const listener = new CYLSearchHistoryListener(cache, changed, isAlive);
    cylSearchHistoryListeners.push(listener);
    return () => {
      const index = cylSearchHistoryListeners.indexOf(listener);
      if (index >= 0) {
        cylSearchHistoryListeners.splice(index, 1);
      }
    };
  }

  /**
   * Announces that a cache of your own changed (iOS `announceChange(of:)`); the built-in caches announce their own
   * changes, so this does nothing for them. `CYLSearchView` calls it after a submitted query and after a clear.
   */
  static announceHistoryChange(cache: CYLSearchSuggestionCache | undefined): void {
    if (cache === undefined || cache instanceof CYLSearchSuggestionStore) {
      return;
    }
    cylSearchAnnounceHistory(cache);
  }

  /**
   * The built-in suggestion cache of a policy and a name, or undefined for `none` (iOS: the default store that
   * `CYLSearchView.suggestionCachePolicy` creates). `onLoad` runs when the database policy has read the stored queries
   * in the background; the other policies read at once and never call it.
   */
  static suggestionCache(context: common.Context, policy: CYLSearchSuggestionCachePolicy, name: string,
    onLoad?: () => void): CYLSearchSuggestionCache | undefined {
    const store = CYLSearchSuggestionStore.cache(context, policy, name);
    if (store !== undefined) {
      store.onLoad = onLoad;
    }
    return store;
  }
}
