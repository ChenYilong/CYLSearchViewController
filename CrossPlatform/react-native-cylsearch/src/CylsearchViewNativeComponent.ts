import type * as React from 'react';
import {
  codegenNativeCommands,
  codegenNativeComponent,
  type CodegenTypes,
  type HostComponent,
  type ViewProps,
} from 'react-native';

type TextEvent = Readonly<{
  text: string;
}>;

type SuggestionSelectEvent = Readonly<{
  suggestion: string;
  index: CodegenTypes.Int32;
}>;

type CloseEvent = Readonly<{}>;

type ResultSelectEvent = Readonly<{
  result: string;
  index: CodegenTypes.Int32;
}>;

type RefreshEvent = Readonly<{}>;

type PlainEvent = Readonly<{}>;

type FocusEvent = Readonly<{
  focused: boolean;
}>;

type SearchPageEvent = Readonly<{
  barBottom: CodegenTypes.Double;
  listsContent: boolean;
  historyJSON: string;
}>;

type SuggestionCacheCallEvent = Readonly<{
  call: string;
  query: string;
}>;

type SearchViewStateEvent = Readonly<{
  requestId: CodegenTypes.Int32;
  stateJSON: string;
}>;

export interface NativeProps extends ViewProps {
  /**
   * The suggestions to filter as the text changes (iOS `suggestions`).
   */
  suggestions?: ReadonlyArray<string>;
  /**
   * "tags" (CollectionViewClassifyMenu's tag list, the default) or "list" (one row each).
   */
  suggestionStyle?: string;
  /**
   * The search bar's placeholder.
   */
  placeholder?: string;
  /**
   * The query to start with.
   */
  query?: string;
  /**
   * Lists every suggestion while the query is empty.
   */
  showsSuggestionsForEmptyQuery?: boolean;
  /**
   * Submits a suggestion as soon as it is tapped.
   */
  submitsOnSuggestionSelection?: boolean;
  /**
   * Shows CYLTableViewPlaceHolder's placeholder while a query matches nothing.
   */
  showsEmptyResultsPlaceholder?: boolean;
  /**
   * Shows the reserved "Text that you copied" tag while the clipboard holds text (Android core). Default false.
   */
  showsCopiedTextTag?: boolean;
  /**
   * "noSearchResults" or "noContent".
   */
  emptyResultsScenario?: string;
  /**
   * Where submitted queries are cached: "none", "database" (default), "userDefaults" or "sandboxFile".
   */
  suggestionCachePolicy?: string;
  /**
   * Separates the caches of different search pages.
   */
  suggestionCacheName?: string;
  /**
   * Focuses the field when the page opens (the keyboard rises); false waits for a tap.
   */
  focusesSearchFieldOnShow?: CodegenTypes.WithDefault<boolean, true>;
  /**
   * Shows the header above the cached queries (the title and the trash button); false takes it away, for a page that
   * clears the history with its own control (iOS `showsSuggestionCacheHeader`).
   */
  showsSuggestionCacheHeader?: CodegenTypes.WithDefault<boolean, true>;
  /**
   * The tag suggestions' fold control: "none", "inline" (default), "bottom", "topTrailing" or "topLeading".
   */
  suggestionsFoldControlPosition?: string;
  /**
   * What it shows: "icon" (default), "title" or "iconAndTitle".
   */
  suggestionsFoldControlContent?: string;
  /**
   * The rows of tag suggestions shown while folded; 0 shows every row.
   */
  suggestionsFoldedRowCount?: CodegenTypes.WithDefault<CodegenTypes.Int32, 2>;
  /**
   * "light" or "dark": the native view follows the app's color scheme.
   */
  colorScheme?: string;
  /**
   * The results of the current query (the core's `resultsDataSource`): listed under the bar instead of the
   * suggestions while the query is not empty. Update them in `onTextChange` / `onSubmit`.
   */
  results?: ReadonlyArray<string>;
  /**
   * Lists `results` (sets the core's `resultsDataSource`); false keeps the suggestions only.
   */
  showsResults?: boolean;
  /**
   * The first match of the text in each result is drawn in `resultMatchHighlightColor` (the tint color by default), case and
   * diacritic insensitive (`highlightsResultMatches`).
   */
  highlightsResultMatches?: boolean;
  resultMatchHighlightColor?: string;
  /**
   * Adds pull-to-refresh to the results list (the core's `refreshHandler`, CYLTableViewPlaceHolder's header).
   */
  refreshEnabled?: boolean;
  /**
   * Where a pull of the results list may start (the core's `setRefreshHandler` with a `triggerMode`): `onEdge` only a drag
   * that started at the top, `anywhere` (the default) also one that reaches the top.
   */
  refreshTriggerMode?: string;
  /**
   * True starts the refresh indicator (`beginRefreshing`), false stops it (`endRefreshing`); set it to false on
   * every completion path of `onRefresh`.
   */
  refreshing?: boolean;
  onTextChange?: CodegenTypes.DirectEventHandler<TextEvent>;
  onSubmit?: CodegenTypes.DirectEventHandler<TextEvent>;
  onSuggestionSelect?: CodegenTypes.DirectEventHandler<SuggestionSelectEvent>;
  /**
   * The back arrow or Cancel closed the search: pop the screen here.
   */
  onClose?: CodegenTypes.DirectEventHandler<CloseEvent>;
  /**
   * A row of the results list was tapped (`searchView:didSelectResult:`).
   */
  onSelectResult?: CodegenTypes.DirectEventHandler<ResultSelectEvent>;
  /**
   * The person pulled the results list: refresh `results`, then set `refreshing` to false.
   */
  onRefresh?: CodegenTypes.DirectEventHandler<RefreshEvent>;
  /**
   * The optional settings as JSON (`CYLSearchViewSettings`). iOS reads the address page's ones only.
   */
  settingsJSON?: string;
  /**
   * The app has its own history store: the page lists the copy that `setCachedQueries` sends.
   */
  ownsSuggestionCache?: boolean;
  /**
   * A call the page made on that store: "addQuery", "removeQuery" or "removeAllQueries".
   */
  onSuggestionCacheCall?: CodegenTypes.DirectEventHandler<SuggestionCacheCallEvent>;
  /**
   * The back arrow calls `onNavigationButtonTap` and leaves the search open.
   */
  handlesNavigationButton?: boolean;
  /**
   * Sends `onSearchPageChange`.
   */
  reportsPage?: boolean;
  /**
   * The bar's bottom edge, whether anything is listed under it, or the submitted queries changed.
   */
  onSearchPageChange?: CodegenTypes.DirectEventHandler<SearchPageEvent>;
  /**
   * The answer to the `requestState` and `closeSearch` commands.
   */
  onSearchViewState?: CodegenTypes.DirectEventHandler<SearchViewStateEvent>;
  /**
   * The button of `showEmptyView` was tapped.
   */
  onEmptyViewButtonPress?: CodegenTypes.DirectEventHandler<PlainEvent>;
  /**
   * A placeholder of `showEmptyView` is about to show; it reports only.
   */
  onWillShowEmptyView?: CodegenTypes.DirectEventHandler<PlainEvent>;
  /**
   * The field started or stopped editing.
   */
  onFocusChange?: CodegenTypes.DirectEventHandler<FocusEvent>;
  /**
   * The voice button was tapped.
   */
  onVoiceButtonTap?: CodegenTypes.DirectEventHandler<PlainEvent>;
  /**
   * The back arrow was tapped; with it the search stays open.
   */
  onNavigationButtonTap?: CodegenTypes.DirectEventHandler<PlainEvent>;
}

export default codegenNativeComponent<NativeProps>(
  'CylsearchView'
) as HostComponent<NativeProps>;

interface NativeCommands {
  /**
   * Opens or closes the search (`setActive(_:animated:)`).
   */
  setActive: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>,
    active: boolean,
    animated: boolean
  ) => void;
  /**
   * Closes the search and answers with `onSearchViewState` once it is hidden.
   */
  closeSearch: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>,
    animated: boolean,
    requestId: CodegenTypes.Int32
  ) => void;
  /**
   * Lists the suggestions that match the query.
   */
  showSuggestions: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>
  ) => void;
  /**
   * Hides the suggestions.
   */
  dismissSuggestions: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>
  ) => void;
  /**
   * Shows the empty view of the JSON values.
   */
  showEmptyView: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>,
    valuesJSON: string
  ) => void;
  /**
   * Removes that empty view.
   */
  hideEmptyView: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>
  ) => void;
  /**
   * Adds a query at the front of the page's cache.
   */
  addQuery: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>,
    query: string
  ) => void;
  /**
   * Removes a query from the page's cache.
   */
  removeQuery: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>,
    query: string
  ) => void;
  /**
   * Clears the page's cache.
   */
  clearHistory: (viewRef: React.ElementRef<HostComponent<NativeProps>>) => void;
  /**
   * Gives the page the queries of the app's own store, newest first, as a JSON array.
   */
  setCachedQueries: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>,
    queriesJSON: string
  ) => void;
  /**
   * Asks what the page shows; answered with `onSearchViewState`.
   */
  requestState: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>,
    requestId: CodegenTypes.Int32
  ) => void;
}

export const Commands = codegenNativeCommands<NativeCommands>({
  supportedCommands: [
    'setActive',
    'closeSearch',
    'showSuggestions',
    'dismissSuggestions',
    'addQuery',
    'removeQuery',
    'clearHistory',
    'showEmptyView',
    'hideEmptyView',
    'setCachedQueries',
    'requestState',
  ],
});
