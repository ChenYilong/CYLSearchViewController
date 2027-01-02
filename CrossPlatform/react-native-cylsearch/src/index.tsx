import {
  useEffect,
  useImperativeHandle,
  useRef,
  useState,
  type ElementRef,
  type ReactElement,
  type ReactNode,
  type Ref,
} from 'react';
import {
  Platform,
  useColorScheme,
  useWindowDimensions,
  View,
  type ViewProps,
} from 'react-native';
import CylsearchBarViewNative, {
  Commands as BarCommands,
  type NativeProps as NativeSearchBarProps,
} from './CylsearchBarViewNativeComponent';
import {
  CYLSearchBottomBarHost,
  type CYLSearchBottomBarList,
  type CYLSearchBottomBarOptions,
} from './CYLSearchBottomBarHost';
import { cylBottomSearchBarHeight } from './barHeight';
import CylsearchListViewNative, {
  Commands as ListCommands,
  type NativeProps as NativeListProps,
} from './CylsearchListViewNativeComponent';
import CylsearchTagListViewNative, {
  type NativeProps as TagListProps,
} from './CylsearchTagListViewNativeComponent';
import CylsearchPlaceholderViewNative, {
  type NativeProps as PlaceholderProps,
} from './CylsearchPlaceholderViewNativeComponent';
import {
  cylSuggestionCacheSync,
  type CYLSearchSuggestionCache,
} from './CYLSearchResources';
import CylsearchViewNative, {
  Commands as ViewCommands,
  type NativeProps as NativeSearchViewProps,
} from './CylsearchViewNativeComponent';

export { CYLSearchResources, CYLSearchIconEngines } from './CYLSearchResources';
export {
  CYLSearchLoadErrorPage,
  CYLSearchLoadProgressHUD,
  useCYLSearchLoadState,
} from './CYLSearchLoadProgress';
export {
  CYLSearchPageLifecycle,
  CYLSearchPageLoadCoordinator,
  CYLSearchPageLoadPhase,
  CYLSearchPageLoadState,
  CYLSearchURLCompletion,
} from './CYLSearchWebSupport';
export type { CYLSearchPageLoadBar } from './CYLSearchWebSupport';
export type {
  CYLSearchSuggestionCache,
  CYLSearchSuggestionCachePolicy,
} from './CYLSearchResources';

import {
  cylBarForwards,
  cylListForwards,
  cylInsetsArray,
  cylSearchBarItemsJSON,
  cylSearchBarOptions,
  cylSearchBarSelectedItem,
  cylSearchViewShowsResults,
  cylSearchViewSuggestionStyle,
  cylDefaultSearchBarAppearance,
  cylSearchBarAppearance,
  cylSearchBarStateRequests,
  cylSearchButtonLookJSON,
  cylSearchBarAnswerSubmit,
  cylSearchViewSettingsJSON,
  cylSearchViewSplit,
  type CYLLineBreakMode,
  type CYLSearchBarItemTextAttributes,
  type CYLSearchBarItemTextAttributesByState,
  type CYLSearchBarAnimatedImage,
  type CYLSearchViewSettings,
  type CYLSearchViewState,
  type CYLSearchEmptyView,
  type CYLSearchBarState,
  type CYLSearchButtonLook,
  type CYLEdgeInsets,
  type CYLFont,
  type CYLSearchBarAccessory,
  type CYLSearchBarAppearance,
  type CYLSearchBarItem,
  type CYLSearchBarMode,
} from './CYLSearchProps';

export type {
  CYLLineBreakMode,
  CYLSearchBarItemTextAttributes,
  CYLSearchBarItemTextAttributesByState,
  CYLSearchBarAnimatedImage,
  CYLSearchViewSettings,
  CYLSearchViewState,
  CYLSearchEmptyView,
  TagListProps,
  PlaceholderProps,
  CYLSearchBarItem,
  CYLSearchBarMode,
  CYLEdgeInsets,
  CYLFont,
  CYLSearchBarAccessory,
  CYLSearchBarAppearance,
  CYLSearchBarState,
  CYLSearchButtonLook,
};
export {
  cylDefaultSearchBarAppearance,
  setCylDefaultSearchBarAppearance,
  cylSearchBarAppearance,
  cylSearchBarHasItem,
  cylSearchBarStateRequests,
  cylBarForwards,
  cylListForwards,
  cylSearchBarOptions,
  CYL_SEARCH_BAR_OPTION_KEYS,
  cylAccessoriesJSON,
  cylAccessoryJSON,
  cylFontJSON,
  cylAppearanceJSON,
  cylInsetsArray,
  cylResultsForQuery,
  cylSplitMatch,
  cylTagSubtitles,
  CYL_TAG_TITLE_SINGLE_LINE,
  CYL_TAG_TITLE_UNLIMITED,
} from './CYLSearchProps';

/**
 * What a `CYLSearchView` ref offers. Android only so far: on iOS nothing is sent and the questions answer null.
 */
export type CYLSearchViewHandle = {
  /**
   * Opens or closes the search (`setActive(_:animated:)`).
   */
  setActive: (active: boolean, animated?: boolean) => void;
  /**
   * Closes the search (`closeSearch(animated:completion:)`); resolves once it is hidden.
   */
  closeSearch: (animated?: boolean) => Promise<void>;
  /**
   * Lists the suggestions that match the query.
   */
  showSuggestions: () => void;
  /**
   * Hides the suggestions.
   */
  dismissSuggestions: () => void;
  /**
   * Adds a query at the front of the page's cache, as a submit does (`historyStore.addQuery(_:)`). Android only so far.
   */
  addQuery: (query: string) => void;
  /**
   * Removes a query from that cache (`historyStore.removeQuery(_:)`). Android only so far.
   */
  removeQuery: (query: string) => void;
  /**
   * Clears that cache (`historyStore.removeAllQueries()`); `getState()` answers it in `history`. Android only so far.
   */
  clearHistory: () => void;
  /**
   * Shows CYLTableViewPlaceHolder's placeholder under the bar; nothing happens while the query is empty.
   */
  showEmptyView: (values: CYLSearchEmptyView) => void;
  /**
   * Removes that placeholder.
   */
  hideEmptyView: () => void;
  /**
   * What the page shows now; null before the native view exists.
   */
  getState: () => Promise<CYLSearchViewState | null>;
};

/**
 * The methods of a `CYLSearchViewHandle` over the native view; `emptyViewAction` keeps the empty view's button action.
 */
export function cylSearchViewHandle<T>(
  native: { current: T | null },
  commands: {
    setActive: (view: T, active: boolean, animated: boolean) => void;
    closeSearch: (view: T, animated: boolean, requestId: number) => void;
    showSuggestions: (view: T) => void;
    dismissSuggestions: (view: T) => void;
    addQuery: (view: T, query: string) => void;
    removeQuery: (view: T, query: string) => void;
    clearHistory: (view: T) => void;
    showEmptyView: (view: T, valuesJSON: string) => void;
    hideEmptyView: (view: T) => void;
    requestState: (view: T, requestId: number) => void;
  },
  {
    requests = cylSearchBarStateRequests<CYLSearchViewState>(),
    emptyViewAction = { current: undefined as (() => void) | undefined },
    supported = true,
  }: {
    requests?: ReturnType<typeof cylSearchBarStateRequests<CYLSearchViewState>>;
    emptyViewAction?: { current: (() => void) | undefined };
    supported?: boolean;
  } = {}
): CYLSearchViewHandle {
  const send = (command: (view: T) => void) => {
    if (supported && native.current) command(native.current);
  };
  const ask = (command: (view: T, requestId: number) => void) => {
    const view = native.current;
    return supported && view
      ? requests.ask((requestId) => command(view, requestId))
      : Promise.resolve(null);
  };
  return {
    setActive: (active: boolean, animated = true) =>
      send((view) => commands.setActive(view, active, animated)),
    closeSearch: async (animated = true) => {
      await ask((view, requestId) =>
        commands.closeSearch(view, animated, requestId)
      );
    },
    showSuggestions: () => send((view) => commands.showSuggestions(view)),
    dismissSuggestions: () => send((view) => commands.dismissSuggestions(view)),
    addQuery: (query: string) => send((view) => commands.addQuery(view, query)),
    removeQuery: (query: string) =>
      send((view) => commands.removeQuery(view, query)),
    clearHistory: () => send((view) => commands.clearHistory(view)),
    showEmptyView: ({ buttonAction, ...values }: CYLSearchEmptyView) => {
      emptyViewAction.current = buttonAction;
      send((view) => commands.showEmptyView(view, JSON.stringify(values)));
    },
    hideEmptyView: () => send((view) => commands.hideEmptyView(view)),
    getState: () =>
      ask((view, requestId) => commands.requestState(view, requestId)),
  };
}

/**
 * Where a pull to refresh may start (iOS and Android `CYLRefreshTriggerMode`): `onEdge` only a drag that started at the
 * top, `anywhere` also one that started below it and reaches it.
 */
export type CYLRefreshTriggerMode = 'anywhere' | 'onEdge';

/**
 * The search page's props: the native props, `showsResults` defaulting to whether `results` is given, the settings of
 * `CYLSearchViewSettings`, a `ref` and two views of yours.
 */
export type SearchViewProps = Omit<
  NativeSearchViewProps,
  | 'settingsJSON'
  | 'handlesNavigationButton'
  | 'reportsPage'
  | 'onSearchPageChange'
  | 'onSearchViewState'
  | 'onEmptyViewButtonPress'
  | 'ownsSuggestionCache'
  | 'onSuggestionCacheCall'
  | 'refreshTriggerMode'
> &
  CYLSearchViewSettings & {
    /**
     * Where a pull of the results list may start (the core's `setRefreshHandler` with a `triggerMode`). `anywhere` by
     * default.
     */
    refreshTriggerMode?: CYLRefreshTriggerMode;
    ref?: Ref<CYLSearchViewHandle>;
    /**
     * A store of yours in place of the built-in one of `suggestionCachePolicy` (`suggestionCache`). Keep one instance:
     * a new one is read again. A change you make to the store yourself shows when the page gets another instance.
     * Android only so far.
     */
    suggestionCache?: CYLSearchSuggestionCache;
    /**
     * A view of yours under the bar while the query is empty, in place of what the page lists there (iOS
     * `launchView`). It is drawn over the native view. Android only so far.
     */
    launchView?: ReactNode;
    /**
     * A view of yours under the bar while the page lists nothing there (iOS `contentView`, which sits behind the
     * suggestions). It is drawn over the native view. Android only so far.
     */
    contentView?: ReactNode;
  };

/**
 * One of the looks of a search bar the core ships (`CYLSearchBarPreset`).
 */
export type CYLSearchBarPreset =
  'navigationField' | 'pill' | 'rounded' | 'outlined' | 'centeredCapsule';

/**
 * The height of a navigation bar below the status bar (`CYLSearchNavigationBar.standardHeight`): 44 on iOS, 56 on
 * Android, as each native core has it.
 */
export function cylSearchNavigationBarStandardHeight(): number {
  return Platform.OS === 'ios' ? 44 : 56;
}

/**
 * The look of the back and forward buttons of `showsBackForwardButtons` (`CYLSearchBarBackForwardButtonStyle`): `flat` is a
 * solid circle, `liquidGlass` a translucent, lightly bordered circle.
 */
export type CYLSearchBarBackForwardButtonStyle = 'flat' | 'liquidGlass';
/**
 * The look of the Cancel button (`CYLSearchBarCancelButtonStyle`): its title (`text`, the default) or a cross in a grey
 * circle (`icon`).
 */
export type CYLSearchBarCancelButtonStyle = 'text' | 'icon';
/**
 * The values of `CYLSearchBarCancelButtonStyle`, for `cancelButtonStyle`.
 */
export const CYLSearchBarCancelButtonStyles = {
  text: 'text',
  icon: 'icon',
} as const satisfies Record<
  CYLSearchBarCancelButtonStyle,
  CYLSearchBarCancelButtonStyle
>;
/**
 * The search engine URL a typed phrase is sent to by default; `{query}` is where the phrase goes
 * (`CYLSearchURLCompletion.DEFAULT_SEARCH_ENGINE_URL_TEMPLATE`).
 */
export const CYL_SEARCH_DEFAULT_SEARCH_ENGINE_URL_TEMPLATE =
  'https://www.google.com/search?q={query}';

/**
 * The values of `CYLSearchBarBackForwardButtonStyle`, for `backForwardButtonStyle`.
 */
export const CYLSearchBarBackForwardButtonStyles = {
  flat: 'flat',
  liquidGlass: 'liquidGlass',
} as const satisfies Record<
  CYLSearchBarBackForwardButtonStyle,
  CYLSearchBarBackForwardButtonStyle
>;

/**
 * The built-in navigation button before the field (`CYLSearchBarNavigationIcon`).
 */
export type CYLSearchBarNavigationIcon = 'none' | 'arrow' | 'search';
/**
 * Where the button of an iconified bar sits (`CYLSearchBarIconPosition`).
 */
export type CYLSearchBarIconPosition = 'trailing' | 'center' | 'leading';
/**
 * How the field of an iconified bar opens and closes (`CYLSearchBarExpansionAnimation`).
 */
export type CYLSearchBarExpansionAnimation = 'fade' | 'circularReveal';
/**
 * The keyboard of the field (`UIKeyboardType`).
 */
export type CYLSearchKeyboardType =
  'text' | 'emailAddress' | 'url' | 'phone' | 'number' | 'decimal';
/**
 * The return key of the keyboard (`UIReturnKeyType`).
 */
export type CYLSearchReturnKeyType = 'search' | 'go' | 'done' | 'send' | 'next';
/**
 * Automatic capitalization in the field (`UITextAutocapitalizationType`).
 */
export type CYLTextAutocapitalizationType =
  'none' | 'words' | 'sentences' | 'characters';
/**
 * Autocorrection in the field (`UITextAutocorrectionType`).
 */
export type CYLTextAutocorrectionType = 'default' | 'no' | 'yes';

/**
 * The search bar's props: the native props, with `items` in place of their JSON.
 */
export type SearchBarProps = Omit<
  NativeSearchBarProps,
  | 'preset'
  | 'backForwardButtonStyle'
  | 'cancelButtonStyle'
  | 'itemsJSON'
  | 'onItemSelect'
  | 'mode'
  | 'fieldMargins'
  | 'searchingFieldMargins'
  | 'cancelMargins'
  | 'searchingCancelMargins'
  | 'leadingViewJSON'
  | 'trailingAccessoryViewsJSON'
  | 'showsLeadingView'
  | 'showsTrailingAccessoryViews'
  | 'appearanceStyleJSON'
  | 'cancelButtonFontJSON'
  | 'optionsJSON'
  | 'hasSearchButtonHandler'
  | 'onSearchButtonTap'
  | 'searchButtonLookJSON'
  | 'asksBeforeSubmit'
  | 'onShouldSubmitText'
  | 'onBarState'
> & {
  /**
   * Asks whether a text may be submitted, before `onSubmitted` (`searchBarView(_:shouldSubmitText:)`). The native view
   * holds the submit and runs it once the answer is true; a text changed in the meantime is not submitted. Android only
   * so far.
   */
  shouldSubmitText?: (text: string) => boolean | Promise<boolean>;
  /**
   * The look of the default search button (`searchButtonItem`). Android only so far.
   */
  searchButtonItem?: CYLSearchButtonLook;
  /**
   * One of the looks the core ships (`applyPreset(_:)`). While it is set it decides the field's look:
   * `searchBarStyle`, `fieldShadowOpacity`, `centersPlaceholder` and `navigationFieldStyle` are not applied. Android
   * only so far.
   */
  preset?: CYLSearchBarPreset;
  /**
   * The look of the back and forward buttons of `showsBackForwardButtons`: `'flat'` (default) or `'liquidGlass'`; switch it
   * at any time (`'liquidGlass'` is flat below iOS 26).
   */
  backForwardButtonStyle?: CYLSearchBarBackForwardButtonStyle;
  /**
   * The look of the Cancel button: its title (`'text'`, the default) or a cross in a grey circle (`'icon'`).
   */
  cancelButtonStyle?: CYLSearchBarCancelButtonStyle;
  /**
   * The border color of the field (`fieldBorderColor`). "#RRGGBB" or "#AARRGGBB". Android only so far.
   */
  fieldBorderColor?: string;
  /**
   * The field's margins at rest and while searching (`textFieldMargins` / `textFieldMarginsProvider(bar, active)`).
   */
  fieldMargins?: CYLEdgeInsets;
  searchingFieldMargins?: CYLEdgeInsets;
  /**
   * Cancel's margins at rest and while searching (`cancelButtonMarginsProvider(bar, active)`).
   */
  cancelMargins?: CYLEdgeInsets;
  searchingCancelMargins?: CYLEdgeInsets;
  /**
   * Whether a tap may start editing; false uses the bar as a button, reported by `onTapWhileNotEditable` (a fixed answer to
   * `searchBarViewShouldBeginEditing(_:)`). Default true.
   */
  isEditable?: boolean;
  // The settings below keep what the native core has while they are left out. Only the Android bridge reads them so far, but for `navigationImage` and
  // `navigationAccessibilityLabel`, which iOS reads too.
  /**
   * The color of the text cursor (iOS `cursorColor`; Android needs API 29). "#RRGGBB" or "#AARRGGBB".
   */
  cursorColor?: string;
  /**
   * The height of the field (iOS `fieldHeight`).
   */
  fieldHeight?: number;
  /**
   * The space around the field (iOS `contentInsets`).
   */
  contentInsets?: CYLEdgeInsets;
  /**
   * The width of the field border (iOS `fieldBorderWidth`).
   */
  fieldBorderWidth?: number;
  /**
   * The tint of the magnifier (iOS `searchIconTintColor`). "#RRGGBB" or "#AARRGGBB".
   */
  searchIconTintColor?: string;
  /**
   * The icon and title color of items without their own (iOS `itemTintColor`). "#RRGGBB" or "#AARRGGBB".
   */
  itemTintColor?: string;
  /**
   * An image (a URL, a file URI or a resource name) drawn behind the content of the field (iOS
   * `fieldBackgroundImage`).
   */
  fieldBackgroundImage?: string;
  /**
   * Whether Cancel ends editing (iOS `cancelButtonEndsEditing`).
   */
  cancelButtonEndsEditing?: boolean;
  /**
   * Whether Cancel clears the text (iOS `clearsTextOnCancel`).
   */
  clearsTextOnCancel?: boolean;
  /**
   * Whether ending editing clears the text (iOS `clearsTextOnEndEditing`).
   */
  clearsTextOnEndEditing?: boolean;
  /**
   * A built-in navigation button before the field (iOS `navigationIcon`).
   */
  navigationIcon?: CYLSearchBarNavigationIcon;
  /**
   * An image (a URL, a file URI or a resource name) for the navigation button; it wins over `navigationIcon` (iOS
   * `navigationImage`). iOS takes an http(s) or file URL, a file path, an image name or an SF Symbol name, and shows it
   * as a template; it has no `navigationIcon` yet, and an editing bar has no button. On a bar that is not of the BottomSearchBar style
   * (also when its component is missing) the button has no room unless `showsLeadingView` is true; Android is the same.
   */
  navigationImage?: string;
  /**
   * What a screen reader reads for the navigation button (iOS `navigationAccessibilityLabel`).
   */
  navigationAccessibilityLabel?: string;
  /**
   * A circle behind the navigation icon (iOS `navigationBackgroundColor`). "#RRGGBB" or "#AARRGGBB".
   */
  navigationBackgroundColor?: string;
  /**
   * The shadow of that circle, 0 to 1 (iOS `navigationShadowOpacity`).
   */
  navigationShadowOpacity?: number;
  /**
   * Shows the voice button while the text is empty (iOS `showsVoiceButton`).
   */
  showsVoiceButton?: boolean;
  /**
   * An image (a URL, a file URI or a resource name) for the voice button (iOS `voiceImage`).
   */
  voiceImage?: string;
  /**
   * Shows the submit button while there is text (iOS `showsSubmitButton`).
   */
  showsSubmitButton?: boolean;
  /**
   * An image (a URL, a file URI or a resource name) for the submit button (iOS `submitImage`).
   */
  submitImage?: string;
  /**
   * An image (a URL, a file URI or a resource name) for the clear button (iOS `clearImage`).
   */
  clearImage?: string;
  /**
   * The keyboard (iOS `keyboardType`).
   */
  keyboardType?: CYLSearchKeyboardType;
  /**
   * The return key (iOS `returnKeyType`).
   */
  returnKeyType?: CYLSearchReturnKeyType;
  /**
   * Automatic capitalization (iOS `autocapitalizationType`).
   */
  autocapitalizationType?: CYLTextAutocapitalizationType;
  /**
   * Autocorrection (iOS `autocorrectionType`).
   */
  autocorrectionType?: CYLTextAutocorrectionType;
  /**
   * Hides the typed characters (iOS `isSecureTextEntry`).
   */
  isSecureTextEntry?: boolean;
  /**
   * The longest text a person can type, 0 for no limit (iOS `maximumTextLength`).
   */
  maximumTextLength?: number;
  /**
   * Shows only a search button instead of the field (iOS `isIconified`). The native view follows a new value; the
   * user opens and closes the field in between, reported by `onIconifiedChange`.
   */
  isIconified?: boolean;
  /**
   * Whether the field closes to its icon when editing ends with no text (iOS `iconifiedByDefault`).
   */
  iconifiedByDefault?: boolean;
  /**
   * How the field opens and closes (iOS `expansionAnimation`).
   */
  expansionAnimation?: CYLSearchBarExpansionAnimation;
  /**
   * Where the button of an iconified bar sits (iOS `iconPosition`).
   */
  iconPosition?: CYLSearchBarIconPosition;
  /**
   * The length of the opening and closing animations (iOS `animationDuration`). In seconds.
   */
  animationDuration?: number;
  /**
   * "multiple" mode: the color of the indicator (iOS `searchIndicatorColor`). "#RRGGBB" or "#AARRGGBB".
   */
  searchIndicatorColor?: string;
  /**
   * "multiple" mode: the opacity of unselected searches (iOS `unselectedSearchAlpha`).
   */
  unselectedSearchAlpha?: number;
  /**
   * "multiple" mode: the width of the field of a new search (iOS `searchFieldWidth`).
   */
  searchFieldWidth?: number;
  /**
   * "multiple" mode: an image (a URL, a file URI or a resource name) for the new search button (iOS
   * `newSearchImage`).
   */
  newSearchImage?: string;
  /**
   * "multiple" mode: an image (a URL, a file URI or a resource name) for the remove button (iOS
   * `removeSearchImage`).
   */
  removeSearchImage?: string;
  /**
   * Whether a touch outside the bar hides the keyboard (iOS `dismissesKeyboardOnOutsideTouch`).
   */
  dismissesKeyboardOnOutsideTouch?: boolean;
  /**
   * Shows Cancel while the bar is being edited, also when `showsCancelButton` is false (iOS
   * `showsCancelButtonWhenEditing`, as a `UISearchBar` in a search). The core's default is false.
   */
  showsCancelButtonWhenEditing?: boolean;
  /**
   * Whether Cancel stays enabled while the field is not being edited (iOS `alwaysEnablesCancelButton`, QMUI
   * `qmui_alwaysEnableCancelButton`); false disables it until the field has the focus. The core's default is true.
   */
  alwaysEnablesCancelButton?: boolean;
  /**
   * The titles of a scope bar under the field (iOS `scopeButtonTitles`, `UISearchBar.scopeButtonTitles`); empty has none.
   * The first title is selected; `onScopeChange` reports a new selection (iOS `segmentedControl`).
   */
  scopeButtonTitles?: string[];
  /**
   * The space around the view before the field, on top of its 8 pt gap (iOS `leadingViewMargins`, Android
   * `leadingAccessoryViewMargins`).
   */
  leadingViewMargins?: CYLEdgeInsets;
  /**
   * The space around each of `trailingAccessoryViews`, on top of the 8 pt gap (iOS `trailingAccessoryViewsMargins`,
   * Android `trailingAccessoryViewMargins`).
   */
  trailingAccessoryViewsMargins?: CYLEdgeInsets;
  /**
   * The view before the field (`leadingView`) and the views after the text (`trailingAccessoryViews`); give the specs to
   * have the views and `showsLeadingView` / `showsTrailingAccessoryViews` to show them, animated unless `animatesChanges`
   * is false (`setShowsLeadingView(_:animated:)`).
   */
  leadingView?: CYLSearchBarAccessory;
  trailingAccessoryViews?: CYLSearchBarAccessory[];
  showsLeadingView?: boolean;
  showsTrailingAccessoryViews?: boolean;
  /**
   * `CYLSearchBarAppearance` values (`appearanceStyle`).
   */
  appearanceStyle?: CYLSearchBarAppearance;
  /**
   * The font of Cancel's title (`cancelButtonFont`).
   */
  cancelButtonFont?: CYLFont;
  /**
   * @deprecated Use `leadingView`.
   */
  leadingAccessory?: CYLSearchBarAccessory;
  /**
   * @deprecated Use `trailingAccessoryViews`.
   */
  trailingAccessory?: CYLSearchBarAccessory;
  /**
   * @deprecated Use `showsLeadingView`.
   */
  showsLeadingAccessory?: boolean;
  /**
   * @deprecated Use `showsTrailingAccessoryViews`.
   */
  showsTrailingAccessory?: boolean;
  /**
   * @deprecated Use `appearanceStyle`.
   */
  appearance?: CYLSearchBarAppearance;
  /**
   * Called with the text instead of the default submit when the default search button is tapped (`searchButtonHandler`); without
   * it a tap sends `onSubmit`, also for empty text.
   */
  searchButtonHandler?: (text: string) => void;
  /**
   * The handle: `setActive(true)` starts the search (focus, the keyboard rises), `setActive(false)` ends it;
   * `restartItemAnimation(index)` plays that item's animation again from the start.
   */
  ref?: Ref<CYLSearchBarHandle>;
  /**
   * One field (`single`, the default) or several searches side by side (`multiple`).
   */
  mode?: CYLSearchBarMode;
  /**
   * The items appended after the text, in order.
   */
  items?: CYLSearchBarItem[];
  /**
   * An item was tapped, with its index, after the item's own `onPress`.
   */
  onItemSelect?: (
    item: CYLSearchBarItem,
    index: number,
    selected: boolean
  ) => void;
};

/**
 * The search page of CYLSearchViewController (iOS `CYLSearchView`, Android `CYLSearchView`): its search bar at the top,
 * the suggestions (a list or tags, the cached queries first), the `results` of the current query with pull-to-refresh
 * (`refreshEnabled`, `onRefresh`, `refreshing`) and CYLTableViewPlaceHolder's placeholders. Show it as a full screen
 * and leave it in `onClose`.
 */
export function CYLSearchView({
  ref,
  showsResults,
  suggestionStyle,
  showsCopiedTextTag = false,
  launchView,
  contentView,
  style,
  onTextChange,
  onNavigationButtonTap,
  suggestionCache,
  ...props
}: SearchViewProps) {
  const scheme = useColorScheme();
  const { settings, rest } = cylSearchViewSplit(props);
  const native = useRef<ElementRef<typeof CylsearchViewNative>>(null);
  const emptyViewAction = useRef<(() => void) | undefined>(undefined);
  const [requests] = useState(() =>
    cylSearchBarStateRequests<CYLSearchViewState>()
  );
  useEffect(() => () => requests.close(), [requests]);
  const [query, setQuery] = useState(rest.query ?? '');
  const [page, setPage] = useState({
    barBottom: 0,
    listsContent: true,
    historyJSON: '[]',
  });
  const supported = Platform.OS === 'android';
  useImperativeHandle(ref, () =>
    cylSearchViewHandle(native, ViewCommands, {
      requests,
      emptyViewAction,
      supported,
    })
  );
  const cacheInUse = useRef(suggestionCache);
  const [syncSuggestionCache] = useState(() =>
    cylSuggestionCacheSync((cache, queries) => {
      if (cacheInUse.current === cache && native.current) {
        ViewCommands.setCachedQueries(native.current, JSON.stringify(queries));
      }
    })
  );
  useEffect(() => {
    cacheInUse.current = suggestionCache;
    if (supported && suggestionCache) syncSuggestionCache(suggestionCache);
  }, [supported, suggestionCache, syncSuggestionCache]);
  const overlay = !supported
    ? null
    : query === '' && launchView
      ? launchView
      : !page.listsContent
        ? contentView
        : null;
  return (
    <View style={style}>
      <CylsearchViewNative
        ref={native}
        colorScheme={scheme === 'dark' ? 'dark' : 'light'}
        {...rest}
        style={FILL}
        suggestionStyle={cylSearchViewSuggestionStyle(suggestionStyle)}
        showsCopiedTextTag={showsCopiedTextTag}
        showsResults={cylSearchViewShowsResults(showsResults, rest.results)}
        settingsJSON={cylSearchViewSettingsJSON(
          settings,
          query,
          rest.suggestions ?? [],
          JSON.parse(page.historyJSON) as string[]
        )}
        handlesNavigationButton={onNavigationButtonTap !== undefined}
        onNavigationButtonTap={onNavigationButtonTap}
        reportsPage={
          launchView !== undefined ||
          contentView !== undefined ||
          settings.suggestionFilter !== undefined
        }
        onTextChange={(event) => {
          setQuery(event.nativeEvent.text);
          onTextChange?.(event);
        }}
        onSearchPageChange={(event) => {
          const { barBottom, listsContent, historyJSON } = event.nativeEvent;
          setPage({ barBottom, listsContent, historyJSON });
        }}
        onSearchViewState={(event) => {
          const { requestId, stateJSON } = event.nativeEvent;
          requests.answer(
            requestId,
            JSON.parse(stateJSON) as CYLSearchViewState
          );
        }}
        onEmptyViewButtonPress={() => emptyViewAction.current?.()}
        ownsSuggestionCache={suggestionCache !== undefined}
        onSuggestionCacheCall={(event) => {
          const { call, query: calledWith } = event.nativeEvent;
          if (suggestionCache) {
            syncSuggestionCache(suggestionCache, call, calledWith);
          }
        }}
      />
      {overlay ? (
        <View style={[OVERLAY, { top: page.barBottom }]}>{overlay}</View>
      ) : null}
    </View>
  );
}

const FILL = { flex: 1 } as const;
const OVERLAY = {
  position: 'absolute',
  left: 0,
  right: 0,
  bottom: 0,
} as const;

/**
 * The search bar of CYLSearchViewController (iOS and Android `CYLSearchBarView`): the field, then the appended
 * `items`, or several searches side by side with `mode="multiple"` (`searches`, `onCompleteSearch`, `onRemoveSearch`,
 * `onSelectSearch`). Give it a height (about 48).
 */
export function CYLSearchBarView({
  items = [],
  onItemSelect,
  fieldMargins,
  searchingFieldMargins,
  cancelMargins,
  searchingCancelMargins,
  leadingView,
  trailingAccessoryViews,
  showsLeadingView,
  showsTrailingAccessoryViews,
  appearanceStyle,
  cancelButtonFont,
  leadingAccessory,
  trailingAccessory,
  showsLeadingAccessory,
  showsTrailingAccessory,
  appearance,
  searchButtonHandler,
  searchButtonItem,
  shouldSubmitText,
  showsBackForwardButtons = false,
  canGoBack = true,
  canGoForward = true,
  backForwardButtonStyle = 'flat',
  cancelButtonStyle = 'text',
  searchEngineURLTemplate = CYL_SEARCH_DEFAULT_SEARCH_ENGINE_URL_TEMPLATE,
  urlFieldInput = false,
  selectsAllOnFocus,
  isURLField,
  isLoading = false,
  ref,
  ...allProps
}: SearchBarProps) {
  const { optionsJSON, rest: props } = cylSearchBarOptions(allProps);
  // A BottomSearchBar is never moved into a navigation bar, has no search button and closes with an icon button.
  const bottom = props.bottomSearchBarStyle === true;
  const scheme = useColorScheme();
  // The bottom style's height follows the system font size, also when it changes while the bar is shown.
  const { fontScale } = useWindowDimensions();
  const native = useRef<ElementRef<typeof CylsearchBarViewNative>>(null);
  const supported = Platform.OS === 'android';
  // The app-wide default this bar was created with.
  const [defaultAppearance] = useState(cylDefaultSearchBarAppearance);
  const [requests] = useState(() => cylSearchBarStateRequests());
  useEffect(() => () => requests.close(), [requests]);
  useImperativeHandle(ref, () =>
    cylSearchBarHandle(() => native.current, BarCommands, {
      requests,
      supported,
    })
  );
  return (
    <CylsearchBarViewNative
      ref={native}
      colorScheme={scheme === 'dark' ? 'dark' : 'light'}
      {...props}
      embedsInNavigationBar={
        !bottom &&
        props.embedsInNavigationBar !== false &&
        props.editingBar !== true &&
        props.mode !== 'multiple'
      }
      showsBackForwardButtons={showsBackForwardButtons}
      canGoBack={canGoBack}
      canGoForward={canGoForward}
      backForwardButtonStyle={backForwardButtonStyle}
      cancelButtonStyle={bottom ? 'icon' : cancelButtonStyle}
      {...(bottom
        ? {
            showsSearchButton: false,
            style: [
              { height: cylBottomSearchBarHeight(fontScale) },
              props.style,
            ],
          }
        : null)}
      searchEngineURLTemplate={searchEngineURLTemplate}
      urlFieldInput={urlFieldInput}
      selectsAllOnFocus={selectsAllOnFocus ?? urlFieldInput}
      isURLField={isURLField ?? urlFieldInput}
      isLoading={isLoading}
      fieldMargins={cylInsetsArray(fieldMargins)}
      searchingFieldMargins={cylInsetsArray(searchingFieldMargins)}
      cancelMargins={cylInsetsArray(cancelMargins)}
      searchingCancelMargins={cylInsetsArray(searchingCancelMargins)}
      {...cylBarForwards({
        leadingView,
        trailingAccessoryViews,
        showsLeadingView,
        showsTrailingAccessoryViews,
        appearanceStyle: cylSearchBarAppearance(
          props.usesDefaultAppearance,
          defaultAppearance,
          appearanceStyle ?? appearance
        ),
        cancelButtonFont,
        leadingAccessory,
        trailingAccessory,
        showsLeadingAccessory,
        showsTrailingAccessory,
        appearance,
      })}
      itemsJSON={cylSearchBarItemsJSON(items)}
      optionsJSON={optionsJSON}
      searchButtonLookJSON={cylSearchButtonLookJSON(searchButtonItem)}
      asksBeforeSubmit={supported && shouldSubmitText != null}
      onShouldSubmitText={async (event) => {
        await cylSearchBarAnswerSubmit(
          shouldSubmitText,
          event.nativeEvent.text,
          (text) => {
            if (native.current) {
              BarCommands.approveSubmit(native.current, text);
            }
          }
        );
      }}
      onBarState={(event) => {
        const { requestId, ...state } = event.nativeEvent;
        requests.answer(requestId, state);
      }}
      hasSearchButtonHandler={searchButtonHandler != null}
      onSearchButtonTap={(event) =>
        searchButtonHandler?.(event.nativeEvent.text)
      }
      onItemSelect={(event) => {
        const { index, selected } = event.nativeEvent;
        const item = cylSearchBarSelectedItem(items, index, selected);
        if (item) onItemSelect?.(item, index, selected);
      }}
    />
  );
}

/**
 * A search bar of the BottomSearchBar style (iOS `bottomSearchBar(placeholder:)`): set `navigationImage` for a round
 * button before the field; while searching it gives way to a round close button. On iOS the app's Podfile adds
 * `pod 'CYLSearchViewController/BottomBar'`; without it the default search bar shows.
 */
CYLSearchBarView.bottomSearchBar = (props: SearchBarProps = {}) => (
  <CYLSearchBarView {...props} bottomSearchBarStyle />
);

/**
 * Puts a BottomSearchBar at the bottom of a page (iOS `installAtBottom(of:scrollView:)`): 16 above its bottom and 8
 * above the keyboard. `scrollView`, the page's list, gets bottom padding so the bar never hides its last row. Above a
 * CYLTabBar take the options from `bottom-tab-bar`. A page without a tab bar passes
 * `cylBottomSearchBarRoom(undefined, safeAreaBottom)` too, else the bar lies behind three-button navigation. Needs React Native 0.86 or newer on an edge-to-edge Android app.
 */
CYLSearchBarView.installAtBottom = (
  bar: ReactElement,
  scrollView: ReactElement<CYLSearchBottomBarList>,
  options: CYLSearchBottomBarOptions = {}
) => <CYLSearchBottomBarHost bar={bar} scrollView={scrollView} {...options} />;

/**
 * CollectionViewClassifyMenu's tag list (the view of the tag style): it takes the height its tags need, folded to two
 * rows behind a chevron by default.
 */
export function CYLTagListView({
  style,
  onHeightChange,
  ...props
}: TagListProps & ViewProps) {
  const scheme = useColorScheme();
  const [height, setHeight] = useState(44);
  return (
    <CylsearchTagListViewNative
      colorScheme={scheme === 'dark' ? 'dark' : 'light'}
      {...props}
      style={[{ height }, style]}
      onHeightChange={(event) => {
        setHeight(event.nativeEvent.height);
        onHeightChange?.(event);
      }}
    />
  );
}

/**
 * CYLTableViewPlaceHolder's placeholder (`CYLPlaceholderView`): the image of `placeholderStyle` ("empty", "noResults",
 * "personOff", …) above `text`, at its content size (give it a height or let flex size it).
 */
export function CYLPlaceholderView(props: PlaceholderProps & ViewProps) {
  const scheme = useColorScheme();
  return (
    <CylsearchPlaceholderViewNative
      colorScheme={scheme === 'dark' ? 'dark' : 'light'}
      {...props}
    />
  );
}
/**
 * What a `CYLSearchBarView` ref offers.
 */
export type CYLSearchBarHandle = {
  /**
   * Starts (focus, the keyboard rises) or ends the search from code (`isActive`).
   */
  setActive: (active: boolean) => void;
  /**
   * Plays the animation of the item at `index` again from the start (`CYLSearchBarItem.restartAnimation()`).
   */
  restartItemAnimation: (index: number) => void;
  /**
   * Does what a tap on the back arrow does: the arrow slides out, then `onBackButtonTap` (call it from the hardware back key).
   */
  goBack: () => void;
  /**
   * Sets the text and, with `submit`, submits it as if the search key were tapped (`setText(_:submit:)`). An editing bar (`editingBar`) reports no submit.
   */
  setText: (text: string, submit?: boolean) => void;
  /**
   * Submits the current text (`submit()`). It answers nothing; `onSubmitted` tells. Android only so far: it does nothing on iOS.
   */
  submit: () => void;
  /**
   * What a tap on the field of a first-level bar does (`performFirstLevelTap()`). Android only so far: it does nothing on iOS.
   */
  performFirstLevelTap: () => void;
  /**
   * Takes the back button before the field out (`hideBackButton(animated:)`). Android only so far: it does nothing on iOS.
   */
  hideBackButton: (animated?: boolean) => void;
  /**
   * Ends editing and hides the keyboard (`hideKeyboard()`). Android only so far: it does nothing on iOS.
   */
  hideKeyboard: () => void;
  /**
   * Opens or closes the field of an iconified bar (`setIconified(_:animated:)`). Android only so far: it does nothing on iOS.
   */
  setIconified: (iconified: boolean, animated?: boolean) => void;
  /**
   * "multiple" mode: starts a new search (`beginNewSearch()`). Android only so far: it does nothing on iOS.
   */
  beginNewSearch: () => void;
  /**
   * "multiple" mode: completes the search being typed (`completeSearch()`). Android only so far: it does nothing on iOS.
   */
  completeSearch: () => void;
  /**
   * "multiple" mode: selects a search (`selectSearch(at:)`). Android only so far: it does nothing on iOS.
   */
  selectSearch: (index: number) => void;
  /**
   * What the bar shows now; null before the native view exists and on iOS, which does not answer yet.
   */
  getState: () => Promise<CYLSearchBarState | null>;
};

/**
 * The `CYLSearchBarHandle` of a bar: every method sends its command to the native bar, once that exists.
 * `commands` are the bar's native commands (`Commands` of `CylsearchBarViewNativeComponent`).
 */
export function cylSearchBarHandle<T>(
  native: () => T | null,
  commands: {
    setActive: (view: T, active: boolean) => void;
    restartItemAnimation: (view: T, index: number) => void;
    goBack: (view: T) => void;
    setText: (view: T, text: string, submit: boolean) => void;
    submit: (view: T) => void;
    performFirstLevelTap: (view: T) => void;
    hideBackButton: (view: T, animated: boolean) => void;
    hideKeyboard: (view: T) => void;
    setIconified: (view: T, iconified: boolean, animated: boolean) => void;
    beginNewSearch: (view: T) => void;
    completeSearch: (view: T) => void;
    selectSearch: (view: T, index: number) => void;
    requestState: (view: T, requestId: number) => void;
  },
  {
    requests = cylSearchBarStateRequests(),
    supported = true,
  }: {
    requests?: ReturnType<typeof cylSearchBarStateRequests<CYLSearchBarState>>;
    /** False where the native bar lacks the Android-only commands (iOS); `setText` is sent on both. */
    supported?: boolean;
  } = {}
): CYLSearchBarHandle {
  const send = (command: (view: T) => void) => {
    const view = native();
    if (view && supported) command(view);
  };
  return {
    setText: (text: string, submit = false) => {
      const view = native();
      if (view) commands.setText(view, text, submit);
    },
    submit: () => send((view) => commands.submit(view)),
    performFirstLevelTap: () =>
      send((view) => commands.performFirstLevelTap(view)),
    hideBackButton: (animated = true) =>
      send((view) => commands.hideBackButton(view, animated)),
    hideKeyboard: () => send((view) => commands.hideKeyboard(view)),
    setIconified: (iconified: boolean, animated = true) =>
      send((view) => commands.setIconified(view, iconified, animated)),
    beginNewSearch: () => send((view) => commands.beginNewSearch(view)),
    completeSearch: () => send((view) => commands.completeSearch(view)),
    selectSearch: (index: number) =>
      send((view) => commands.selectSearch(view, index)),
    getState: () => {
      const view = native();
      return view && supported
        ? requests.ask((requestId) => commands.requestState(view, requestId))
        : Promise.resolve(null);
    },
    setActive: (active: boolean) => {
      const view = native();
      if (view) commands.setActive(view, active);
    },
    restartItemAnimation: (index: number) => {
      const view = native();
      if (view) commands.restartItemAnimation(view, index);
    },
    goBack: () => {
      const view = native();
      if (view) commands.goBack(view);
    },
  };
}

/**
 * What a `CYLSearchListView` ref offers.
 */
export type CYLSearchListHandle = {
  /**
   * Starts or ends the search from code (`setActive(_:animated:)`).
   */
  setActive: (active: boolean, animated?: boolean) => void;
  /**
   * Removes every query of the history (the launch view's clear button).
   */
  clearHistory: () => void;
  /**
   * Shows CYLTableViewPlaceHolder's placeholder over the list (`showEmptyView`). Android only so far.
   */
  showEmptyView: (values: CYLSearchEmptyView) => void;
  /**
   * Removes that placeholder. Android only so far.
   */
  hideEmptyView: () => void;
  /**
   * Whether it is on screen (`isEmptyViewShowing`); false on iOS and before the native view exists.
   */
  isEmptyViewShowing: () => Promise<boolean>;
};

/**
 * The empty view methods of a `CYLSearchListHandle` over the native list.
 */
export function cylSearchListEmptyView<T>(
  native: { current: T | null },
  commands: {
    showEmptyView: (view: T, valuesJSON: string) => void;
    hideEmptyView: (view: T) => void;
    requestState: (view: T, requestId: number) => void;
  },
  {
    requests = cylSearchBarStateRequests<boolean>(),
    emptyViewAction = { current: undefined as (() => void) | undefined },
    supported = true,
  }: {
    requests?: ReturnType<typeof cylSearchBarStateRequests<boolean>>;
    emptyViewAction?: { current: (() => void) | undefined };
    supported?: boolean;
  } = {}
): Pick<
  CYLSearchListHandle,
  'showEmptyView' | 'hideEmptyView' | 'isEmptyViewShowing'
> {
  const view = () => (supported ? native.current : null);
  return {
    showEmptyView: ({ buttonAction, ...values }: CYLSearchEmptyView) => {
      emptyViewAction.current = buttonAction;
      const target = view();
      if (target) commands.showEmptyView(target, JSON.stringify(values));
    },
    hideEmptyView: () => {
      const target = view();
      if (target) commands.hideEmptyView(target);
    },
    isEmptyViewShowing: async () => {
      const target = view();
      if (!target) return false;
      const shows = await requests.ask((requestId) =>
        commands.requestState(target, requestId)
      );
      return shows ?? false;
    },
  };
}

/**
 * The props of the list with a search bar: the native props, with `ref`, and the names of the first QMUI port, which
 * forward to the iOS names.
 */
export type SearchListProps = Omit<
  NativeListProps,
  'onListState' | 'onEmptyViewButtonPress'
> & {
  ref?: Ref<CYLSearchListHandle>;
  /**
   * @deprecated Use `noResultsText`.
   */
  emptyViewText?: string;
  /**
   * @deprecated Use `scrimColor`.
   */
  dimmingColor?: string;
  /**
   * @deprecated Use `suggestions`.
   */
  launchSuggestions?: ReadonlyArray<string>;
  /**
   * @deprecated Use `suggestionCachePolicy`.
   */
  historyPolicy?: string;
  /**
   * @deprecated Use `suggestionCacheName`.
   */
  historyName?: string;
  /**
   * The presentation events under the names of `CYLSearchViewDelegate` (`searchViewWillShow`, `searchViewDidShow`,
   * `searchViewWillClose`, `searchViewDidClose`); the same events as `onWillPresent`, `onDidPresent`, `onWillDismiss` and
   * `onDidDismiss` (the names of the core's presentation state), either spelling works.
   */
  onWillShow?: NativeListProps['onWillPresent'];
  onDidShow?: NativeListProps['onDidPresent'];
  onWillClose?: NativeListProps['onWillDismiss'];
  onDidClose?: NativeListProps['onDidDismiss'];
};

/**
 * The list of CYLSearchViewController whose first item is the search bar (iOS: a table under a `CYLSearchBarView` that opens
 * the core's `CYLSearchView`; Android: `CYLSearchListView`) with its search: the `rows`, the `results` of the text (answer `onUpdateResults`) with the match
 * highlighted (`highlightsResultMatches`), the launch area (the core's suggestion area: `suggestions`, the history, tags that
 * submit), `scrimColor`, `noResultsText`, the presentation events, `setActive`, the history and its change event, swipe to
 * dismiss. iOS: `CYLSearchView` over a table of the rows; Android: `CYLSearchListView` and `CYLSearchView`.
 */
export function CYLSearchListView({
  ref,
  emptyViewText,
  dimmingColor,
  launchSuggestions,
  historyPolicy,
  historyName,
  onWillShow,
  onDidShow,
  onWillClose,
  onDidClose,
  ...props
}: SearchListProps) {
  const scheme = useColorScheme();
  const native = useRef<ElementRef<typeof CylsearchListViewNative>>(null);
  const emptyViewAction = useRef<(() => void) | undefined>(undefined);
  const [requests] = useState(() => cylSearchBarStateRequests<boolean>());
  useEffect(() => () => requests.close(), [requests]);
  useImperativeHandle(ref, () => ({
    ...cylSearchListEmptyView(native, ListCommands, {
      requests,
      emptyViewAction,
      supported: Platform.OS === 'android',
    }),
    setActive: (active: boolean, animated = true) => {
      if (native.current)
        ListCommands.setActive(native.current, active, animated);
    },
    clearHistory: () => {
      if (native.current) ListCommands.clearHistory(native.current);
    },
  }));
  return (
    <CylsearchListViewNative
      ref={native}
      colorScheme={scheme === 'dark' ? 'dark' : 'light'}
      {...props}
      onListState={(event) => {
        const { requestId, isEmptyViewShowing } = event.nativeEvent;
        requests.answer(requestId, isEmptyViewShowing);
      }}
      onEmptyViewButtonPress={() => emptyViewAction.current?.()}
      {...cylListForwards({
        ...props,
        emptyViewText,
        dimmingColor,
        launchSuggestions,
        historyPolicy,
        historyName,
        onWillShow,
        onDidShow,
        onWillClose,
        onDidClose,
      })}
    />
  );
}
